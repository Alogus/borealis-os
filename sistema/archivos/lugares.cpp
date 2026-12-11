// Borealis OS · Archivos · el panel izquierdo (ver lugares.h)
#include "lugares.h"

#include <KConfig>
#include <KConfigGroup>

#include <QDir>
#include <QProcess>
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

// Nombres de los programas que están corriendo (para saber si la app de una nube está abierta)
QStringList Lugares::procesos()
{
    QStringList l;
    QDir proc(QStringLiteral("/proc"));
    for (const QString &d : proc.entryList(QDir::Dirs | QDir::NoDotAndDotDot)) {
        if (!d.front().isDigit())
            continue;
        QFile f(QStringLiteral("/proc/") + d + QStringLiteral("/comm"));
        if (f.open(QIODevice::ReadOnly))
            l << QString::fromUtf8(f.readAll()).trimmed();
    }
    return l;
}

void Lugares::ocultarNube(const QString &ruta)
{
    KConfig c(QStringLiteral("borealis-archivosrc"));
    QStringList o = c.group(QStringLiteral("Nube")).readEntry(QStringLiteral("ocultas"), QStringList());
    if (!o.contains(ruta))
        o << ruta;
    c.group(QStringLiteral("Nube")).writeEntry(QStringLiteral("ocultas"), o);
    c.sync();
    leerDiscos();
}

void Lugares::mostrarNube(const QString &ruta)
{
    KConfig c(QStringLiteral("borealis-archivosrc"));
    QStringList o = c.group(QStringLiteral("Nube")).readEntry(QStringLiteral("ocultas"), QStringList());
    o.removeAll(ruta);
    c.group(QStringLiteral("Nube")).writeEntry(QStringLiteral("ocultas"), o);
    c.sync();
    leerDiscos();
}

void Lugares::abrirNube(const QString &programa)
{
    if (programa.isEmpty())
        return;
    if (programa.contains(QLatin1Char('.')))        // Flatpak (com.dropbox.Client…)
        QProcess::startDetached(QStringLiteral("flatpak"), { QStringLiteral("run"), programa });
    else
        QProcess::startDetached(programa, {});
    QTimer::singleShot(4000, this, &Lugares::leerDiscos);
}

void Lugares::leerDiscos()
{
    const QVariantList ocultasAntes = m_nubesOcultas;
    m_nubesOcultas.clear();
    QVariantList discos;
    QHash<QString, QPair<QString, QString>> extraibles;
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
        // ¿Protegida contra escritura (el interruptor de la memoria)? El núcleo lo marca en el dispositivo.
        // Si es de solo lectura sin estar protegida, es porque tiene errores (avisos y permisos § 3).
        {
            QFile ro(QStringLiteral("/sys/class/block/") + QFileInfo(QString::fromUtf8(v.device())).fileName() + QStringLiteral("/ro"));
            u.insert(QStringLiteral("protegida"), ro.open(QIODevice::ReadOnly) && ro.readAll().trimmed() == "1");
        }
        u.insert(QStringLiteral("libre"), double(v.bytesAvailable()));
        u.insert(QStringLiteral("total"), double(v.bytesTotal()));
        discos.append(u);
        extraibles.insert(r, { QString::fromUtf8(v.device()), u.value(QStringLiteral("nombre")).toString() });
    }
    // Nube (ficha § 7; entrega 3 § 5): Borealis no se conecta solo; si la app oficial del servicio creó su
    // carpeta, aparece aquí como "Carpeta de nube". Si la carpeta es un disco aparte (pCloud y MEGA se
    // montan), se lee su espacio; si no, no se inventa ninguna cifra.
    struct Nube { const char *carpeta; const char *servicio; const char *icono; QStringList procesos; QStringList abrir; };
    static const QList<Nube> nubes = {
        { "Dropbox", "Dropbox", "dropbox", { QStringLiteral("dropbox") }, { QStringLiteral("dropbox"), QStringLiteral("com.dropbox.Client") } },
        { "Nextcloud", "Nextcloud", "Nextcloud", { QStringLiteral("nextcloud") },
          { QStringLiteral("nextcloud"), QStringLiteral("com.nextcloud.desktopclient.nextcloud") } },
        { "pCloudDrive", "pCloud", "pcloud", { QStringLiteral("pcloud") }, { QStringLiteral("pcloud") } },
        { "MEGA", "MEGA", "mega", { QStringLiteral("megasync"), QStringLiteral("MEGAsync") }, { QStringLiteral("megasync"), QStringLiteral("nz.mega.MEGAsync") } },
        { "MEGAsync", "MEGA", "mega", { QStringLiteral("megasync"), QStringLiteral("MEGAsync") }, { QStringLiteral("megasync"), QStringLiteral("nz.mega.MEGAsync") } },
        { "Google Drive", "Google Drive", "google-drive", { QStringLiteral("insync"), QStringLiteral("rclone") }, { QStringLiteral("insync") } },
        { "GoogleDrive", "Google Drive", "google-drive", { QStringLiteral("insync"), QStringLiteral("rclone") }, { QStringLiteral("insync") } },
        { "Insync", "Google Drive", "google-drive", { QStringLiteral("insync") }, { QStringLiteral("insync") } },
    };
    const QStringList vivos = procesos();
    const QStringList ocultas = KConfig(QStringLiteral("borealis-archivosrc")).group(QStringLiteral("Nube"))
                                    .readEntry(QStringLiteral("ocultas"), QStringList());
    QStringList vistas;
    for (const Nube &n : nubes) {
        const QString r = casa() + QLatin1Char('/') + QString::fromUtf8(n.carpeta);
        const QString servicio = QString::fromUtf8(n.servicio);
        if (!QFileInfo(r).isDir() || vistas.contains(servicio))
            continue;
        vistas << servicio;
        const bool oculta = ocultas.contains(r);
        if (oculta) {
            m_nubesOcultas << QVariantMap{ { QStringLiteral("nombre"), servicio }, { QStringLiteral("ruta"), r } };
            continue;
        }
        QVariantMap c = lugar(servicio, r, QStringLiteral("folder-cloud"));
        c.insert(QStringLiteral("nube"), true);
        c.insert(QStringLiteral("servicio"), servicio);
        c.insert(QStringLiteral("iconoApp"), QString::fromUtf8(n.icono));
        // ¿Está abierta la app del servicio? (si no, sus archivos no se sincronizan)
        bool abierta = false;
        for (const QString &p : n.procesos)
            if (vivos.contains(p, Qt::CaseInsensitive))
                abierta = true;
        c.insert(QStringLiteral("abierta"), abierta);
        // ¿Con qué se abre? (programa o Flatpak instalado); vacío si la app no está
        QString abrir;
        for (const QString &a : n.abrir) {
            if (!QStandardPaths::findExecutable(a).isEmpty() || QFileInfo::exists(QStringLiteral("/var/lib/flatpak/app/") + a)
                || QFileInfo::exists(casa() + QStringLiteral("/.local/share/flatpak/app/") + a)) {
                abrir = a;
                break;
            }
        }
        c.insert(QStringLiteral("abrirCon"), abrir);
        // Cuota: solo si la carpeta es un disco aparte (montada)
        const QStorageInfo v(r);
        if (v.isValid() && v.isReady() && v.rootPath() == r && v.bytesTotal() > 0) {
            c.insert(QStringLiteral("libre"), double(v.bytesAvailable()));
            c.insert(QStringLiteral("total"), double(v.bytesTotal()));
        }
        discos.append(c);
    }
    // ¿Algún disco se fue? Si su dispositivo ya no existe, se sacó sin expulsar (al expulsar, primero se
    // desmonta y el dispositivo sigue ahí un momento)
    for (auto it = m_extraibles.cbegin(); it != m_extraibles.cend(); ++it) {
        if (extraibles.contains(it.key()))
            continue;
        const QString disp = it.value().first;
        bool sigue = disp.startsWith(QLatin1String("/dev/")) && QFileInfo::exists(disp);
        // Los discos de prueba (loop) dejan el dispositivo: se mira si aún tiene algo detrás
        const QString nombreDisp = QFileInfo(disp).fileName();
        if (sigue && nombreDisp.startsWith(QLatin1String("loop"))) {
            QString base = nombreDisp;
            const int p = base.indexOf(QLatin1Char('p'), 4);
            if (p > 0)
                base.truncate(p);
            sigue = QFileInfo::exists(QStringLiteral("/sys/class/block/") + base + QStringLiteral("/loop/backing_file"));
        }
        if (!sigue && disp.startsWith(QLatin1String("/dev/")))
            Q_EMIT retirado(it.value().second);
    }
    m_extraibles = extraibles;
    if (m_nubesOcultas != ocultasAntes)
        Q_EMIT nubesOcultasChanged();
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
