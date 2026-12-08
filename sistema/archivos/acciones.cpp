// Borealis OS · Archivos · lo que se hace con los archivos (ver acciones.h)
#include "acciones.h"

#include <KIO/CopyJob>
#include <KIO/DeleteJob>
#include <KIO/EmptyTrashJob>

#include <KUiServerV2JobTracker>

#include <QClipboard>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QMimeData>
#include <QProcess>
#include <QStorageInfo>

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

} // namespace

Acciones::Acciones(const QString &papelera, QObject *padre)
    : QObject(padre)
    , m_papelera(papelera)
    , m_rastreador(new KUiServerV2JobTracker(this))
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
    const QUrl a = QUrl::fromLocalFile(destino);
    if (cortado) {
        // Pegar lo cortado en su misma carpeta no hace nada
        QList<QUrl> mover;
        for (const QUrl &u : urls) {
            if (!(u.isLocalFile() && padreDe(u.toLocalFile()) == destino))
                mover.append(u);
        }
        if (mover.isEmpty())
            return;
        auto *t = KIO::move(mover, a, KIO::HideProgressInfo);
        t->setAutoRename(true);
        seguir(t, QStringLiteral("Moviendo ") + cuantos(int(mover.size())));
        QGuiApplication::clipboard()->clear();      // lo cortado se pega una sola vez
    } else {
        auto *t = KIO::copy(urls, a, KIO::HideProgressInfo);
        t->setAutoRename(true);                   // "Foto (1).jpg" en vez de preguntar
        seguir(t, QStringLiteral("Copiando ") + cuantos(int(urls.size())));
    }
}

// --- Papelera ---------------------------------------------------------------------------------------

void Acciones::moverAPapelera(const QStringList &rutas)
{
    if (rutas.isEmpty())
        return;
    seguir(KIO::trash(aUrls(rutas), KIO::HideProgressInfo), QStringLiteral("Moviendo a la Papelera"),
           rutas.size() == 1 ? QStringLiteral("«%1» fue a la Papelera").arg(QFileInfo(rutas.first()).fileName())
                             : QStringLiteral("%1 fueron a la Papelera").arg(cuantos(int(rutas.size()))));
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
    seguir(t, QStringLiteral("Eliminando ") + cuantos(int(rutas.size())));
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
        seguir(t, QStringLiteral("Restaurando"),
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
    const QUrl a = QUrl::fromLocalFile(destino);
    const bool copia = copiar || !mismoDisco(rutas.first(), destino);
    if (copia) {
        auto *t = KIO::copy(aUrls(rutas), a, KIO::HideProgressInfo);
        t->setAutoRename(true);
        seguir(t, QStringLiteral("Copiando ") + cuantos(int(rutas.size())));
        return;
    }
    QStringList mover;
    for (const QString &r : rutas) {
        if (padreDe(r) != destino)       // soltar en su misma carpeta no hace nada
            mover.append(r);
    }
    if (mover.isEmpty())
        return;
    auto *t = KIO::move(aUrls(mover), a, KIO::HideProgressInfo);
    t->setAutoRename(true);
    seguir(t, QStringLiteral("Moviendo ") + cuantos(int(mover.size())));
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

void Acciones::seguir(KJob *trabajo, const QString &texto, const QString &listo)
{
    ++m_trabajos;
    // Copias largas: el avance va en Aura con su aro (ficha § 3), nunca una ventana aparte
    m_rastreador->registerJob(trabajo);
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

void Acciones::avisarEnAura(const QString &titulo, const QString &texto)
{
    QDBusMessage m = QDBusMessage::createMethodCall(QStringLiteral("org.freedesktop.Notifications"),
                                                    QStringLiteral("/org/freedesktop/Notifications"),
                                                    QStringLiteral("org.freedesktop.Notifications"), QStringLiteral("Notify"));
    QVariantMap pistas;
    pistas.insert(QStringLiteral("desktop-entry"), QStringLiteral("org.borealis.archivos"));
    m << QStringLiteral("Archivos") << uint(0) << QStringLiteral("borealis-archivos") << titulo << texto << QStringList()
      << pistas << int(-1);
    QDBusConnection::sessionBus().asyncCall(m);
}
