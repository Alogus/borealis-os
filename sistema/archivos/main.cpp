/*
 * Borealis OS · Archivos (fichas os-archivos v1 y os-archivos-velocidad). Arranque de la app.
 * La interfaz vive en /usr/share/borealis/archivos/main.qml; aquí está lo que QML no puede hacer
 * rápido: leer carpetas (modelo.cpp + lector.cpp), los discos (lugares.cpp) y las miniaturas.
 * Uso: borealis-archivos [carpeta | archivo | file:///… | trash:/ | equipo] [--medir]
 *      borealis-archivos --servicio   (gestor de archivos predeterminado; ver servicio.h)
 * Si se pide un archivo, se abre su carpeta con ese archivo elegido.
 * --medir: abre la carpeta, escribe cuánto tardó en pintarse completa y se cierra
 *          (lo usa herramientas/medir-archivos.sh).
 */
#include "acciones.h"
#include "lugares.h"
#include "miniaturas.h"
#include "modelo.h"
#include "pildora_qml.h"
#include "prueba.h"
#include "servicio.h"
#include "ventana_qml.h"

#include <KConfig>
#include <KConfigGroup>
#include <KApplicationTrader>
#include <KIO/ApplicationLauncherJob>
#include <KIO/OpenUrlJob>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <KService>
#include <KWindowEffects>

#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QDateTime>
#include <QDir>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QMimeDatabase>
#include <QProcess>
#include <QSet>
#include <QSettings>
#include <QStandardPaths>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QThread>
#include <QThreadPool>
#include <QTimer>
#include <QUrl>

#include <algorithm>
#include <grp.h>
#include <unistd.h>
#include <cstdio>
#include <time.h>

namespace {
qint64 ahoraNs()
{
    timespec t;
    clock_gettime(CLOCK_REALTIME, &t);
    return qint64(t.tv_sec) * 1000000000 + t.tv_nsec;
}
} // namespace

class Sistema : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString rutaInicial READ rutaInicial CONSTANT)
    // El archivo que se pidió abrir (se abre su carpeta con él elegido)
    Q_PROPERTY(QString elegirInicial READ elegirInicial CONSTANT)
    // Color de énfasis de Ajustes › Apariencia (ficha § 4): lily, peach, melon, neptune o aurora
    Q_PROPERTY(QString enfasis READ enfasis NOTIFY enfasisChanged)
    Q_PROPERTY(bool medir READ medir CONSTANT)
    // ¿La cuenta administra este PC (grupo wheel)? Decide "Pide tu contraseña" o "Sin acceso"
    Q_PROPERTY(bool administradora READ administradora CONSTANT)
    Q_PROPERTY(bool hayDesenfoque READ hayDesenfoque NOTIFY hayDesenfoqueChanged)
    // Cambió el tema de iconos (la mezcla del color de énfasis): los iconos se vuelven a pedir. Sin esto,
    // las carpetas cambiaban recién cuando algo obligaba a redibujar (pasar el ratón por encima)
    Q_PROPERTY(bool recargandoIconos READ recargandoIconos NOTIFY recargandoIconosChanged)
    // Mientras cambian: los iconos se desvanecen, se cambian y vuelven (sin el parpadeo de golpe)
    Q_PROPERTY(bool iconosOcultos READ iconosOcultos NOTIFY iconosOcultosChanged)

public:
    Sistema(const QString &ruta, bool medir, QObject *padre = nullptr)
        : QObject(padre)
        , m_ruta(ruta)
        , m_medir(medir)
        , m_desenfoque(KWindowEffects::isEffectAvailable(KWindowEffects::BlurBehind))
    {
        preguntarDesenfoque();
        QTimer::singleShot(2000, this, &Sistema::preguntarDesenfoque);
        // El énfasis: se mira el archivo (y su carpeta, porque al guardarlo se reemplaza)
        const QString config = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
        m_archivoEnfasis = config + QStringLiteral("/borealis-aparienciarc");
        m_vigia.addPath(config);
        if (QFileInfo::exists(m_archivoEnfasis))
            m_vigia.addPath(m_archivoEnfasis);
        const auto mirar = [this] {
            if (QFileInfo::exists(m_archivoEnfasis) && !m_vigia.files().contains(m_archivoEnfasis))
                m_vigia.addPath(m_archivoEnfasis);
            leerEnfasis();
        };
        connect(&m_vigia, &QFileSystemWatcher::fileChanged, this, mirar);
        connect(&m_vigia, &QFileSystemWatcher::directoryChanged, this, mirar);
        leerEnfasis();
        // "Confirma que eres tú" avisa cuando la contraseña fue correcta (avisos y permisos § 5)
        QDBusConnection::sessionBus().connect(QString(), QStringLiteral("/org/borealis/Confirma"),
                                              QStringLiteral("org.borealis.Confirma"), QStringLiteral("Confirmado"),
                                              this, SIGNAL(confirmado()));
        QDBusConnection::sessionBus().connect(QString(), QStringLiteral("/KIconLoader"), QStringLiteral("org.kde.KIconLoader"),
                                              QStringLiteral("iconChanged"), this, SLOT(temaDeIconosCambio()));
    }
    bool recargandoIconos() const { return m_recargandoIconos; }
    bool iconosOcultos() const { return m_iconosOcultos; }

    QString elegirInicial() const { return m_elegir; }
    void ponerElegir(const QString &nombre) { m_elegir = nombre; }
    QString enfasis() const { return m_enfasis; }
    void leerEnfasis()
    {
        QSettings c(m_archivoEnfasis, QSettings::IniFormat);
        const QString e = c.value(QStringLiteral("Apariencia/enfasis"), QStringLiteral("lily")).toString();
        if (e != m_enfasis) {
            m_enfasis = e;
            Q_EMIT enfasisChanged();
        }
    }

    QString rutaInicial() const { return m_ruta; }
    static bool administradora()
    {
        static const bool es = [] {
            const struct group *g = getgrnam("wheel");
            if (!g)
                return false;
            gid_t grupos[512];
            const int n = getgroups(512, grupos);
            for (int i = 0; i < n; ++i)
                if (grupos[i] == g->gr_gid)
                    return true;
            return getegid() == g->gr_gid;
        }();
        return es;
    }
    bool medir() const { return m_medir; }
    bool hayDesenfoque() const { return m_desenfoque; }

    // Igual que Ajustes: se le pregunta a KWin si el desenfoque está cargado
    void preguntarDesenfoque()
    {
        QDBusMessage m = QDBusMessage::createMethodCall(QStringLiteral("org.kde.KWin"), QStringLiteral("/Effects"),
                                                        QStringLiteral("org.kde.kwin.Effects"), QStringLiteral("isEffectLoaded"));
        m << QStringLiteral("blur");
        auto *mirar = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(m), this);
        connect(mirar, &QDBusPendingCallWatcher::finished, this, [this](QDBusPendingCallWatcher *c) {
            QDBusPendingReply<bool> r = *c;
            c->deleteLater();
            if (!r.isError() && r.value() != m_desenfoque) {
                m_desenfoque = r.value();
                Q_EMIT hayDesenfoqueChanged();
            }
        });
    }

    Q_INVOKABLE QString leer(const QString &grupo, const QString &clave, const QString &porDefecto = QString()) const
    {
        KConfig c(QStringLiteral("borealis-archivosrc"));
        return c.group(grupo).readEntry(clave, porDefecto);
    }
    Q_INVOKABLE void escribir(const QString &grupo, const QString &clave, const QString &valor)
    {
        KConfig c(QStringLiteral("borealis-archivosrc"));
        c.group(grupo).writeEntry(clave, valor);
        c.sync();
    }

    // Abrir un archivo con su app predeterminada (ficha § 3)
    Q_INVOKABLE void abrir(const QString &ruta)
    {
        auto *trabajo = new KIO::OpenUrlJob(ruta.startsWith(QLatin1String("admin:")) ? QUrl(ruta) : QUrl::fromLocalFile(ruta));
        trabajo->setRunExecutables(false);     // un programa no se corre con doble clic
        trabajo->start();
    }

    // "Confirma que eres tú" (avisos y permisos § 5): lo que va a pedir la contraseña, en palabras.
    // La ventana lo lee (si tiene menos de 20 s) y lo borra.
    Q_INVOKABLE void pedirConfirmacion(const QString &accion, const QString &nombre, const QString &lugar, bool otraPersona)
    {
        QJsonObject o;
        o.insert(QStringLiteral("cuando"), QDateTime::currentSecsSinceEpoch());
        o.insert(QStringLiteral("app"), QStringLiteral("Archivos"));
        o.insert(QStringLiteral("icono"), QStringLiteral("borealis-archivos"));
        o.insert(QStringLiteral("accion"), accion);
        o.insert(QStringLiteral("nombre"), nombre);
        o.insert(QStringLiteral("lugar"), lugar);
        o.insert(QStringLiteral("deQuien"), otraPersona ? QStringLiteral("que es de otra persona") : QStringLiteral("que es del sistema"));
        QFile f(QStandardPaths::writableLocation(QStandardPaths::GenericCacheLocation) + QStringLiteral("/borealis-confirma.json"));
        if (f.open(QIODevice::WriteOnly | QIODevice::Truncate))
            f.write(QJsonDocument(o).toJson(QJsonDocument::Compact));
    }

    // --- Abrir con (entrega 3 § 2) ----------------------------------------------------------
    // Una sola fuente con Ajustes › Apps predeterminadas: mimeapps.list (KApplicationTrader).
    // El tipo común de los archivos elegidos: { mime, ext, nombre } (vacío si son de tipos distintos)
    Q_INVOKABLE QVariantMap tipoDe(const QStringList &rutas) const
    {
        QMimeDatabase db;
        QMimeType tipo;
        for (const QString &r : rutas) {
            const QMimeType t = db.mimeTypeForFile(r);
            if (!tipo.isValid())
                tipo = t;
            else if (t != tipo)
                return {};
        }
        if (!tipo.isValid() || rutas.isEmpty())
            return {};
        QString ext = tipo.preferredSuffix();
        if (ext.isEmpty())
            ext = QFileInfo(rutas.first()).suffix().toLower();
        return { { QStringLiteral("mime"), tipo.name() }, { QStringLiteral("ext"), ext },
                 { QStringLiteral("nombre"), QFileInfo(rutas.first()).fileName() } };
    }
    static QVariantMap datosDe(const KService::Ptr &s, bool predeterminada)
    {
        return { { QStringLiteral("id"), s->storageId() }, { QStringLiteral("nombre"), s->name() },
                 { QStringLiteral("icono"), s->icon() }, { QStringLiteral("predeterminada"), predeterminada } };
    }
    static bool esNuestra(const KService::Ptr &s)
    {
        return s->storageId() == QLatin1String("org.borealis.archivos.desktop");
    }
    // Las apps que abren ese tipo; la predeterminada primero
    Q_INVOKABLE QVariantList appsPara(const QString &mime) const
    {
        QVariantList l;
        const KService::List apps = KApplicationTrader::queryByMimeType(mime);
        for (const KService::Ptr &s : apps)
            if (!s->noDisplay() && !esNuestra(s))
                l << datosDe(s, l.isEmpty());
        return l;
    }
    // "Otras apps" de la ventanita: todas las demás, por nombre
    Q_INVOKABLE QVariantList otrasApps(const QString &mime) const
    {
        QSet<QString> ya;
        for (const KService::Ptr &s : KApplicationTrader::queryByMimeType(mime))
            ya.insert(s->storageId());
        KService::List todas = KApplicationTrader::query([&](const KService::Ptr &s) {
            return !s->noDisplay() && !ya.contains(s->storageId()) && !esNuestra(s) && !s->exec().isEmpty();
        });
        std::sort(todas.begin(), todas.end(), [](const KService::Ptr &a, const KService::Ptr &b) {
            return a->name().localeAwareCompare(b->name()) < 0;
        });
        QVariantList l;
        for (const KService::Ptr &s : todas)
            l << datosDe(s, false);
        return l;
    }
    // La predeterminada (para "Se abre con" en Detalles); vacío si no hay
    Q_INVOKABLE QVariantMap predeterminadaPara(const QString &mime) const
    {
        const KService::Ptr s = KApplicationTrader::preferredService(mime);
        return s && !esNuestra(s) ? datosDe(s, true) : QVariantMap();
    }
    Q_INVOKABLE void abrirCon(const QStringList &rutas, const QString &id)
    {
        const KService::Ptr s = KService::serviceByStorageId(id);
        if (!s)
            return;
        QList<QUrl> urls;
        for (const QString &r : rutas)
            urls << QUrl::fromLocalFile(r);
        auto *trabajo = new KIO::ApplicationLauncherJob(s);
        trabajo->setUrls(urls);
        trabajo->start();
    }
    // "Usar siempre": queda en ~/.config/mimeapps.list (lo mismo que Ajustes › Apps predeterminadas)
    Q_INVOKABLE void usarSiempre(const QString &mime, const QString &id)
    {
        const KService::Ptr s = KService::serviceByStorageId(id);
        if (s)
            KApplicationTrader::setPreferredService(mime, s);
    }
    // Mientras no exista la Tienda de Borealis, se busca en Discover por tipo de archivo
    Q_INVOKABLE void buscarEnTienda(const QString &mime)
    {
        QProcess::startDetached(QStringLiteral("plasma-discover"), { QStringLiteral("--mime"), mime });
    }

    Q_INVOKABLE bool esCarpeta(const QString &ruta) const
    {
        return QFileInfo(ruta).isDir();
    }

    // Teclas que se mantienen ahora (Ctrl, Shift…): para "Copiar"/"Mover" mientras se arrastra
    Q_INVOKABLE int teclas() const
    {
        return int(QGuiApplication::queryKeyboardModifiers());
    }

    // ¿Existe? ¿Se puede abrir? ¿De quién es? (mensajes de error, entrega 3 § 8)
    Q_INVOKABLE QVariantMap acceso(const QString &ruta) const
    {
        const QFileInfo f(ruta);
        const bool existe = f.exists();
        const bool legible = existe && f.isReadable() && (!f.isDir() || f.isExecutable());
        // De otra persona: su dueño es una cuenta de persona (uid 1000 o más) que no es la tuya
        const bool otraPersona = existe && f.ownerId() >= 1000 && f.ownerId() != uint(getuid()) && f.ownerId() < 60000;
        return { { QStringLiteral("existe"), existe }, { QStringLiteral("legible"), legible },
                 { QStringLiteral("dueno"), f.owner() }, { QStringLiteral("otraPersona"), otraPersona } };
    }

    // --- Medición (herramientas/medir-archivos.sh) ---------------------------------------------
    Q_INVOKABLE void primerCuadro()
    {
        if (!m_medir || m_primerCuadro)
            return;
        m_primerCuadro = true;
        std::printf("{\"primer_cuadro_ns\": %lld}\n", static_cast<long long>(ahoraNs()));
        std::fflush(stdout);
    }
    Q_INVOKABLE void empiezaCarpeta()
    {
        m_reloj = ahoraNs();
    }
    Q_INVOKABLE void carpetaPintada(int elementos)
    {
        if (!m_medir)
            return;
        const double ms = double(ahoraNs() - m_reloj) / 1e6;
        std::printf("{\"carpeta_pintada_ms\": %.1f, \"elementos\": %d}\n", ms, elementos);
        std::fflush(stdout);
        QTimer::singleShot(200, qApp, &QCoreApplication::quit);
    }

public Q_SLOTS:
    // Cambió la mezcla: el tema de carpetas llega un momento después (lo aplica Ajustes tras el color).
    // Los iconos se desvanecen ya, para que el cambio pase con ellos atenuados y no de golpe.
    // Si el tema nuevo no llega en 5 s, vuelven igual.
    Q_INVOKABLE void prepararCambioDeIconos()
    {
        if (!m_iconosOcultos) {
            m_iconosOcultos = true;
            Q_EMIT iconosOcultosChanged();
        }
        QTimer::singleShot(5000, this, [this] {
            if (m_iconosOcultos && !m_recargandoIconos) {
                m_iconosOcultos = false;
                Q_EMIT iconosOcultosChanged();
            }
        });
    }
    void temaDeIconosCambio()
    {
        // Los iconos se desvanecen (si no lo estaban ya; 160 ms, también da tiempo a que Qt tome el tema
        // nuevo); ocultos se vacían un instante y se vuelven a pedir; luego aparecen con el tema nuevo
        m_iconosOcultos = true;
        Q_EMIT iconosOcultosChanged();
        QTimer::singleShot(170, this, [this] {
            m_recargandoIconos = true;
            Q_EMIT recargandoIconosChanged();
            QTimer::singleShot(0, this, [this] {
                m_recargandoIconos = false;
                Q_EMIT recargandoIconosChanged();
                m_iconosOcultos = false;
                Q_EMIT iconosOcultosChanged();
            });
        });
    }

Q_SIGNALS:
    void confirmado();
    void recargandoIconosChanged();
    void iconosOcultosChanged();
    void hayDesenfoqueChanged();
    void enfasisChanged();

private:
    bool m_recargandoIconos = false;
    bool m_iconosOcultos = false;
    QString m_ruta;
    QString m_elegir;
    QString m_enfasis;
    QString m_archivoEnfasis;
    QFileSystemWatcher m_vigia;
    bool m_medir = false;
    bool m_desenfoque = false;
    bool m_primerCuadro = false;
    qint64 m_reloj = 0;
};

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("borealis-archivos"));
    app.setApplicationDisplayName(QStringLiteral("Archivos"));
    app.setDesktopFileName(QStringLiteral("org.borealis.archivos"));

    // Gestor de archivos predeterminado: solo atiende pedidos, sin ventana
    if (app.arguments().contains(QLatin1String("--servicio"))) {
        app.setQuitOnLastWindowClosed(false);
        ServicioArchivos servicio;
        if (!servicio.registrar())
            return 0;                 // ya hay uno atendiendo
        return app.exec();
    }
    // Lecturas lentas (una USB que no contesta) no deben dejar sin hilos a las demás
    QThreadPool::globalInstance()->setMaxThreadCount(std::max(8, QThread::idealThreadCount()));

    Lugares lugares;
    bool medir = false;
    QString ruta;
    const QStringList args = app.arguments().mid(1);
    for (const QString &a : args) {
        if (a == QLatin1String("--medir")) {
            medir = true;
            continue;
        }
        if (a.startsWith(QLatin1String("trash:")))
            ruta = lugares.papelera();
        else if (a == QLatin1String("equipo"))
            ruta = a;
        else if (a.contains(QLatin1String("://")))
            ruta = QUrl(a).toLocalFile();
        else
            ruta = QFileInfo(a).absoluteFilePath();
    }
    // Si piden un archivo, se abre su carpeta con ese archivo elegido
    QString elegir;
    if (!ruta.isEmpty() && ruta != QLatin1String("equipo") && !QFileInfo(ruta).isDir()) {
        elegir = QFileInfo(ruta).fileName();
        ruta = QFileInfo(ruta).absolutePath();
    }
    if (ruta.isEmpty())
        ruta = QDir::homePath();

    Sistema sistema(ruta, medir);
    sistema.ponerElegir(elegir);
    Acciones acciones(lugares.papelera());      // antes del motor: QML la usa hasta el final
    qmlRegisterType<ModeloCarpeta>("Borealis.Archivos", 1, 0, "ModeloCarpeta");
    qmlRegisterType<Borealis::PildoraQml>("Borealis.Comun", 1, 0, "Pildora");
    Borealis::VentanaSistema ventanaSistema;     // antes del motor: QML la usa hasta el final

    QQmlApplicationEngine motor;
    motor.rootContext()->setContextProperty(QStringLiteral("ventanaSistema"), &ventanaSistema);
    motor.addImageProvider(QStringLiteral("miniatura"), new ProveedorMiniaturas);
    motor.rootContext()->setContextProperty(QStringLiteral("sistema"), &sistema);
    motor.rootContext()->setContextProperty(QStringLiteral("lugares"), &lugares);
    motor.rootContext()->setContextProperty(QStringLiteral("acciones"), &acciones);
    QObject::connect(&lugares, &Lugares::retirado, &acciones, &Acciones::avisarRetirado);
    motor.load(QUrl::fromLocalFile(Borealis::carpetaInterfaz(QStringLiteral("archivos")) + QStringLiteral("/archivos/main.qml")));
    if (motor.rootObjects().isEmpty())
        return 1;
    if (auto *ventana = qobject_cast<QQuickWindow *>(motor.rootObjects().constFirst())) {
        // Fondo al 92 % con desenfoque detrás (igual que Ajustes: se pide varias veces)
        const auto desenfocar = [ventana] { KWindowEffects::enableBlurBehind(ventana, true); };
        const auto pedirVarias = [desenfocar] {
            QTimer::singleShot(0, desenfocar);
            QTimer::singleShot(400, desenfocar);
            QTimer::singleShot(1500, desenfocar);
        };
        QObject::connect(ventana, &QWindow::visibleChanged, ventana, [pedirVarias](bool v) {
            if (v)
                pedirVarias();
        });
        QObject::connect(ventana, &QWindow::activeChanged, ventana, [ventana, desenfocar] {
            if (ventana->isActive())
                desenfocar();
        });
        QObject::connect(&sistema, &Sistema::hayDesenfoqueChanged, ventana, desenfocar);
        QObject::connect(ventana, &QQuickWindow::frameSwapped, &sistema, &Sistema::primerCuadro);
        pedirVarias();
    }
    return app.exec();
}

#include "main.moc"
