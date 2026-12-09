// Borealis OS · Archivos · el panel izquierdo (ver lugares.h)
#include "lugares.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QStandardPaths>
#include <QStorageInfo>
#include <QSocketNotifier>

#include <fcntl.h>
#include <unistd.h>
#include <QVariantMap>

#include <dirent.h>
#include <unistd.h>

namespace {
QVariantMap lugar(const QString &nombre, const QString &ruta, const QString &icono)
{
    return {{QStringLiteral("nombre"), nombre}, {QStringLiteral("ruta"), ruta}, {QStringLiteral("icono"), icono}};
}
} // namespace

Lugares::Lugares(QObject *padre)
    : QObject(padre)
{
    const QString base = qEnvironmentVariable("XDG_DATA_HOME", QDir::homePath() + QStringLiteral("/.local/share"));
    m_papelera = base + QStringLiteral("/Trash/files");
    QDir().mkpath(m_papelera);

    // TUS CARPETAS (ficha § 1)
    m_carpetas.append(lugar(QStringLiteral("Inicio"), casa(), QStringLiteral("user-home")));
    const auto sumar = [this](const char *nombre, QStandardPaths::StandardLocation l, const char *icono) {
        const QString r = QStandardPaths::writableLocation(l);
        if (!r.isEmpty() && r != casa())
            m_carpetas.append(lugar(QString::fromUtf8(nombre), r, QString::fromLatin1(icono)));
    };
    sumar("Documentos", QStandardPaths::DocumentsLocation, "folder-documents");
    sumar("Descargas", QStandardPaths::DownloadLocation, "folder-download");
    sumar("Imágenes", QStandardPaths::PicturesLocation, "folder-pictures");
    sumar("Música", QStandardPaths::MusicLocation, "folder-music");
    sumar("Videos", QStandardPaths::MoviesLocation, "folder-videos");
    sumar("Escritorio", QStandardPaths::DesktopLocation, "folder-desktop");

    // Discos: se vuelven a mirar cuando se conecta o se quita una memoria
    const QString medios = QStringLiteral("/run/media/") + QString::fromLocal8Bit(qgetenv("USER"));
    if (QFileInfo(medios).isDir())
        m_vigia.addPath(medios);
    m_vigia.addPath(m_papelera);
    m_vigia.addPath(casa());          // una app de nube crea su carpeta
    connect(&m_vigia, &QFileSystemWatcher::directoryChanged, this, [this, medios](const QString &r) {
        if (r == m_papelera)
            contarPapelera();
        else if (r == casa())
            QTimer::singleShot(800, this, &Lugares::leerDiscos);
        else
            QTimer::singleShot(800, this, &Lugares::leerDiscos);   // dar tiempo a que termine de montarse
    });
    // Cualquier disco que se monte o se desmonte, al instante: Linux avisa por /proc/self/mounts.
    // (La carpeta /run/media/<persona> no existe hasta la primera memoria de cada arranque, así que
    // vigilarla no alcanzaba: la primera memoria no aparecía hasta abrir Archivos de nuevo.)
    const int montajes = ::open("/proc/self/mounts", O_RDONLY | O_CLOEXEC);
    if (montajes >= 0) {
        auto *aviso = new QSocketNotifier(montajes, QSocketNotifier::Exception, this);
        connect(aviso, &QSocketNotifier::activated, this, [this] {
            QTimer::singleShot(300, this, &Lugares::leerDiscos);
        });
    }
    m_espacio.setInterval(30000);
    connect(&m_espacio, &QTimer::timeout, this, &Lugares::leerDiscos);
    m_espacio.start();
    leerDiscos();
    contarPapelera();
}

QString Lugares::casa() const
{
    return QDir::homePath();
}

void Lugares::leerDiscos()
{
    QVariantList discos;
    const QStorageInfo sistema(casa());
    m_libre = double(sistema.bytesAvailable());
    m_total = double(sistema.bytesTotal());
    QVariantMap pc = lugar(QStringLiteral("Este PC"), QStringLiteral("equipo"), QStringLiteral("computer"));
    pc.insert(QStringLiteral("libre"), m_libre);
    pc.insert(QStringLiteral("total"), m_total);
    discos.append(pc);
    for (const QStorageInfo &v : QStorageInfo::mountedVolumes()) {
        const QString r = v.rootPath();
        if (!v.isValid() || !v.isReady() || !(r.startsWith(QLatin1String("/run/media/")) || r.startsWith(QLatin1String("/media/"))))
            continue;
        // Las carpetas compartidas de la máquina virtual (VirtualBox) no son discos
        if (v.fileSystemType() == "vboxsf")
            continue;
        // Sin etiqueta: "Memoria USB" (el nombre de fábrica; entrega 3 § 4.3)
        QVariantMap u = lugar(v.name().isEmpty() ? QStringLiteral("Memoria USB") : v.name(), r,
                              QStringLiteral("drive-removable-media-usb"));
        u.insert(QStringLiteral("extraible"), true);
        u.insert(QStringLiteral("formato"), QString::fromLatin1(v.fileSystemType()));
        u.insert(QStringLiteral("soloLectura"), v.isReadOnly());
        u.insert(QStringLiteral("libre"), double(v.bytesAvailable()));
        u.insert(QStringLiteral("total"), double(v.bytesTotal()));
        discos.append(u);
    }
    // Nube (ficha § 7): Borealis no se conecta solo; si la app oficial del servicio creó su carpeta,
    // aparece aquí con el icono de nube y el nombre del servicio
    static const QList<QPair<QString, QString>> nubes = {
        {QStringLiteral("Dropbox"), QStringLiteral("Dropbox")},     {QStringLiteral("Nextcloud"), QStringLiteral("Nextcloud")},
        {QStringLiteral("pCloudDrive"), QStringLiteral("pCloud")},  {QStringLiteral("MEGA"), QStringLiteral("MEGA")},
        {QStringLiteral("MEGAsync"), QStringLiteral("MEGA")},
    };
    for (const auto &n : nubes) {
        const QString r = casa() + QLatin1Char('/') + n.first;
        if (!QFileInfo(r).isDir())
            continue;
        QVariantMap c = lugar(n.second, r, QStringLiteral("folder-cloud"));
        c.insert(QStringLiteral("nube"), true);
        c.insert(QStringLiteral("servicio"), n.second);
        discos.append(c);
    }
    if (discos == m_discos)
        return;                       // nada cambió: no rehacer la lista
    m_discos = discos;
    Q_EMIT discosChanged();
}

void Lugares::contarPapelera()
{
    int n = 0;
    if (DIR *d = opendir(QFile::encodeName(m_papelera).constData())) {
        while (dirent *e = readdir(d)) {
            if (!(e->d_name[0] == '.' && (e->d_name[1] == 0 || (e->d_name[1] == '.' && e->d_name[2] == 0))))
                ++n;
        }
        closedir(d);
    }
    if (n != m_enPapelera) {
        m_enPapelera = n;
        Q_EMIT enPapeleraChanged();
    }
}

QString Lugares::nombreDe(const QString &ruta) const
{
    if (ruta == QLatin1String("equipo"))
        return QStringLiteral("Este PC");
    if (ruta == m_papelera)
        return QStringLiteral("Papelera");
    for (const QVariant &c : m_carpetas) {
        const QVariantMap m = c.toMap();
        if (m.value(QStringLiteral("ruta")).toString() == ruta)
            return m.value(QStringLiteral("nombre")).toString();
    }
    for (const QVariant &c : m_discos) {
        const QVariantMap m = c.toMap();
        if (m.value(QStringLiteral("ruta")).toString() == ruta)
            return m.value(QStringLiteral("nombre")).toString();
    }
    if (ruta == QLatin1String("/"))
        return QStringLiteral("Disco del equipo");
    return QFileInfo(ruta).fileName();
}

QVariantList Lugares::migas(const QString &ruta) const
{
    QVariantList r;
    const auto miga = [](const QString &nombre, const QString &ruta) {
        return QVariantMap{{QStringLiteral("nombre"), nombre}, {QStringLiteral("ruta"), ruta}};
    };
    if (ruta == QLatin1String("equipo")) {
        r.append(miga(QStringLiteral("Este PC"), ruta));
        return r;
    }
    if (ruta == m_papelera || ruta.startsWith(m_papelera + QLatin1Char('/'))) {
        r.append(miga(QStringLiteral("Papelera"), m_papelera));
        const QStringList resto = ruta.mid(m_papelera.size()).split(QLatin1Char('/'), Qt::SkipEmptyParts);
        QString acum = m_papelera;
        for (const QString &p : resto) {
            acum += QLatin1Char('/') + p;
            r.append(miga(p, acum));
        }
        return r;
    }
    // Desde la raíz más cercana: una USB, Inicio o Este PC
    QString raiz;
    QString nombreRaiz;
    for (const QVariant &c : m_discos) {
        const QVariantMap m = c.toMap();
        const QString d = m.value(QStringLiteral("ruta")).toString();
        if (m.value(QStringLiteral("extraible")).toBool() && (ruta == d || ruta.startsWith(d + QLatin1Char('/')))) {
            raiz = d;
            nombreRaiz = m.value(QStringLiteral("nombre")).toString();
        }
    }
    if (raiz.isEmpty() && (ruta == casa() || ruta.startsWith(casa() + QLatin1Char('/')))) {
        raiz = casa();
        nombreRaiz = QStringLiteral("Inicio");
    }
    if (raiz.isEmpty()) {
        r.append(miga(QStringLiteral("Este PC"), QStringLiteral("equipo")));
        raiz = QStringLiteral("/");
        nombreRaiz = QStringLiteral("Disco del equipo");
    }
    r.append(miga(nombreRaiz, raiz));
    const QStringList partes = ruta.mid(raiz.size()).split(QLatin1Char('/'), Qt::SkipEmptyParts);
    QString acum = raiz == QLatin1String("/") ? QString() : raiz;
    for (const QString &p : partes) {
        acum += QLatin1Char('/') + p;
        r.append(miga(nombreDe(acum), acum));
    }
    return r;
}

QVariantMap Lugares::espacioDe(const QString &ruta) const
{
    const QStorageInfo v(ruta == QLatin1String("equipo") ? casa() : ruta);
    return {{QStringLiteral("libre"), double(v.bytesAvailable())}, {QStringLiteral("total"), double(v.bytesTotal())}};
}
