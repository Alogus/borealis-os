// Borealis OS · Archivos · lo que se hace con los archivos (ver acciones.h)
#include "acciones.h"
#include "conflictos.h"

#include <KIO/CopyJob>
#include <KIO/DeleteJob>
#include <KIO/EmptyTrashJob>

#include <KJobUiDelegate>
#include <KUiServerV2JobTracker>

#include <QClipboard>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusMetaType>
#include <QDBusObjectPath>
#include <QDBusPendingCall>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <KFileUtils>

#include <QDir>
#include <QDirIterator>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QImageReader>
#include <QScreen>
#include <QMimeData>
#include <QHash>
#include <QPointer>
#include <QSet>
#include <QProcess>
#include <QStorageInfo>
#include <QThreadPool>
#include <QTimer>

#include <algorithm>
#include <memory>

#include <dirent.h>
#include <sys/stat.h>

namespace {

QList<QUrl> aUrls(const QStringList &rutas)
{
    QList<QUrl> r;
    r.reserve(rutas.size());
    for (const QString &x : rutas)
        r.append(x.contains(QLatin1String("://")) ? QUrl(x) : QUrl::fromLocalFile(x));
    return r;
}

QString padreDe(const QString &ruta)
{
    return QFileInfo(ruta).absolutePath();
}

// "Foto.jpg" ya existe → "Foto (restaurado).jpg", "Foto (restaurado 2).jpg"…
QString nombreLibre(const QString &ruta, const QString &marca)
{
    if (!QFileInfo::exists(ruta))
        return ruta;
    const QFileInfo fi(ruta);
    const QString base = fi.completeBaseName().isEmpty() ? fi.fileName() : fi.completeBaseName();
    const QString ext = fi.completeBaseName().isEmpty() || fi.suffix().isEmpty() ? QString() : QLatin1Char('.') + fi.suffix();
    for (int i = 1; i < 10000; ++i) {
        const QString n = i == 1 ? QStringLiteral("%1 (%2)%3").arg(base, marca, ext)
                                 : QStringLiteral("%1 (%2 %3)%4").arg(base, marca).arg(i).arg(ext);
        const QString r = fi.absolutePath() + QLatin1Char('/') + n;
        if (!QFileInfo::exists(r))
            return r;
    }
    return ruta;
}

// El avance de las tareas va a Aura con NUESTRO texto ("Copiando 248 archivos a «USB»"), no el de KDE.
// Regla de la ficha (entrega 3 § 3): lo que dura menos de 1 s no aparece. KDE ya espera 0,5 s antes de
// mostrar una tarea; aquí se espera otro medio segundo antes de dársela.
class RastreadorAura : public KUiServerV2JobTracker
{
public:
    using KUiServerV2JobTracker::KUiServerV2JobTracker;

    void seguir(KJob *trabajo, const QString &titulo)
    {
        m_titulos.insert(trabajo, titulo);
        connect(trabajo, &KJob::finished, this, [this, trabajo] {
            m_titulos.remove(trabajo);
            m_esperando.remove(trabajo);
            QTimer::singleShot(0, this, [this, trabajo] { m_destinos.remove(trabajo); });
        });
        QPointer<KJob> vivo = trabajo;
        QTimer::singleShot(500, this, [this, vivo] {
            if (!vivo || !m_titulos.contains(vivo.data()))
                return;
            m_mostrados.insert(vivo.data());
            registerJob(vivo.data());
            description(vivo.data(), m_titulos.value(vivo.data()), {}, {});
        });
    }
    // ¿Llegó a verse en Aura? (si no, fue una tarea instantánea)
    bool mostrado(KJob *trabajo) { return m_mostrados.remove(trabajo); }
    // Mientras la ventanita de conflictos espera, Aura dice "Esperando tu respuesta"
    void esperando(KJob *trabajo, bool si)
    {
        if (si)
            m_esperando.insert(trabajo);
        else
            m_esperando.remove(trabajo);
        if (m_mostrados.contains(trabajo))
            description(trabajo, m_titulos.value(trabajo), {}, {});
    }

protected:
    void description(KJob *trabajo, const QString &titulo, const std::pair<QString, QString> &campo1,
                     const std::pair<QString, QString> &campo2) override
    {
        if (campo2.second.startsWith(QLatin1Char('/')) || campo2.second.startsWith(QLatin1String("file:")))
            m_destinos.insert(trabajo, QUrl::fromUserInput(campo2.second).toLocalFile());
        if (m_esperando.contains(trabajo))
            KUiServerV2JobTracker::description(trabajo, QStringLiteral("Esperando tu respuesta"), {}, {});
        else
            KUiServerV2JobTracker::description(trabajo, m_titulos.value(trabajo, titulo), campo1, campo2);
    }

private:
    QHash<KJob *, QString> m_titulos;
    QSet<KJob *> m_mostrados;
    QSet<KJob *> m_esperando;
    QHash<KJob *, QString> m_destinos;

public:
    // El archivo que KIO decía estar copiando (por si no llegó la señal "copying")
    QString destinoActual(KJob *trabajo) { return m_destinos.take(trabajo); }
};

// Nombre del destino como lo ve la persona: "Inicio", "Este PC", la etiqueta del disco o la carpeta
QString nombreDestino(const QString &destino)
{
    const QString d = destino.endsWith(QLatin1Char('/')) && destino.size() > 1 ? destino.chopped(1) : destino;
    if (d == QDir::homePath())
        return QStringLiteral("Inicio");
    if (d == QLatin1String("/"))
        return QStringLiteral("Este PC");
    const QStorageInfo disco(d);
    if (disco.isValid() && disco.rootPath() == d && !disco.displayName().isEmpty())
        return disco.displayName();
    return QFileInfo(d).fileName();
}

// "«foto.jpg»" con uno; "248 archivos" o "12 elementos" (si hay carpetas) con varios
QString queCosa(const QList<QUrl> &urls)
{
    if (urls.size() == 1)
        return QStringLiteral("«%1»").arg(urls.first().fileName());
    bool carpetas = false;
    for (const QUrl &u : urls)
        if (u.isLocalFile() && QFileInfo(u.toLocalFile()).isDir()) {
            carpetas = true;
            break;
        }
    return QStringLiteral("%1 %2").arg(urls.size()).arg(carpetas ? QStringLiteral("elementos") : QStringLiteral("archivos"));
}

} // namespace

Acciones::Acciones(const QString &papelera, QObject *padre)
    : QObject(padre)
    , m_papelera(papelera)
    , m_rastreador(new RastreadorAura(this))
{
    connect(QGuiApplication::clipboard(), &QClipboard::dataChanged, this, &Acciones::leerPortapapeles);
    leerPortapapeles();
}

QString Acciones::cuantos(int n)
{
    return n == 1 ? QStringLiteral("1 elemento") : QStringLiteral("%1 elementos").arg(n);
}

// --- Copiar, cortar y pegar (atajos estándar: se entiende con las demás apps) -------------------------

void Acciones::ponerEnPortapapeles(const QStringList &rutas, bool cortar)
{
    if (rutas.isEmpty())
        return;
    auto *datos = new QMimeData;
    const QList<QUrl> urls = aUrls(rutas);
    datos->setUrls(urls);
    // KDE y GNOME marcan "cortar" cada uno a su manera
    datos->setData(QStringLiteral("application/x-kde-cutselection"), cortar ? "1" : "0");
    QByteArray gnome = cortar ? "cut" : "copy";
    for (const QUrl &u : urls)
        gnome += '\n' + u.toEncoded();
    datos->setData(QStringLiteral("x-special/gnome-copied-files"), gnome);
    QGuiApplication::clipboard()->setMimeData(datos);
}

void Acciones::copiar(const QStringList &rutas)
{
    ponerEnPortapapeles(rutas, false);
}

void Acciones::cortar(const QStringList &rutas)
{
    ponerEnPortapapeles(rutas, true);
}

void Acciones::leerPortapapeles()
{
    const QMimeData *datos = QGuiApplication::clipboard()->mimeData();
    const bool hay = datos && datos->hasUrls();
    QStringList cortados;
    if (hay && datos->data(QStringLiteral("application/x-kde-cutselection")) == "1") {
        for (const QUrl &u : datos->urls()) {
            if (u.isLocalFile())
                cortados.append(u.toLocalFile());
        }
    }
    if (hay == m_hayParaPegar && cortados == m_cortados)
        return;
    m_hayParaPegar = hay;
    m_cortados = cortados;
    Q_EMIT portapapelesChanged();
}

void Acciones::pegar(const QString &destino)
{
    const QMimeData *datos = QGuiApplication::clipboard()->mimeData();
    if (!datos || !datos->hasUrls() || destino.isEmpty() || destino == m_papelera)
        return;
    const QList<QUrl> urls = datos->urls();
    const bool cortado = datos->data(QStringLiteral("application/x-kde-cutselection")) == "1";
    if (cortado) {
        // Pegar lo cortado en su misma carpeta no hace nada
        QList<QUrl> mover;
        for (const QUrl &u : urls) {
            if (!(u.isLocalFile() && padreDe(u.toLocalFile()) == destino))
                mover.append(u);
        }
        if (mover.isEmpty())
            return;
        empezar(mover, destino, false);
        QGuiApplication::clipboard()->clear();      // lo cortado se pega una sola vez
    } else {
        empezar(urls, destino, true);
    }
}

// --- Papelera ---------------------------------------------------------------------------------------

void Acciones::moverAPapelera(const QStringList &rutas)
{
    if (rutas.isEmpty())
        return;
    const QString listo = rutas.size() == 1 ? QStringLiteral("«%1» fue a la Papelera").arg(QFileInfo(rutas.first()).fileName())
                                            : QStringLiteral("%1 fueron a la Papelera").arg(cuantos(int(rutas.size())));
    KIO::CopyJob *t = KIO::trash(aUrls(rutas), KIO::HideProgressInfo);
    // Para Deshacer: lo que quedó en la Papelera de Inicio ("trash:/0-foto.jpg" → …/Trash/files/foto.jpg)
    auto enPapelera = std::make_shared<QStringList>();
    connect(t, &KIO::CopyJob::copyingDone, this, [this, enPapelera](KIO::Job *, const QUrl &, const QUrl &a, const QDateTime &, bool, bool) {
        const QString n = a.path().section(QLatin1Char('/'), 1, 1);
        if (n.startsWith(QLatin1String("0-")) && !n.contains(QLatin1Char('/')))
            enPapelera->append(m_papelera + QLatin1Char('/') + n.mid(2));
    });
    connect(t, &KJob::result, this, [this, enPapelera, listo](KJob *j) {
        if (enPapelera->isEmpty())
            return;
        Paso p;
        p.tipo = Paso::Papelera;
        for (const QString &x : std::as_const(*enPapelera))
            p.pares.append({ x, QString() });
        const quint64 n = anotar(p);
        if (!j->error())
            avisarConDeshacer(listo, n, QString());
    });
    seguir(t, QStringLiteral("Moviendo %1 a la Papelera").arg(queCosa(aUrls(rutas))), listo);
}

void Acciones::eliminar(const QStringList &rutas)
{
    if (rutas.isEmpty())
        return;
    // En la Papelera: también su ficha de "dónde estaba"
    const QString info = QFileInfo(m_papelera).absolutePath() + QStringLiteral("/info/");
    auto *t = KIO::del(aUrls(rutas), KIO::HideProgressInfo);
    const QString papelera = m_papelera;
    connect(t, &KJob::result, this, [rutas, info, papelera](KJob *j) {
        if (j->error())
            return;
        for (const QString &r : rutas) {
            if (padreDe(r) == papelera)
                QFile::remove(info + QFileInfo(r).fileName() + QStringLiteral(".trashinfo"));
        }
    });
    seguir(t, QStringLiteral("Eliminando %1").arg(queCosa(aUrls(rutas))));
}

void Acciones::vaciarPapelera()
{
    seguir(KIO::emptyTrash(), QStringLiteral("Vaciando la Papelera"), QStringLiteral("La Papelera quedó vacía"));
}

void Acciones::restaurar(const QStringList &rutas)
{
    const QString carpetaInfo = QFileInfo(m_papelera).absolutePath() + QStringLiteral("/info/");
    int sinLugar = 0;
    for (const QString &r : rutas) {
        const QString nombre = QFileInfo(r).fileName();
        const QString info = carpetaInfo + nombre + QStringLiteral(".trashinfo");
        // "Path" va con %XX: se lee crudo para no perder nada
        QString original;
        QFile f(info);
        if (f.open(QIODevice::ReadOnly)) {
            for (const QByteArray &linea : f.readAll().split('\n')) {
                if (linea.startsWith("Path="))
                    original = QUrl::fromPercentEncoding(linea.mid(5).trimmed());
            }
        }
        if (original.isEmpty() || !original.startsWith(QLatin1Char('/'))) {
            ++sinLugar;
            continue;
        }
        QDir().mkpath(padreDe(original));
        const QString destino = nombreLibre(original, QStringLiteral("restaurado"));
        auto *t = KIO::moveAs(QUrl::fromLocalFile(r), QUrl::fromLocalFile(destino), KIO::HideProgressInfo);
        connect(t, &KJob::result, this, [info](KJob *j) {
            if (!j->error())
                QFile::remove(info);
        });
        seguir(t, QStringLiteral("Restaurando «%1»").arg(QFileInfo(destino).fileName()),
               rutas.size() == 1 ? QStringLiteral("«%1» volvió a su lugar").arg(QFileInfo(destino).fileName()) : QString());
    }
    if (sinLugar > 0)
        Q_EMIT aviso(sinLugar == 1 ? QStringLiteral("No sabemos de dónde vino uno de los elementos: arrástralo a donde quieras.")
                                   : QStringLiteral("No sabemos de dónde vinieron %1: arrástralos a donde quieras.").arg(cuantos(sinLugar)));
}

// --- Crear y cambiar nombre -------------------------------------------------------------------------

QString Acciones::carpetaNueva(const QString &destino)
{
    QString nombre = QStringLiteral("Carpeta nueva");
    for (int i = 2; QFileInfo::exists(destino + QLatin1Char('/') + nombre) && i < 10000; ++i)
        nombre = QStringLiteral("Carpeta nueva %1").arg(i);
    if (!QDir(destino).mkdir(nombre)) {
        Q_EMIT aviso(QStringLiteral("No se pudo crear la carpeta aquí."));
        return {};
    }
    Paso p;
    p.tipo = Paso::Carpeta;
    p.pares.append({ destino + QLatin1Char('/') + nombre, QString() });
    anotar(p);
    Q_EMIT cambio();
    return nombre;
}

QString Acciones::cambiarNombre(const QString &ruta, const QString &nuevoPedido)
{
    const QString nuevo = nuevoPedido.trimmed();
    const QString actual = QFileInfo(ruta).fileName();
    if (nuevo.isEmpty() || nuevo == actual)
        return {};
    if (nuevo.contains(QLatin1Char('/')))
        return QStringLiteral("El nombre no puede llevar «/».");
    if (nuevo == QLatin1String(".") || nuevo == QLatin1String(".."))
        return QStringLiteral("Ese nombre no se puede usar.");
    const QString destino = padreDe(ruta) + QLatin1Char('/') + nuevo;
    // Mismo nombre con otras mayúsculas: se permite (es el mismo archivo)
    if (QFileInfo::exists(destino) && nuevo.compare(actual, Qt::CaseInsensitive) != 0)
        return QStringLiteral("Ya hay algo llamado «%1» aquí.").arg(nuevo);
    if (!QFile::rename(ruta, destino))
        return QStringLiteral("No se pudo cambiar el nombre.");
    Paso p;
    p.tipo = Paso::Mover;
    p.pares.append({ destino, ruta });
    anotar(p);
    Q_EMIT cambio();
    return {};
}

// --- Soltar lo arrastrado ---------------------------------------------------------------------------

bool Acciones::mismoDisco(const QString &a, const QString &b) const
{
    struct stat sa, sb;
    if (stat(QFile::encodeName(a).constData(), &sa) != 0 || stat(QFile::encodeName(b).constData(), &sb) != 0)
        return false;
    return sa.st_dev == sb.st_dev;
}

void Acciones::soltar(const QStringList &urlsTexto, const QString &destino, bool copiar)
{
    soltarComo(urlsTexto, destino, copiar ? QStringLiteral("copiar") : QString());
}

void Acciones::avisarRetirado(const QString &nombre)
{
    avisarEnAura(QStringLiteral("Retiraste «%1» sin expulsarla").arg(nombre),
                 QStringLiteral("La próxima vez, expúlsala primero para no perder nada."), true);
}

void Acciones::soltarComo(const QStringList &urlsTexto, const QString &destino, const QString &modo)
{
    const bool copiar = modo == QLatin1String("copiar");
    const bool forzarMover = modo == QLatin1String("mover");
    if (destino.isEmpty() || destino == QLatin1String("equipo"))
        return;
    QStringList rutas;
    for (const QString &t : urlsTexto) {
        const QUrl u(t);
        const QString r = u.isLocalFile() ? u.toLocalFile() : t;
        if (r.isEmpty() || r == destino || destino.startsWith(r + QLatin1Char('/')))
            continue;                    // una carpeta no se suelta dentro de sí misma
        rutas.append(r);
    }
    if (rutas.isEmpty())
        return;
    if (destino == m_papelera) {
        moverAPapelera(rutas);
        return;
    }
    // Lo que llega de internet (una imagen del navegador) siempre se copia
    const bool remoto = rutas.first().contains(QLatin1String("://"));
    const bool copia = copiar || remoto || (!forzarMover && !mismoDisco(rutas.first(), destino));
    if (copia) {
        empezar(aUrls(rutas), destino, true);
        return;
    }
    QStringList mover;
    for (const QString &r : rutas) {
        if (padreDe(r) != destino)       // soltar en su misma carpeta no hace nada
            mover.append(r);
    }
    if (mover.isEmpty())
        return;
    empezar(aUrls(mover), destino, false);
}

// --- Antes de empezar (entrega 3 § 3.1): que se pueda guardar, que quepa y que la memoria lo admita ----

namespace {
struct Medida {
    qint64 total = 0;              // lo que pesa todo
    QStringList grandes;           // archivos de 4 GB o más (FAT32 no los admite)
    QList<QUrl> sinGrandes;        // lo de arriba sin los archivos grandes sueltos
    qint64 pesoGrandesSueltos = 0;
};
constexpr qint64 kLimiteFat = 4294967295LL;   // 4 GB menos 1 byte

Medida medir(const QList<QUrl> &urls)
{
    Medida m;
    for (const QUrl &u : urls) {
        if (!u.isLocalFile()) {
            m.sinGrandes << u;
            continue;
        }
        const QFileInfo fi(u.toLocalFile());
        if (fi.isDir() && !fi.isSymLink()) {
            QDirIterator it(fi.absoluteFilePath(), QDir::Files | QDir::Hidden | QDir::System | QDir::NoDotAndDotDot,
                            QDirIterator::Subdirectories);
            while (it.hasNext()) {
                it.next();
                const QFileInfo f = it.fileInfo();
                if (f.isSymLink())
                    continue;
                m.total += f.size();
                if (f.size() > kLimiteFat)
                    m.grandes << f.fileName();
            }
            m.sinGrandes << u;
        } else {
            m.total += fi.size();
            if (fi.size() > kLimiteFat) {
                m.grandes << fi.fileName();
                m.pesoGrandesSueltos += fi.size();
            } else {
                m.sinGrandes << u;
            }
        }
    }
    return m;
}

QString tamanoTexto(qint64 b)
{
    const double gb = double(b) / 1e9;
    if (gb >= 1)
        return QString::number(gb, 'f', gb >= 10 ? 0 : 1).replace(QLatin1Char('.'), QLatin1Char(',')) + QStringLiteral(" GB");
    const double mb = double(b) / 1e6;
    return QString::number(std::max(1.0, mb), 'f', 0) + QStringLiteral(" MB");
}
} // namespace

void Acciones::empezar(const QList<QUrl> &urls, const QString &destino, bool esCopia)
{
    const QString nombre = nombreDestino(destino);
    if (!QFileInfo(destino).isWritable()) {
        avisarEnAura(QStringLiteral("No puedes guardar en «%1»").arg(nombre), QString(), true);
        Q_EMIT aviso(QStringLiteral("No puedes guardar en «%1».").arg(nombre));
        return;
    }
    // Mover dentro del mismo disco no ocupa espacio nuevo: empieza ya
    const bool ocupa = esCopia || (urls.first().isLocalFile() && !mismoDisco(urls.first().toLocalFile(), destino));
    if (!ocupa) {
        lanzar(urls, destino, esCopia);
        return;
    }
    // Medir puede tardar con carpetas grandes: se hace aparte, sin trabar la ventana
    QThreadPool::globalInstance()->start([this, urls, destino, esCopia, nombre] {
        const Medida m = medir(urls);
        QMetaObject::invokeMethod(this, [this, m, urls, destino, esCopia, nombre] {
            QStorageInfo disco(destino);
            const QString fs = QString::fromLatin1(disco.fileSystemType()).toLower();
            const bool fat = fs == QLatin1String("vfat") || fs == QLatin1String("msdos") || fs == QLatin1String("fat");
            QList<QUrl> lista = urls;
            qint64 total = m.total;
            if (fat && !m.grandes.isEmpty()) {
                avisarEnAura(m.grandes.size() == 1
                                 ? QStringLiteral("«%1» pesa más de 4 GB y «%2» no admite archivos tan grandes").arg(m.grandes.first(), nombre)
                                 : QStringLiteral("%1 archivos pesan más de 4 GB y «%2» no admite archivos tan grandes").arg(m.grandes.size()).arg(nombre),
                             QString(), true);
                // El resto de la copia sigue
                lista = m.sinGrandes;
                total -= m.pesoGrandesSueltos;
                if (lista.isEmpty())
                    return;
            }
            disco.refresh();
            const qint64 libre = disco.bytesAvailable();
            if (libre >= 0 && total > libre) {
                avisarEnAura(QStringLiteral("No cabe en «%1»: faltan %2").arg(nombre, tamanoTexto(total - libre)), QString(), true);
                Q_EMIT aviso(QStringLiteral("No cabe en «%1».").arg(nombre));
                return;
            }
            lanzar(lista, destino, esCopia);
        }, Qt::QueuedConnection);
    });
}

void Acciones::lanzar(const QList<QUrl> &urls, const QString &destino, bool esCopia)
{
    const QUrl a = QUrl::fromLocalFile(destino);
    KIO::CopyJob *t = esCopia ? KIO::copy(urls, a, KIO::HideProgressInfo) : KIO::move(urls, a, KIO::HideProgressInfo);
    // Para Deshacer: lo que llegó a la carpeta (solo lo de arriba, no lo de adentro de cada carpeta)
    auto llegados = std::make_shared<QList<QPair<QString, QString>>>();
    connect(t, &KIO::CopyJob::copyingDone, this, [llegados, destino](KIO::Job *, const QUrl &de, const QUrl &a, const QDateTime &, bool, bool) {
        if (a.isLocalFile() && QFileInfo(a.toLocalFile()).absolutePath() == QFileInfo(destino).absoluteFilePath())
            llegados->append({ a.toLocalFile(), de.isLocalFile() ? de.toLocalFile() : QString() });
    });
    connect(t, &KJob::result, this, [this, llegados, esCopia, destino, urls](KJob *j) {
        if (llegados->isEmpty())
            return;
        Paso p;
        p.tipo = esCopia ? Paso::Copia : Paso::Mover;
        p.pares = *llegados;
        const quint64 n = anotar(p);
        // Mover: Aura ofrece Deshacer 6 s (entrega 3 § 3.3)
        if (!esCopia && !j->error())
            avisarConDeshacer(QStringLiteral("Listo: %1 en «%2»").arg(queCosa(urls), nombreDestino(destino)), n, destino);
    });
    // Conflictos (§ 3.2): la ventanita de Archivos decide; nunca un diálogo de KDE
    auto *delegado = new KJobUiDelegate(KJobUiDelegate::Flags{});
    auto *preguntador = new Preguntador(delegado);
    t->setUiDelegate(delegado);
    connect(preguntador, &Preguntador::pregunta, this, [this, preguntador](KJob *j, const QVariantMap &datos) {
        QVariantMap d = datos;
        d.insert(QStringLiteral("carpeta"), nombreDestino(datos.value(QStringLiteral("carpetaRuta")).toString()));
        m_preguntas.append({ QPointer<KJob>(j), QPointer<Preguntador>(preguntador), d });
        // Si la tarea termina (por ejemplo, se canceló en Aura), su pregunta se va
        connect(j, &KJob::finished, this, [this, j] {
            const bool eraLaActual = !m_preguntas.isEmpty() && m_preguntas.first().trabajo == j;
            m_preguntas.removeIf([j](const Pregunta &p) { return !p.trabajo || p.trabajo == j; });
            if (eraLaActual)
                Q_EMIT conflictoChanged();
        });
        static_cast<RastreadorAura *>(m_rastreador)->esperando(j, true);
        if (m_preguntas.size() == 1)
            Q_EMIT conflictoChanged();
    });
    seguir(t, QStringLiteral("%1 %2 a «%3»").arg(esCopia ? QStringLiteral("Copiando") : QStringLiteral("Moviendo"),
                                                 queCosa(urls), nombreDestino(destino)),
           {}, destino, esCopia);
}

QString Acciones::urisDe(const QStringList &rutas) const
{
    QStringList r;
    for (const QString &x : rutas)
        r.append(QString::fromLatin1(QUrl::fromLocalFile(x).toEncoded()));
    return r.join(QStringLiteral("\r\n"));
}

QString Acciones::urlDe(const QString &ruta) const
{
    return QString::fromLatin1(QUrl::fromLocalFile(ruta).toEncoded());
}

int Acciones::contar(const QString &ruta) const
{
    int n = 0;
    if (DIR *d = opendir(QFile::encodeName(ruta).constData())) {
        while (dirent *e = readdir(d)) {
            if (e->d_name[0] != '.' && ++n >= 100000)
                break;
        }
        closedir(d);
    }
    return n;
}

// --- Seguir un trabajo: su avance va en la barra de estado (en Aura en la entrega 3) ------------------

void Acciones::seguir(KJob *trabajo, const QString &texto, const QString &listo, const QString &destino, bool esCopia)
{
    ++m_trabajos;
    // Tareas largas: el avance va en Aura (entrega 3 § 3), nunca una ventana aparte
    auto *rastreador = static_cast<RastreadorAura *>(m_rastreador);
    rastreador->seguir(trabajo, texto);
    if (!destino.isEmpty()) {
        // El archivo que se está copiando ahora: si se cancela, no queda a medias
        auto aMedias = std::make_shared<QString>();
        auto completos = std::make_shared<QSet<QString>>();
        if (auto *copia = qobject_cast<KIO::CopyJob *>(trabajo)) {
            connect(copia, &KIO::CopyJob::copying, this, [aMedias](KIO::Job *, const QUrl &, const QUrl &a) {
                *aMedias = a.isLocalFile() ? a.toLocalFile() : QString();
            });
            connect(copia, &KIO::CopyJob::copyingDone, this, [aMedias, completos](KIO::Job *, const QUrl &, const QUrl &a, const QDateTime &, bool, bool) {
                if (!a.isLocalFile())
                    return;
                completos->insert(a.toLocalFile());
                if (a.toLocalFile() == *aMedias)
                    aMedias->clear();
            });
        }
        connect(trabajo, &KJob::result, this, [this, rastreador, destino, esCopia, aMedias, completos](KJob *j) {
            const bool seVio = rastreador->mostrado(j);
            const QString segunKde = rastreador->destinoActual(j);
            if (j->error() == KJob::KilledJobError) {
                // El archivo a medias se borra. El que copia puede tardar un momento en soltarlo (en las
                // carpetas compartidas no se puede borrar mientras está abierto): se insiste unos segundos.
                const QString medio = !aMedias->isEmpty() ? *aMedias : segunKde;
                if (!medio.isEmpty() && !completos->contains(medio)) {
                    for (int ms : { 0, 400, 1200, 3000, 6000 })
                        QTimer::singleShot(ms, this, [medio] {
                            if (QFileInfo(medio).isFile())
                                QFile::remove(medio);
                        });
                }
                // Cancelar no deja nada a medias: lo que llegó completo se queda (respuestas de diseño § 5)
                const qulonglong hechos = j->processedAmount(KJob::Files);
                const qulonglong total = j->totalAmount(KJob::Files);
                if (total > 1)
                    avisarEnAura(QStringLiteral("Se %1 %2 de %3. Cancelaste el resto")
                                     .arg(esCopia ? QStringLiteral("copiaron") : QStringLiteral("movieron"))
                                     .arg(hechos).arg(total), QString());
                else
                    avisarEnAura(esCopia ? QStringLiteral("Cancelaste la copia") : QStringLiteral("Cancelaste el movimiento"), QString());
                return;
            }
            // Instantánea y hacia una carpeta que no está a la vista: una línea corta (respuestas § 6)
            if (esCopia && !j->error() && !seVio && destino != m_carpetaVista)
                avisarEnAura(QStringLiteral("%1 en «%2»").arg(esCopia ? QStringLiteral("Copiado") : QStringLiteral("Movido"),
                                                               nombreDestino(destino)), QString());
        });
    } else {
        connect(trabajo, &KJob::result, this, [rastreador](KJob *j) { rastreador->mostrado(j); });
    }
    m_texto = texto + QStringLiteral("…");
    Q_EMIT trabajoChanged();
    connect(trabajo, &KJob::percentChanged, this, [this, texto](KJob *, unsigned long p) {
        m_texto = QStringLiteral("%1 · %2 %").arg(texto).arg(p);
        Q_EMIT trabajoChanged();
    });
    connect(trabajo, &KJob::result, this, [this, listo](KJob *j) {
        --m_trabajos;
        if (m_trabajos == 0)
            m_texto.clear();
        Q_EMIT trabajoChanged();
        Q_EMIT cambio();
        if (j->error() && j->error() != KJob::KilledJobError)
            Q_EMIT aviso(j->errorString());
        else if (!listo.isEmpty())
            Q_EMIT aviso(listo);
    });
    // Los trabajos de KIO arrancan solos
}

void Acciones::expulsar(const QString &ruta, const QString &nombre)
{
    const QString disp = QString::fromUtf8(QStorageInfo(ruta).device());
    if (!disp.startsWith(QLatin1String("/dev/"))) {
        Q_EMIT aviso(QStringLiteral("No se pudo expulsar «%1».").arg(nombre));
        return;
    }
    auto *desmontar = new QProcess(this);
    connect(desmontar, &QProcess::finished, this, [this, desmontar, disp, nombre](int codigo, QProcess::ExitStatus estado) {
        desmontar->deleteLater();
        if (estado != QProcess::NormalExit || codigo != 0) {
            Q_EMIT aviso(QStringLiteral("No se pudo expulsar «%1»: algo la está usando.").arg(nombre));
            return;
        }
        // Apagar la memoria (si no se puede, igual ya es seguro sacarla)
        QProcess::startDetached(QStringLiteral("udisksctl"),
                                {QStringLiteral("power-off"), QStringLiteral("-b"), disp, QStringLiteral("--no-user-interaction")});
        avisarEnAura(QStringLiteral("Ya puedes retirar «%1»").arg(nombre), QString());
        Q_EMIT aviso(QStringLiteral("Ya puedes retirar «%1».").arg(nombre));
        Q_EMIT cambio();
    });
    desmontar->start(QStringLiteral("udisksctl"),
                     {QStringLiteral("unmount"), QStringLiteral("-b"), disp, QStringLiteral("--no-user-interaction")});
}

// --- Deshacer (entrega 3 § 3.3): una pila propia de las últimas 10 acciones ---------------------------

quint64 Acciones::anotar(Paso paso)
{
    paso.n = ++m_serie;
    m_pasos.append(paso);
    while (m_pasos.size() > 10)
        m_pasos.removeFirst();
    return paso.n;
}

void Acciones::deshacer()
{
    if (m_pasos.isEmpty()) {
        Q_EMIT aviso(QStringLiteral("No hay nada para deshacer."));
        return;
    }
    deshacerPaso(m_pasos.takeLast());
}

void Acciones::deshacerSerie(quint64 n)
{
    for (int i = m_pasos.size() - 1; i >= 0; --i) {
        if (m_pasos.at(i).n == n) {
            deshacerPaso(m_pasos.takeAt(i));
            return;
        }
    }
}

void Acciones::deshacerPaso(const Paso &p)
{
    switch (p.tipo) {
    case Paso::Mover: {
        // Cada cosa vuelve a donde estaba (si allí ya hay algo con ese nombre, no se pisa)
        int fallos = 0;
        for (const auto &[ahora, antes] : p.pares) {
            if (antes.isEmpty() || !QFileInfo::exists(ahora) || QFileInfo::exists(antes)) {
                ++fallos;
                continue;
            }
            if (mismoDisco(ahora, QFileInfo(antes).absolutePath()) && QFile::rename(ahora, antes))
                continue;
            auto *t = KIO::moveAs(QUrl::fromLocalFile(ahora), QUrl::fromLocalFile(antes), KIO::HideProgressInfo);
            seguir(t, QStringLiteral("Deshaciendo"));
        }
        Q_EMIT aviso(fallos ? QStringLiteral("Deshecho, salvo %1 que ya no se podía mover.").arg(cuantos(fallos))
                            : QStringLiteral("Deshecho."));
        break;
    }
    case Paso::Copia: {
        // Las copias se van a la Papelera (por si acaso, no se borran del todo)
        QStringList copias;
        for (const auto &par : p.pares)
            if (QFileInfo::exists(par.first))
                copias << par.first;
        if (!copias.isEmpty())
            seguir(KIO::trash(aUrls(copias), KIO::HideProgressInfo), QStringLiteral("Deshaciendo"));
        Q_EMIT aviso(QStringLiteral("Deshecho: las copias fueron a la Papelera."));
        break;
    }
    case Paso::Papelera: {
        QStringList rutas;
        for (const auto &par : p.pares)
            if (QFileInfo::exists(par.first))
                rutas << par.first;
        if (!rutas.isEmpty())
            restaurar(rutas);
        Q_EMIT aviso(QStringLiteral("Deshecho: volvió de la Papelera."));
        break;
    }
    case Paso::Carpeta: {
        const QString c = p.pares.isEmpty() ? QString() : p.pares.first().first;
        if (!c.isEmpty() && QDir().rmdir(c))
            Q_EMIT aviso(QStringLiteral("Deshecho."));
        else if (!c.isEmpty())
            Q_EMIT aviso(QStringLiteral("La carpeta ya tiene cosas: no se quita."));
        break;
    }
    }
    Q_EMIT cambio();
}

void Acciones::escucharAura()
{
    if (!m_escuchaAura) {
        m_escuchaAura = true;
        QDBusConnection::sessionBus().connect(QStringLiteral("org.freedesktop.Notifications"),
                                              QStringLiteral("/org/freedesktop/Notifications"),
                                              QStringLiteral("org.freedesktop.Notifications"), QStringLiteral("ActionInvoked"),
                                              this, SLOT(accionEnAura(uint, QString)));
    }
}

// Aviso en Aura con "Deshacer" (6 s) y, si hay carpeta, "Abrir carpeta"
void Acciones::avisarConDeshacer(const QString &titulo, quint64 serie, const QString &carpeta)
{
    escucharAura();
    QDBusMessage m = QDBusMessage::createMethodCall(QStringLiteral("org.freedesktop.Notifications"),
                                                    QStringLiteral("/org/freedesktop/Notifications"),
                                                    QStringLiteral("org.freedesktop.Notifications"), QStringLiteral("Notify"));
    QVariantMap pistas;
    pistas.insert(QStringLiteral("desktop-entry"), QStringLiteral("org.borealis.archivos"));
    QStringList acciones{ QStringLiteral("deshacer"), QStringLiteral("Deshacer") };
    if (!carpeta.isEmpty())
        acciones << QStringLiteral("carpeta") << QStringLiteral("Abrir carpeta");
    m << QStringLiteral("Archivos") << uint(0) << QStringLiteral("borealis-archivos") << titulo << QString() << acciones
      << pistas << int(6000);
    auto *espera = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(m), this);
    connect(espera, &QDBusPendingCallWatcher::finished, this, [this, serie, carpeta](QDBusPendingCallWatcher *w) {
        w->deleteLater();
        QDBusPendingReply<uint> r = *w;
        if (!r.isError())
            m_avisosAura.insert(r.value(), { serie, carpeta });
    });
}

// --- Usar como fondo del escritorio (os-fondo-propio § 2) ---------------------------------------
void Acciones::usarComoFondo(const QString &ruta)
{
    auto correr = [](const QStringList &args) {
        QProcess p;
        p.start(QStringLiteral("borealis-fondo"), args);
        p.waitForFinished(15000);
        return p.exitCode() == 0 ? QString::fromUtf8(p.readAllStandardOutput()).trimmed() : QString();
    };
    const QString anterior = correr({});
    const QString copia = correr({ QStringLiteral("usar"), ruta, QStringLiteral("llenar") });
    if (copia.isEmpty()) {
        avisarEnAura(QStringLiteral("No pudimos abrir esa imagen"), QStringLiteral("Prueba con otra."), true);
        return;
    }
    // ¿Es pequeña para la pantalla principal? (en píxeles reales)
    bool pequena = false;
    if (QScreen *pantalla = QGuiApplication::primaryScreen()) {
        const QSize tam = QImageReader(copia).size();
        const QSize p = pantalla->size() * pantalla->devicePixelRatio();
        pequena = tam.isValid() && (tam.width() < p.width() || tam.height() < p.height());
    }
    escucharAura();
    QDBusMessage m = QDBusMessage::createMethodCall(QStringLiteral("org.freedesktop.Notifications"),
                                                    QStringLiteral("/org/freedesktop/Notifications"),
                                                    QStringLiteral("org.freedesktop.Notifications"), QStringLiteral("Notify"));
    QVariantMap pistas;
    pistas.insert(QStringLiteral("desktop-entry"), QStringLiteral("org.borealis.archivos"));
    const QStringList acciones{ QStringLiteral("fondo-deshacer"), QStringLiteral("Deshacer"),
                                QStringLiteral("fondo-ajustar"), QStringLiteral("Ajustar") };
    m << QStringLiteral("Archivos") << uint(0) << QStringLiteral("borealis-archivos")
      << (pequena ? QStringLiteral("Listo, es tu fondo. Es pequeña para tu pantalla y puede verse borrosa")
                  : QStringLiteral("Listo, es tu fondo"))
      << QString() << acciones << pistas << int(8000);
    auto *espera = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(m), this);
    connect(espera, &QDBusPendingCallWatcher::finished, this, [this, anterior, copia](QDBusPendingCallWatcher *w) {
        w->deleteLater();
        QDBusPendingReply<uint> r = *w;
        if (!r.isError())
            m_avisosFondo.insert(r.value(), { anterior, copia });
    });
}

void Acciones::accionEnAura(uint id, const QString &accion)
{
    if (m_avisosFondo.contains(id)) {
        const auto [anterior, copia] = m_avisosFondo.take(id);
        if (accion == QLatin1String("fondo-deshacer")) {
            // Vuelve el fondo de antes y se quita la copia (el original nunca se toca)
            QProcess *p = new QProcess(this);
            connect(p, &QProcess::finished, this, [p, copia, anterior] {
                p->deleteLater();
                if (!copia.isEmpty() && copia != anterior)
                    QProcess::startDetached(QStringLiteral("borealis-fondo"), { QStringLiteral("quitar"), copia });
            });
            p->start(QStringLiteral("borealis-fondo"), { QStringLiteral("poner"), anterior.isEmpty() ? QStringLiteral("Borealis") : anterior });
        } else if (accion == QLatin1String("fondo-ajustar")) {
            // Ajustes en la vista previa de "Tu imagen", con esa imagen
            QProcess::startDetached(QStringLiteral("borealis-ajustes"), { QStringLiteral("fondo:") + copia });
        }
        return;
    }
    if (!m_avisosAura.contains(id))
        return;
    const auto [serie, carpeta] = m_avisosAura.take(id);
    if (accion == QLatin1String("deshacer"))
        deshacerSerie(serie);
    else if (accion == QLatin1String("carpeta") && !carpeta.isEmpty())
        QProcess::startDetached(QStringLiteral("borealis-archivos"), { carpeta });
}

QVariantMap Acciones::conflicto() const
{
    return m_preguntas.isEmpty() ? QVariantMap() : m_preguntas.first().datos;
}

void Acciones::responder(const QString &que, bool todos)
{
    if (m_preguntas.isEmpty())
        return;
    const Pregunta p = m_preguntas.takeFirst();
    if (p.trabajo && p.quien) {
        static_cast<RastreadorAura *>(m_rastreador)->esperando(p.trabajo.data(), false);
        KIO::RenameDialog_Result r = KIO::Result_Cancel;
        QUrl nuevo;
        if (que == QLatin1String("reemplazar")) {
            r = todos ? KIO::Result_OverwriteAll : KIO::Result_Overwrite;
        } else if (que == QLatin1String("saltar")) {
            r = todos ? KIO::Result_AutoSkip : KIO::Result_Skip;
        } else if (que == QLatin1String("ambos")) {
            if (todos) {
                r = KIO::Result_AutoRename;
            } else {
                // La que llega queda como "foto (1).jpg"
                const QUrl dest = p.datos.value(QStringLiteral("destUrl")).toUrl();
                const QUrl carpeta = dest.adjusted(QUrl::RemoveFilename);
                nuevo = carpeta;
                nuevo.setPath(carpeta.path() + KFileUtils::suggestName(carpeta, dest.fileName()));
                r = KIO::Result_Rename;
            }
        }
        Q_EMIT p.quien->askUserRenameResult(r, nuevo, p.trabajo.data());
    }
    Q_EMIT conflictoChanged();
}

// --- Cambiar el nombre de un disco (entrega 3 § 4): la etiqueta real, guardada en el disco ---------------
// udisks2: Filesystem.SetLabel. Si el formato no deja cambiarla montado (NTFS, a veces FAT):
// Unmount → SetLabel → Mount, y Archivos sigue la nueva ruta.

namespace {
const QString kUDisks = QStringLiteral("org.freedesktop.UDisks2");

QDBusMessage llamadaUDisks(const QString &objeto, const QString &interfaz, const QString &metodo, const QVariantList &args)
{
    QDBusMessage m = QDBusMessage::createMethodCall(kUDisks, objeto, interfaz, metodo);
    m.setArguments(args);
    m.setInteractiveAuthorizationAllowed(true);     // discos internos: pide la contraseña una vez
    return m;
}
} // namespace

void Acciones::pedirUDisks(const QDBusMessage &m, std::function<void(const QDBusMessage &)> listo)
{
    auto *w = new QDBusPendingCallWatcher(QDBusConnection::systemBus().asyncCall(m, 60000), this);
    connect(w, &QDBusPendingCallWatcher::finished, this, [w, listo] {
        w->deleteLater();
        listo(w->reply());
    });
}

void Acciones::nombrarDisco(const QString &ruta, const QString &pedido)
{
    qDBusRegisterMetaType<QList<QDBusObjectPath>>();
    QStorageInfo disco(ruta);
    const QString dispositivo = QString::fromUtf8(disco.device());
    const QString viejo = disco.name().isEmpty() ? QStringLiteral("Memoria USB") : disco.name();
    const QString formato = QString::fromLatin1(disco.fileSystemType()).toLower();
    QString nombre = pedido.trimmed();
    if (formato == QLatin1String("vfat") || formato == QLatin1String("msdos"))
        nombre = nombre.toUpper();                     // FAT32 lo guarda en mayúsculas
    if (!dispositivo.startsWith(QLatin1String("/dev/")) || nombre == disco.name())
        return;
    if (m_trabajos > 0) {
        Q_EMIT aviso(QStringLiteral("Espera a que termine la copia."));
        return;
    }
    m_nombrando = ruta;
    Q_EMIT nombrandoChanged();
    const auto fallo = [this, viejo](const QString &texto) {
        m_nombrando.clear();
        Q_EMIT nombrandoChanged();
        Q_EMIT aviso(texto.isEmpty() ? QStringLiteral("No se pudo cambiar el nombre de «%1».").arg(viejo) : texto);
    };
    const auto terminar = [this, ruta, nombre](const QString &nuevaRuta) {
        m_nombrando.clear();
        Q_EMIT nombrandoChanged();
        avisarEnAura(QStringLiteral("Ahora se llama «%1»").arg(nombre.isEmpty() ? QStringLiteral("Memoria USB") : nombre), QString());
        Q_EMIT discoNombrado(ruta, nuevaRuta.isEmpty() ? ruta : nuevaRuta);
        Q_EMIT cambio();
    };
    // 1) Qué objeto de udisks es este disco
    QVariantMap espec;
    espec.insert(QStringLiteral("path"), dispositivo);
    pedirUDisks(llamadaUDisks(QStringLiteral("/org/freedesktop/UDisks2/Manager"), QStringLiteral("org.freedesktop.UDisks2.Manager"),
                              QStringLiteral("ResolveDevice"), { espec, QVariantMap() }),
                [this, nombre, viejo, fallo, terminar](const QDBusMessage &r) {
        const QList<QDBusObjectPath> objetos = r.arguments().isEmpty() ? QList<QDBusObjectPath>()
                                                : qdbus_cast<QList<QDBusObjectPath>>(r.arguments().first());
        if (r.type() == QDBusMessage::ErrorMessage || objetos.isEmpty()) {
            fallo(QString());
            return;
        }
        const QString obj = objetos.first().path();
        const QString fs = QStringLiteral("org.freedesktop.UDisks2.Filesystem");
        // 2) Poner la etiqueta con el disco montado
        pedirUDisks(llamadaUDisks(obj, fs, QStringLiteral("SetLabel"), { nombre, QVariantMap() }),
                    [this, obj, fs, nombre, viejo, fallo, terminar](const QDBusMessage &r2) {
            if (r2.type() != QDBusMessage::ErrorMessage) {
                terminar(QString());
                return;
            }
            if (r2.errorName().contains(QLatin1String("NotAuthorized"))) {
                fallo(QStringLiteral("No tienes permiso para cambiar el nombre de «%1».").arg(viejo));
                return;
            }
            // 3) Este formato pide soltar el disco un instante: desmontar, poner la etiqueta y montar
            pedirUDisks(llamadaUDisks(obj, fs, QStringLiteral("Unmount"), { QVariantMap() }),
                        [this, obj, fs, nombre, viejo, fallo, terminar](const QDBusMessage &r3) {
                if (r3.type() == QDBusMessage::ErrorMessage) {
                    fallo(r3.errorName().contains(QLatin1String("DeviceBusy"))
                              ? QStringLiteral("Algo está usando «%1». Ciérralo y vuelve a intentarlo.").arg(viejo)
                              : QString());
                    return;
                }
                pedirUDisks(llamadaUDisks(obj, fs, QStringLiteral("SetLabel"), { nombre, QVariantMap() }),
                            [this, obj, fs, viejo, fallo, terminar](const QDBusMessage &r4) {
                    const bool bien = r4.type() != QDBusMessage::ErrorMessage;
                    // Se vuelve a montar siempre (aunque la etiqueta no se haya podido poner)
                    pedirUDisks(llamadaUDisks(obj, fs, QStringLiteral("Mount"), { QVariantMap() }),
                                [bien, viejo, fallo, terminar](const QDBusMessage &r5) {
                        const QString nueva = r5.type() != QDBusMessage::ErrorMessage && !r5.arguments().isEmpty()
                                                  ? r5.arguments().first().toString() : QString();
                        if (bien)
                            terminar(nueva);
                        else
                            fallo(QString());
                    });
                });
            });
        });
    });
}

void Acciones::avisar(const QString &titulo, const QString &texto, bool permiso)
{
    QDBusMessage m = QDBusMessage::createMethodCall(QStringLiteral("org.freedesktop.Notifications"),
                                                    QStringLiteral("/org/freedesktop/Notifications"),
                                                    QStringLiteral("org.freedesktop.Notifications"), QStringLiteral("Notify"));
    QVariantMap pistas;
    pistas.insert(QStringLiteral("desktop-entry"), QStringLiteral("org.borealis.archivos"));
    if (permiso)
        pistas.insert(QStringLiteral("category"), QStringLiteral("x-borealis.permiso"));
    m << QStringLiteral("Archivos") << uint(0) << QStringLiteral("borealis-archivos") << titulo << texto << QStringList()
      << pistas << int(-1);
    QDBusConnection::sessionBus().asyncCall(m);
}

void Acciones::avisarEnAura(const QString &titulo, const QString &texto, bool problema)
{
    QDBusMessage m = QDBusMessage::createMethodCall(QStringLiteral("org.freedesktop.Notifications"),
                                                    QStringLiteral("/org/freedesktop/Notifications"),
                                                    QStringLiteral("org.freedesktop.Notifications"), QStringLiteral("Notify"));
    QVariantMap pistas;
    pistas.insert(QStringLiteral("desktop-entry"), QStringLiteral("org.borealis.archivos"));
    // Problemas (no cabe, sin permiso…): por ahora un aviso normal. El "urgente" de Aura abre una
    // tarjeta que no se va sola, demasiado para esto; el color Nova queda anotado para diseño.
    Q_UNUSED(problema)
    m << QStringLiteral("Archivos") << uint(0) << QStringLiteral("borealis-archivos") << titulo << texto << QStringList()
      << pistas << int(-1);
    QDBusConnection::sessionBus().asyncCall(m);
}
