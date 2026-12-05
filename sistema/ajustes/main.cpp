/*
 * Borealis OS · Ajustes (ficha os-ajustes v2). Arranque de la app.
 * - Una sola Ajustes a la vez: si ya está abierta, se le pasa el panel pedido y se va al frente.
 * - "sistema" para el QML: correr programas, leer su salida sin trabar la pantalla, leer y escribir
 *   ajustes (archivos de configuración de Plasma y de Borealis), tu nombre y tu avatar.
 * La interfaz vive en /usr/share/borealis/ajustes/main.qml.
 * Ajustes v2.1 es una ventana de Borealis con su propia cabecera (el marco no le pone barra de título).
 * Uso: borealis-ajustes [panel]   (conexiones, pantalla-y-sonido, …)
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
#include <QDir>
#include <QFile>
#include <QGuiApplication>
#include <QLocalServer>
#include <QLocalSocket>
#include <QProcess>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QStandardPaths>
#include <QTimer>
#include <QUrl>
#include <QWindow>

#include <pwd.h>
#include <unistd.h>

class Sistema : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString usuario READ usuario CONSTANT)
    Q_PROPERTY(QString nombre READ nombre CONSTANT)
    Q_PROPERTY(QString avatar READ avatar CONSTANT)
    Q_PROPERTY(QString casa READ casa CONSTANT)
    Q_PROPERTY(QString panelInicial READ panelInicial CONSTANT)
    // ¿KWin puede desenfocar detrás de la ventana? Sin desenfoque, el fondo va al 100 % (nada se ve detrás)
    // Se pregunta igual que el marco (a KWin: ¿está cargado el desenfoque?), para que la barra de título
    // y el fondo nunca queden distintos; y se vuelve a preguntar un momento después por si llegó mal
    Q_PROPERTY(bool hayDesenfoque READ hayDesenfoque NOTIFY hayDesenfoqueChanged)

public:
    explicit Sistema(const QString &panel, QObject *padre = nullptr)
        : QObject(padre)
        , m_panel(panel)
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
            if (r.isError())
                return;
            if (r.value() != m_desenfoque) {
                m_desenfoque = r.value();
                Q_EMIT hayDesenfoqueChanged();
            }
        });
    }

    QString usuario() const
    {
        const passwd *pw = getpwuid(getuid());
        return pw ? QString::fromLocal8Bit(pw->pw_name) : QString();
    }
    // El nombre que la persona puso (o el de usuario si no hay)
    QString nombre() const
    {
        const passwd *pw = getpwuid(getuid());
        if (pw && pw->pw_gecos) {
            const QString g = QString::fromLocal8Bit(pw->pw_gecos).section(QLatin1Char(','), 0, 0).trimmed();
            if (!g.isEmpty())
                return g;
        }
        return usuario();
    }
    QString avatar() const
    {
        const QStringList candidatos = {QStringLiteral("/var/lib/AccountsService/icons/") + usuario(),
                                        casa() + QStringLiteral("/.face.icon"),
                                        casa() + QStringLiteral("/.face")};
        for (const QString &c : candidatos) {
            if (QFile::exists(c))
                return QUrl::fromLocalFile(c).toString();
        }
        return QString();
    }
    QString casa() const
    {
        return QDir::homePath();
    }
    QString panelInicial() const
    {
        return m_panel;
    }
    bool hayDesenfoque() const
    {
        return m_desenfoque;
    }

    // Correr un programa sin esperar
    Q_INVOKABLE void ejecutar(const QString &programa, const QStringList &argumentos)
    {
        QProcess::startDetached(programa, argumentos);
    }
    // Correr un programa y devolver lo que escribe (por la señal "respuesta", sin trabar la pantalla)
    Q_INVOKABLE void preguntar(const QString &id, const QString &programa, const QStringList &argumentos)
    {
        auto *p = new QProcess(this);
        connect(p, &QProcess::finished, this, [this, p, id] {
            Q_EMIT respuesta(id, QString::fromUtf8(p->readAllStandardOutput()));
            p->deleteLater();
        });
        connect(p, &QProcess::errorOccurred, this, [this, p, id](QProcess::ProcessError) {
            Q_EMIT respuesta(id, QString());
            p->deleteLater();
        });
        p->start(programa, argumentos);
    }
    // Ajustes en archivos de configuración (kwinrc, borealis-ventanasrc, …)
    Q_INVOKABLE QString leer(const QString &archivo, const QString &grupo, const QString &clave, const QString &porDefecto = QString()) const
    {
        KConfig c(archivo);
        return c.group(grupo).readEntry(clave, porDefecto);
    }
    Q_INVOKABLE void escribir(const QString &archivo, const QString &grupo, const QString &clave, const QString &valor)
    {
        KConfig c(archivo);
        c.group(grupo).writeEntry(clave, valor);
        c.sync();
    }

    void pedir(const QString &panel)
    {
        Q_EMIT pedido(panel);
    }

Q_SIGNALS:
    void respuesta(const QString &id, const QString &texto);
    void pedido(const QString &panel);
    void hayDesenfoqueChanged();

private:
    QString m_panel;
    bool m_desenfoque = false;
};

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("borealis-ajustes"));
    app.setApplicationDisplayName(QStringLiteral("Ajustes"));
    app.setDesktopFileName(QStringLiteral("org.borealis.ajustes"));

    const QStringList args = app.arguments();
    const QString panel = args.size() > 1 ? args.at(1) : QString();

    // Una sola Ajustes: si ya está abierta, se le pasa el panel y esta se va
    // (en modo prueba es otra: se abre al lado de la normal para comparar)
    const QString nombreServidor = QStringLiteral("borealis-ajustes-") + QString::number(getuid())
        + (Borealis::carpetaPrueba(QStringLiteral("ajustes")).isEmpty() ? QString() : QStringLiteral("-prueba"));
    {
        QLocalSocket otra;
        otra.connectToServer(nombreServidor);
        if (otra.waitForConnected(300)) {
            otra.write((panel.isEmpty() ? QStringLiteral("-") : panel).toUtf8());
            otra.waitForBytesWritten(300);
            return 0;
        }
    }
    QLocalServer::removeServer(nombreServidor);
    QLocalServer servidor;
    servidor.listen(nombreServidor);

    Sistema sistema(panel);
    QObject::connect(&servidor, &QLocalServer::newConnection, &sistema, [&servidor, &sistema] {
        QLocalSocket *s = servidor.nextPendingConnection();
        QObject::connect(s, &QLocalSocket::readyRead, &sistema, [s, &sistema] {
            const QString p = QString::fromUtf8(s->readAll()).trimmed();
            sistema.pedir(p == QStringLiteral("-") ? QString() : p);
            s->deleteLater();
        });
    });

    QQmlApplicationEngine motor;
    qmlRegisterType<Borealis::PildoraQml>("Borealis.Comun", 1, 0, "Pildora");
    Borealis::VentanaSistema ventanaSistema;
    motor.rootContext()->setContextProperty(QStringLiteral("ventanaSistema"), &ventanaSistema);
    motor.rootContext()->setContextProperty(QStringLiteral("sistema"), &sistema);
    motor.load(QUrl::fromLocalFile(Borealis::carpetaInterfaz(QStringLiteral("ajustes")) + QStringLiteral("/ajustes/main.qml")));
    if (motor.rootObjects().isEmpty())
        return 1;
    // Ajustes v2.1 es una ventana: fondo al 92 % con desenfoque detrás (lo hace KWin)
    if (auto *ventana = qobject_cast<QWindow *>(motor.rootObjects().constFirst())) {
        const auto desenfocar = [ventana] {
            KWindowEffects::enableBlurBehind(ventana, true);
        };
        // En el ROG el desenfoque no llegaba: al abrir, el sistema todavía no había anunciado que lo
        // ofrece y el pedido se perdía. Se pide de nuevo al mostrarse, un momento después, al
        // activarse y cuando KWin confirma que el desenfoque está cargado.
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
