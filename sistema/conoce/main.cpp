/*
 * Borealis OS · Conoce Borealis (ficha os-bienvenida v3, parte 2). Arranque de la app.
 * Una app propia, con ventana, para personalizar y conocer Borealis a su ritmo: Tu fondo, Tu color,
 * Tu Barra, Tu escritorio, el recorrido, Tu privacidad y Apoya. La interfaz vive en
 * /usr/share/borealis/conoce/main.qml (y reutiliza piezas de la Bienvenida).
 * - Una sola Conoce Borealis a la vez: si ya está abierta, se va al frente.
 * - El avance se guarda en ~/.config/borealis/conoce.json:
 *   { "hechos": [...], "ultimo": "<paso>", "recordatorios": n, "no_recordar": bool, "terminado": bool }
 * Uso: borealis-conoce               abre en el último paso visto
 *      borealis-conoce --desde-cero  desde el primer paso, con los checks borrados (Repetir la bienvenida)
 */
#include "pildora_qml.h"
#include "prueba.h"
#include "ventana_qml.h"

#include <KConfig>
#include <KConfigGroup>
#include <KWindowEffects>

#include <QDBusConnection>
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
#include <QStandardPaths>
#include <QTimer>
#include <QUrl>
#include <QWindow>

#include <pwd.h>
#include <unistd.h>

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
    static QString archivoEstado()
    {
        return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/borealis/conoce.json");
    }
    Q_INVOKABLE QVariantMap estado() const
    {
        QFile f(archivoEstado());
        if (!f.open(QIODevice::ReadOnly))
            return {};
        return QJsonDocument::fromJson(f.readAll()).object().toVariantMap();
    }
    // Se guarda al instante y entero (si se corta a mitad, queda el anterior)
    Q_INVOKABLE bool guardarEstado(const QVariantMap &e) const
    {
        if (!capturas().isEmpty())
            return true;
        QDir().mkpath(QFileInfo(archivoEstado()).path());
        QSaveFile f(archivoEstado());
        if (!f.open(QIODevice::WriteOnly))
            return false;
        f.write(QJsonDocument(QJsonObject::fromVariantMap(e)).toJson());
        return f.commit();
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

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("borealis-conoce"));
    app.setApplicationDisplayName(QStringLiteral("Conoce Borealis"));
    app.setDesktopFileName(QStringLiteral("org.borealis.conoce"));

    const bool desdeCero = app.arguments().contains(QStringLiteral("--desde-cero"));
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

    QQmlApplicationEngine motor;
    qmlRegisterType<Borealis::PildoraQml>("Borealis.Comun", 1, 0, "Pildora");
    Borealis::VentanaSistema ventanaSistema;
    motor.rootContext()->setContextProperty(QStringLiteral("ventanaSistema"), &ventanaSistema);
    motor.rootContext()->setContextProperty(QStringLiteral("sistema"), &sistema);
    motor.load(QUrl::fromLocalFile(Borealis::carpetaInterfaz(QStringLiteral("conoce")) + QStringLiteral("/conoce/main.qml")));
    if (motor.rootObjects().isEmpty())
        return 1;

    // El mismo cristal de la Bienvenida: desenfoque detrás (lo hace KWin), pedido varias veces como en Ajustes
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
    return app.exec();
}

#include "main.moc"
