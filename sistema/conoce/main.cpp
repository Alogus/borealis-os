/*
 * Borealis OS · Conoce Borealis (ficha os-bienvenida v3, parte 2). Arranque de la app.
 * Una app propia, con ventana, para personalizar y conocer Borealis a su ritmo: Tu fondo, Tu color,
 * Tu Barra, Tu escritorio, el recorrido, Tu privacidad y Apoya. La interfaz vive en
 * /usr/share/borealis/conoce/main.qml (y reutiliza piezas de la Bienvenida).
 * - Una sola Conoce Borealis a la vez: si ya está abierta, se va al frente.
 * - El avance se guarda en ~/.config/borealis/conoce.json:
 *   { "hechos": "fondo,color,…", "ultimo": "<paso>", "recordatorios": n, "no_recordar": bool, "terminado": bool,
 *     "recordado": "<día del último recordatorio>", "despedida": bool }
 * - El aro de avance de la Barra lee "conoceHechos" de ~/.config/borealis-aura.conf (-1: sin aro).
 * Uso: borealis-conoce               abre en el último paso visto
 *      borealis-conoce --desde-cero  desde el primer paso, con los checks borrados (Repetir la bienvenida);
 *                                    se vuelve a fijar en la Barra
 *      borealis-conoce --primera     al terminar la Bienvenida: se fija en la Barra y se abre a los 2,6 s
 *      borealis-conoce --recordar    al iniciar sesión (sin ventana): si no terminó, una vez al día y
 *                                    máximo 3 días, Aura avisa "Te faltan <n> pasos…" con "Seguir" y
 *                                    "No recordar más"
 */
#include "pildora_qml.h"
#include "prueba.h"
#include "ventana_qml.h"

#include <KConfig>
#include <KConfigGroup>
#include <KWindowEffects>

#include <QDBusConnection>
#include <QDBusArgument>
#include <QDBusReply>
#include <QDate>
#include <QDBusMessage>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocalServer>
#include <QLocalSocket>
#include <QProcess>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QSaveFile>
#include <QSettings>
#include <QStandardPaths>
#include <QTimer>
#include <QUrl>
#include <QWindow>

#include <pwd.h>
#include <unistd.h>

// ── El avance (~/.config/borealis/conoce.json) ──
static QString archivoEstado()
{
    return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/borealis/conoce.json");
}
static QVariantMap leerEstado()
{
    QFile f(archivoEstado());
    if (!f.open(QIODevice::ReadOnly))
        return {};
    return QJsonDocument::fromJson(f.readAll()).object().toVariantMap();
}
// Se guarda al instante y entero (si se corta a mitad, queda el anterior). Solo cambia las claves que
// llegan: lo demás (p. ej. lo que anotó el recordatorio) se queda.
static bool escribirEstado(const QVariantMap &cambios)
{
    QVariantMap e = leerEstado();
    for (auto it = cambios.constBegin(); it != cambios.constEnd(); ++it)
        e.insert(it.key(), it.value());
    QDir().mkpath(QFileInfo(archivoEstado()).path());
    QSaveFile f(archivoEstado());
    if (!f.open(QIODevice::WriteOnly))
        return false;
    f.write(QJsonDocument(QJsonObject::fromVariantMap(e)).toJson());
    return f.commit();
}
// Cuántos de los 10 pasos están hechos ("fondo,color,…"; o lista, si lo guardó otra versión)
static int contarHechos(const QVariantMap &e)
{
    static const QStringList pasos = {QStringLiteral("fondo"), QStringLiteral("color"), QStringLiteral("barra"),
        QStringLiteral("escritorio"), QStringLiteral("c1"), QStringLiteral("c2"), QStringLiteral("c3"),
        QStringLiteral("c4"), QStringLiteral("privacidad"), QStringLiteral("apoya")};
    const QVariant h = e.value(QStringLiteral("hechos"));
    const QStringList lista = h.typeId() == QMetaType::QString ? h.toString().split(QLatin1Char(','), Qt::SkipEmptyParts)
                                                               : h.toStringList();
    int n = 0;
    for (const QString &p : pasos)
        n += lista.contains(p) ? 1 : 0;
    return n;
}
// El aro de avance de la Barra: cuántos pasos lleva (-1: sin aro)
static void publicarAvance(int n)
{
    QSettings s(QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/borealis-aura.conf"),
                QSettings::IniFormat);
    s.setValue(QStringLiteral("Aura/conoceHechos"), n);
    s.sync();
}
// Fijar o quitar Conoce Borealis de la Barra (la Barra atiende el pedido)
static void pedirBarra(const QString &que)
{
    QProcess::startDetached(QStringLiteral("borealis-barra"),
                            {QStringLiteral("pedir"), que, QStringLiteral("applications:org.borealis.conoce.desktop")});
}
// Un aviso en Aura con el icono de la app. Devuelve su número (para escuchar sus botones).
static uint avisarAura(const QString &texto, const QStringList &acciones = {})
{
    QDBusMessage m = QDBusMessage::createMethodCall(QStringLiteral("org.freedesktop.Notifications"),
                                                    QStringLiteral("/org/freedesktop/Notifications"),
                                                    QStringLiteral("org.freedesktop.Notifications"), QStringLiteral("Notify"));
    QVariantMap pistas;
    pistas.insert(QStringLiteral("desktop-entry"), QStringLiteral("org.borealis.conoce"));
    m << QStringLiteral("Conoce Borealis") << 0u << QStringLiteral("borealis-conoce") << texto << QString()
      << acciones << pistas << -1;
    const QDBusReply<uint> r = QDBusConnection::sessionBus().call(m, QDBus::Block, 3000);
    return r.isValid() ? r.value() : 0;
}

// Recordatorio (borealis-conoce --recordar): espera los botones del aviso y se cierra
class Recordatorio : public QObject
{
    Q_OBJECT
public:
    uint numero = 0;
public Q_SLOTS:
    void accion(uint id, const QString &clave)
    {
        if (id != numero)
            return;
        if (clave == QLatin1String("no"))
            escribirEstado({{QStringLiteral("no_recordar"), true}});
        else
            QProcess::startDetached(QStringLiteral("borealis-conoce"), {});
        QCoreApplication::quit();
    }
    void cerrado(uint id, uint)
    {
        if (id == numero)
            QCoreApplication::quit();
    }
};

static int recordar(QGuiApplication &app)
{
    const QVariantMap e = leerEstado();
    const QString hoy = QDate::currentDate().toString(Qt::ISODate);
    // Sin avance guardado (nunca la abrió), terminada, "No recordar más", ya 3 días o ya hoy: nada
    if (e.isEmpty() || e.value(QStringLiteral("terminado")).toBool() || e.value(QStringLiteral("no_recordar")).toBool()
        || e.value(QStringLiteral("recordatorios")).toInt() >= 3 || e.value(QStringLiteral("recordado")).toString() == hoy)
        return 0;
    const int faltan = 10 - contarHechos(e);
    if (faltan <= 0)
        return 0;
    Recordatorio r;
    // Después del saludo de Aura (que sale a los 3,5 s del inicio de sesión)
    QTimer::singleShot(12000, &r, [&r, e, hoy, faltan] {
        r.numero = avisarAura(QStringLiteral("Te faltan ") + QString::number(faltan)
                                  + (faltan == 1 ? QStringLiteral(" paso para conocer Borealis") : QStringLiteral(" pasos para conocer Borealis")),
                              {QStringLiteral("default"), QStringLiteral("Seguir"), QStringLiteral("seguir"), QStringLiteral("Seguir"),
                               QStringLiteral("no"), QStringLiteral("No recordar más")});
        escribirEstado({{QStringLiteral("recordatorios"), e.value(QStringLiteral("recordatorios")).toInt() + 1},
                        {QStringLiteral("recordado"), hoy}});
        if (r.numero == 0)
            QCoreApplication::quit();
    });
    QDBusConnection bus = QDBusConnection::sessionBus();
    const QString servicio = QStringLiteral("org.freedesktop.Notifications");
    const QString ruta = QStringLiteral("/org/freedesktop/Notifications");
    bus.connect(servicio, ruta, servicio, QStringLiteral("ActionInvoked"), &r, SLOT(accion(uint, QString)));
    bus.connect(servicio, ruta, servicio, QStringLiteral("NotificationClosed"), &r, SLOT(cerrado(uint, uint)));
    // Si nadie contesta, se va solo a las 8 horas
    QTimer::singleShot(8 * 3600 * 1000, &app, &QCoreApplication::quit);
    return app.exec();
}

class Sistema : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString nombre READ nombre CONSTANT)
    Q_PROPERTY(bool desdeCero READ desdeCero CONSTANT)
    // Solo para revisar en GitHub (BOREALIS_CAPTURAS=<carpeta>): una foto de cada paso y se cierra, sin
    // cambiar nada del sistema
    Q_PROPERTY(QString capturas READ capturas CONSTANT)
    // ¿KWin puede desenfocar detrás de la ventana? (igual que Ajustes) Sin desenfoque, el fondo va más opaco
    Q_PROPERTY(bool hayDesenfoque READ hayDesenfoque NOTIFY hayDesenfoqueChanged)
public:
    explicit Sistema(bool desdeCero, QObject *padre = nullptr)
        : QObject(padre)
        , m_desdeCero(desdeCero)
        , m_desenfoque(KWindowEffects::isEffectAvailable(KWindowEffects::BlurBehind))
    {
        preguntarDesenfoque();
        QTimer::singleShot(2000, this, &Sistema::preguntarDesenfoque);
    }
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

    // El primer nombre que la persona puso (para "Todo listo, <nombre>")
    QString nombre() const
    {
        const passwd *pw = getpwuid(getuid());
        if (!pw)
            return QString();
        QString completo = pw->pw_gecos ? QString::fromLocal8Bit(pw->pw_gecos).section(QLatin1Char(','), 0, 0).trimmed() : QString();
        if (completo.isEmpty())
            completo = QString::fromLocal8Bit(pw->pw_name);
        return completo.section(QLatin1Char(' '), 0, 0);
    }
    bool desdeCero() const { return m_desdeCero; }
    QString capturas() const { return qEnvironmentVariable("BOREALIS_CAPTURAS"); }
    bool hayDesenfoque() const { return m_desenfoque; }

    // ── El avance (~/.config/borealis/conoce.json) ──
    Q_INVOKABLE QVariantMap estado() const { return leerEstado(); }
    Q_INVOKABLE bool guardarEstado(const QVariantMap &e) const
    {
        if (!capturas().isEmpty())
            return true;
        return escribirEstado(e);
    }
    // El aro de la Barra (-1: sin aro), fijar o quitar de la Barra y avisos de Aura. Nunca en las fotos.
    Q_INVOKABLE void avance(int n) const
    {
        if (capturas().isEmpty())
            publicarAvance(n);
    }
    Q_INVOKABLE void barra(const QString &que) const
    {
        if (capturas().isEmpty() && (que == QLatin1String("fijar") || que == QLatin1String("quitar")))
            pedirBarra(que);
    }
    Q_INVOKABLE void avisar(const QString &texto) const
    {
        if (capturas().isEmpty())
            avisarAura(texto);
    }

    // ── Ajustes en archivos de configuración (borealisrc…) ──
    Q_INVOKABLE QString leer(const QString &archivo, const QString &grupo, const QString &clave, const QString &porDefecto = QString()) const
    {
        KConfig c(archivo);
        return c.group(grupo).readEntry(clave, porDefecto);
    }

    // Los iconos del escritorio (Este PC y Mi carpeta) que la persona tiene encendidos ahora
    Q_INVOKABLE QVariantMap escritorio() const
    {
        bool estePC = false, miCarpeta = false;
        KConfig c(QStringLiteral("plasma-org.kde.plasma.desktop-appletsrc"));
        const KConfigGroup contenedores = c.group(QStringLiteral("Containments"));
        for (const QString &id : contenedores.groupList()) {
            const KConfigGroup applets = contenedores.group(id).group(QStringLiteral("Applets"));
            for (const QString &a : applets.groupList()) {
                const KConfigGroup g = applets.group(a);
                if (g.readEntry("plugin") != QLatin1String("org.borealis.escritorio"))
                    continue;
                const KConfigGroup general = g.group(QStringLiteral("Configuration")).group(QStringLiteral("General"));
                estePC = estePC || general.readEntry("estePC", false);
                miCarpeta = miCarpeta || general.readEntry("miCarpeta", false);
            }
        }
        return {{QStringLiteral("estePC"), estePC}, {QStringLiteral("miCarpeta"), miCarpeta}};
    }

    // Correr un programa sin esperar (borealis-fondo, borealis-barra, borealis-escritorio)
    Q_INVOKABLE void ejecutar(const QString &programa, const QStringList &argumentos) const
    {
        if (!capturas().isEmpty())
            return;
        QProcess::startDetached(programa, argumentos);
    }

    // La miniatura de un paquete de fondos (/usr/share/wallpapers/<carpeta>)
    Q_INVOKABLE QString miniatura(const QString &carpeta) const
    {
        const QString r = QStringLiteral("/usr/share/wallpapers/") + carpeta + QStringLiteral("/contents/screenshot.png");
        return QFileInfo::exists(r) ? QUrl::fromLocalFile(r).toString() : QString();
    }

    Q_INVOKABLE void abrirEnlace(const QString &enlace) const
    {
        QDesktopServices::openUrl(QUrl(enlace));
    }

    void pedir() { Q_EMIT pedido(); }

Q_SIGNALS:
    void hayDesenfoqueChanged();
    void pedido();

private:
    bool m_desdeCero = false;
    bool m_desenfoque = false;
};

static void ponerCristal(QQmlApplicationEngine &motor, Sistema &sistema);

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("borealis-conoce"));
    app.setApplicationDisplayName(QStringLiteral("Conoce Borealis"));
    app.setDesktopFileName(QStringLiteral("org.borealis.conoce"));

    // Recordatorio al iniciar sesión: sin ventana
    if (app.arguments().contains(QStringLiteral("--recordar")))
        return recordar(app);

    const bool desdeCero = app.arguments().contains(QStringLiteral("--desde-cero"));
    const bool primera = app.arguments().contains(QStringLiteral("--primera"));
    // Una sola Conoce Borealis: si ya está abierta, se va al frente
    const QString nombreServidor = QStringLiteral("borealis-conoce-") + QString::number(getuid())
        + (Borealis::carpetaPrueba(QStringLiteral("conoce")).isEmpty() ? QString() : QStringLiteral("-prueba"));
    {
        QLocalSocket otra;
        otra.connectToServer(nombreServidor);
        if (otra.waitForConnected(300)) {
            otra.write("-");
            otra.waitForBytesWritten(300);
            return 0;
        }
    }
    QLocalServer::removeServer(nombreServidor);
    QLocalServer servidor;
    servidor.listen(nombreServidor);

    Sistema sistema(desdeCero);
    QObject::connect(&servidor, &QLocalServer::newConnection, &sistema, [&servidor, &sistema] {
        QLocalSocket *s = servidor.nextPendingConnection();
        QObject::connect(s, &QLocalSocket::readyRead, &sistema, [s, &sistema] {
            s->readAll();
            sistema.pedir();
            s->deleteLater();
        });
    });

    // La primera vez (al terminar la Bienvenida) y al repetirla: fijada en la Barra con su aro en 0.
    // La primera vez, el recordatorio empieza mañana.
    if (primera || desdeCero) {
        pedirBarra(QStringLiteral("fijar"));
        publicarAvance(0);
    }
    if (primera)
        escribirEstado({{QStringLiteral("recordado"), QDate::currentDate().toString(Qt::ISODate)}});

    QQmlApplicationEngine motor;
    qmlRegisterType<Borealis::PildoraQml>("Borealis.Comun", 1, 0, "Pildora");
    Borealis::VentanaSistema ventanaSistema;
    motor.rootContext()->setContextProperty(QStringLiteral("ventanaSistema"), &ventanaSistema);
    motor.rootContext()->setContextProperty(QStringLiteral("sistema"), &sistema);
    const QUrl interfaz = QUrl::fromLocalFile(Borealis::carpetaInterfaz(QStringLiteral("conoce")) + QStringLiteral("/conoce/main.qml"));
    // La primera vez se abre sola a los ~2,6 s de llegar al escritorio (después del saludo de Aura)
    if (primera) {
        QTimer::singleShot(2600, &motor, [&motor, &sistema, interfaz] {
            motor.load(interfaz);
            if (motor.rootObjects().isEmpty())
                QCoreApplication::exit(1);
            else
                ponerCristal(motor, sistema);
        });
        return app.exec();
    }
    motor.load(interfaz);
    if (motor.rootObjects().isEmpty())
        return 1;
    ponerCristal(motor, sistema);
    return app.exec();
}

// El mismo cristal de la Bienvenida: desenfoque detrás (lo hace KWin), pedido varias veces como en Ajustes
static void ponerCristal(QQmlApplicationEngine &motor, Sistema &sistema)
{

    if (auto *ventana = qobject_cast<QWindow *>(motor.rootObjects().constFirst())) {
        const auto desenfocar = [ventana] {
            KWindowEffects::enableBlurBehind(ventana, true);
        };
        const auto pedirVarias = [desenfocar] {
            QTimer::singleShot(0, desenfocar);
            QTimer::singleShot(400, desenfocar);
            QTimer::singleShot(1500, desenfocar);
        };
        QObject::connect(ventana, &QWindow::visibleChanged, ventana, [pedirVarias](bool visible) {
            if (visible)
                pedirVarias();
        });
        QObject::connect(ventana, &QWindow::activeChanged, ventana, [ventana, desenfocar] {
            if (ventana->isActive())
                desenfocar();
        });
        QObject::connect(&sistema, &Sistema::hayDesenfoqueChanged, ventana, desenfocar);
        pedirVarias();
    }
}

#include "main.moc"
