// Borealis OS · Archivos · el lector de carpetas (ver lector.h)
#include "lector.h"
#include "modelo.h"

#include <QCollator>
#include <QDir>
#include <QElapsedTimer>
#include <QFile>
#include <QLocale>
#include <QThreadPool>
#include <QDateTime>
#include <QUrl>
#include <KIO/ListJob>
#include <KIO/UDSEntry>

#include <algorithm>
#include <cerrno>
#include <dirent.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>

namespace {

// Tandas: cada 2.000 elementos o cada 60 ms, lo que llegue primero
constexpr int kTanda = 2000;
constexpr int kTandaMs = 60;

QCollator collatorNuevo()
{
    QCollator c(QLocale::system());
    c.setNumericMode(true);
    c.setCaseSensitivity(Qt::CaseInsensitive);
    c.setIgnorePunctuation(false);
    return c;
}

bool esCarpeta(int dirFd, const char *nombre, unsigned char tipo)
{
    if (tipo == DT_DIR)
        return true;
    if (tipo == DT_LNK || tipo == DT_UNKNOWN) {
        struct stat st;
        if (fstatat(dirFd, nombre, &st, 0) == 0)
            return S_ISDIR(st.st_mode);
    }
    return false;
}

// ¿La carpeta no tiene nada visible? (sin contar los ocultos)
qint8 carpetaVacia(int dirFd, const char *nombre)
{
    const int fd = openat(dirFd, nombre, O_RDONLY | O_DIRECTORY | O_CLOEXEC | O_NONBLOCK);
    if (fd < 0)
        return -1;
    DIR *d = fdopendir(fd);
    if (!d) {
        close(fd);
        return -1;
    }
    qint8 vacia = 1;
    while (dirent *e = readdir(d)) {
        if (e->d_name[0] != '.') {
            vacia = 0;
            break;
        }
    }
    closedir(d);
    return vacia;
}

} // namespace

void Lector::ordenarPorNombre(Entradas &e, bool ascendente)
{
    std::stable_sort(e.begin(), e.end(), [ascendente](const Entrada &a, const Entrada &b) {
        if (a.carpeta != b.carpeta)
            return a.carpeta;              // las carpetas siempre primero
        const int c = a.clave->compare(*b.clave);
        return ascendente ? c < 0 : c > 0;
    });
}

void Lector::listar(QObject *destino, std::shared_ptr<std::atomic<int>> generacion, int gen,
                    const QString &ruta, int modo, int primerId)
{
    QThreadPool::globalInstance()->start([destino, generacion, gen, ruta, modo, primerId] {
        auto *modelo = static_cast<ModeloCarpeta *>(destino);
        const QByteArray rutaLocal = QFile::encodeName(ruta);
        DIR *d = opendir(rutaLocal.constData());
        if (!d) {
            QMetaObject::invokeMethod(destino, [modelo, gen, modo] { modelo->recibirFin(gen, modo, Entradas(), 0, false); },
                                      Qt::QueuedConnection);
            return;
        }
        const int dirFd = dirfd(d);
        const QCollator collator = collatorNuevo();
        Entradas todas;
        todas.reserve(1024);
        Entradas tanda;
        QElapsedTimer reloj;
        reloj.start();
        int id = primerId;
        while (dirent *e = readdir(d)) {
            if (generacion->load() != gen)
                break;                                   // la persona ya se fue a otra carpeta
            if (e->d_name[0] == '.')
                continue;                                // ocultos (y . y ..)
            Entrada en;
            en.id = id++;
            en.nombre = QFile::decodeName(e->d_name);
            en.carpeta = esCarpeta(dirFd, e->d_name, e->d_type);
            if (!en.carpeta) {
                const int punto = en.nombre.lastIndexOf(QLatin1Char('.'));
                if (punto > 0)
                    en.extension = en.nombre.mid(punto + 1).toLower();
            }
            en.clave = collator.sortKey(en.nombre);
            todas.push_back(en);
            if (modo == 0) {
                tanda.push_back(std::move(en));
                if (int(tanda.size()) >= kTanda || reloj.elapsed() >= kTandaMs) {
                    QMetaObject::invokeMethod(destino, [modelo, gen, t = std::move(tanda)]() mutable { modelo->recibirLote(gen, std::move(t)); },
                                              Qt::QueuedConnection);
                    tanda = Entradas();
                    reloj.restart();
                }
            }
        }
        closedir(d);
        if (generacion->load() != gen)
            return;
        if (!tanda.empty())
            QMetaObject::invokeMethod(destino, [modelo, gen, t = std::move(tanda)]() mutable { modelo->recibirLote(gen, std::move(t)); },
                                      Qt::QueuedConnection);
        Lector::ordenarPorNombre(todas, true);
        struct stat st;
        const qint64 marca = stat(rutaLocal.constData(), &st) == 0 ? qint64(st.st_mtim.tv_sec) * 1000 + st.st_mtim.tv_nsec / 1000000 : 0;
        QMetaObject::invokeMethod(destino, [modelo, gen, modo, t = std::move(todas), marca]() mutable { modelo->recibirFin(gen, modo, std::move(t), marca, true); },
                                  Qt::QueuedConnection);
    });
}

void Lector::detallar(QObject *destino, std::shared_ptr<std::atomic<int>> generacion, int gen,
                      const QString &ruta, std::vector<std::pair<int, QString>> pedidos,
                      std::vector<bool> sonCarpetas, std::shared_ptr<Prioridad> prioridad)
{
    QThreadPool::globalInstance()->start([destino, generacion, gen, ruta, pedidos = std::move(pedidos),
                                          sonCarpetas = std::move(sonCarpetas), prioridad] {
        auto *modelo = static_cast<ModeloCarpeta *>(destino);
        const int dirFd = open(QFile::encodeName(ruta).constData(), O_RDONLY | O_DIRECTORY | O_CLOEXEC);
        if (dirFd < 0)
            return;
        const int n = int(pedidos.size());
        std::vector<bool> hecho(n, false);
        int hechos = 0;
        std::vector<Detalle> tanda;
        QElapsedTimer reloj;
        reloj.start();
        int cursor = 0;
        int ultimoDesde = -1;
        while (hechos < n) {
            if (generacion->load() != gen)
                break;
            // Primero lo que se ve: si la ventana pidió otra zona, se salta allá
            const int desde = std::clamp(prioridad->desde.load(), 0, std::max(0, n - 1));
            if (desde != ultimoDesde) {
                ultimoDesde = desde;
                cursor = desde;
            }
            while (cursor < n && hecho[cursor])
                ++cursor;
            if (cursor >= n) {
                cursor = 0;
                while (cursor < n && hecho[cursor])
                    ++cursor;
                if (cursor >= n)
                    break;
            }
            const int i = cursor;
            hecho[i] = true;
            ++hechos;
            const QByteArray nombre = QFile::encodeName(pedidos[i].second);
            Detalle det;
            det.id = pedidos[i].first;
            struct statx sx;
            if (statx(dirFd, nombre.constData(), 0, STATX_SIZE | STATX_MTIME | STATX_BTIME, &sx) == 0) {
                det.tamano = qint64(sx.stx_size);
                det.cambiado = qint64(sx.stx_mtime.tv_sec) * 1000 + sx.stx_mtime.tv_nsec / 1000000;
                det.creado = (sx.stx_mask & STATX_BTIME) ? qint64(sx.stx_btime.tv_sec) * 1000 + sx.stx_btime.tv_nsec / 1000000
                                                          : det.cambiado;
            }
            if (sonCarpetas[i])
                det.vacia = carpetaVacia(dirFd, nombre.constData());
            // Permisos (avisos y permisos § 6): junto con lo demás, después de pintar; tiene en cuenta
            // el dueño, el grupo y las listas de acceso
            det.restringido = faccessat(dirFd, nombre.constData(), R_OK | (sonCarpetas[i] ? X_OK : 0), AT_EACCESS) != 0
                              && errno == EACCES;
            tanda.push_back(det);
            if (int(tanda.size()) >= 512 || reloj.elapsed() >= 50) {
                QMetaObject::invokeMethod(destino, [modelo, gen, t = std::move(tanda)]() mutable { modelo->recibirDetalles(gen, std::move(t), false); },
                                          Qt::QueuedConnection);
                tanda = std::vector<Detalle>();
                reloj.restart();
            }
        }
        close(dirFd);
        if (generacion->load() != gen)
            return;
        QMetaObject::invokeMethod(destino, [modelo, gen, t = std::move(tanda)]() mutable { modelo->recibirDetalles(gen, std::move(t), true); },
                                  Qt::QueuedConnection);
    });
}

void Lector::listarKio(QObject *destino, int gen, const QString &ruta, int modo, int primerId)
{
    auto *modelo = static_cast<ModeloCarpeta *>(destino);
    auto *trabajo = KIO::listDir(QUrl(ruta), KIO::HideProgressInfo);
    auto todas = std::make_shared<Entradas>();
    auto id = std::make_shared<int>(primerId);
    QObject::connect(trabajo, &KIO::ListJob::entries, modelo, [todas, id](KIO::Job *, const KIO::UDSEntryList &lista) {
        const QCollator collator = collatorNuevo();
        for (const KIO::UDSEntry &u : lista) {
            const QString nombre = u.stringValue(KIO::UDSEntry::UDS_NAME);
            if (nombre.isEmpty() || nombre.startsWith(QLatin1Char('.')))
                continue;
            Entrada en;
            en.id = (*id)++;
            en.nombre = nombre;
            en.carpeta = u.isDir();
            if (!en.carpeta) {
                const int punto = nombre.lastIndexOf(QLatin1Char('.'));
                if (punto > 0)
                    en.extension = nombre.mid(punto + 1).toLower();
            }
            en.tamano = u.numberValue(KIO::UDSEntry::UDS_SIZE, -1);
            en.cambiado = u.numberValue(KIO::UDSEntry::UDS_MODIFICATION_TIME, 0) * 1000;
            en.creado = u.contains(KIO::UDSEntry::UDS_CREATION_TIME) ? u.numberValue(KIO::UDSEntry::UDS_CREATION_TIME) * 1000 : en.cambiado;
            en.detalles = true;
            en.clave = collator.sortKey(en.nombre);
            todas->push_back(std::move(en));
        }
    });
    QObject::connect(trabajo, &KJob::result, modelo, [modelo, gen, modo, todas](KJob *j) {
        if (j->error()) {
            modelo->recibirFin(gen, modo, Entradas(), 0, false);
            return;
        }
        Lector::ordenarPorNombre(*todas, true);
        modelo->recibirFin(gen, modo, std::move(*todas), QDateTime::currentMSecsSinceEpoch(), true);
    });
}
