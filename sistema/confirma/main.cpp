/*
 * Borealis OS · "Confirma que eres tú" (os-avisos-y-permisos § 5).
 * Agente de polkit propio: cuando una app necesita la contraseña (Archivos con admin:/, Ajustes al crear
 * cuentas o cambiar la hora, la Tienda, las actualizaciones…), polkit nos lo pide y mostramos la ventana.
 * La contraseña va directo a polkit (no se guarda ni se escribe en ningún lado).
 *
 * Quién lo pide y qué: polkit solo dice la acción técnica. Nuestras apps dejan antes un "pedido" en
 * ~/.cache/borealis-confirma.json ({app, icono, accion, nombre, lugar}); si es reciente y coincide,
 * se usa para decirlo en palabras. Si no, se traduce la acción conocida o se usa el texto de polkit.
 */
#include <PolkitQt1/Agent/Listener>
#include <PolkitQt1/Agent/Session>
#include <PolkitQt1/Details>
#include <PolkitQt1/Identity>
#include <PolkitQt1/Subject>

#include <QDBusConnection>
#include <QDBusMessage>
#include <QDateTime>
#include <QIcon>
#include <QSettings>
#include <QFile>
#include <QGuiApplication>
#include <QJsonDocument>
#include <QJsonObject>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QStandardPaths>
#include <QTimer>
#include <QUrl>
#include <QVariantMap>
#include <QVariantList>

#include <pwd.h>
#include <unistd.h>

class Confirma : public PolkitQt1::Agent::Listener
{
    Q_OBJECT
    Q_PROPERTY(bool abierta READ abierta NOTIFY cambio)
    Q_PROPERTY(QString app READ app NOTIFY cambio)
    Q_PROPERTY(QString icono READ icono NOTIFY cambio)
    Q_PROPERTY(QString frase READ frase NOTIFY cambio)          // "Archivos quiere abrir «x», que es del sistema."
    Q_PROPERTY(QString nombre READ nombre NOTIFY cambio)        // lo que va en negrita
    Q_PROPERTY(QVariantList personas READ personas NOTIFY cambio)
    Q_PROPERTY(int persona READ persona WRITE ponerPersona NOTIFY cambio)
    Q_PROPERTY(QString detalles READ detalles NOTIFY cambio)
    Q_PROPERTY(QString error READ error NOTIFY cambio)
    Q_PROPERTY(int espera READ espera NOTIFY cambio)            // segundos que faltan para volver a intentar
    Q_PROPERTY(bool trabajando READ trabajando NOTIFY cambio)
    Q_PROPERTY(int fallo READ fallo NOTIFY fallado)

public:
    explicit Confirma(QObject *padre = nullptr)
        : PolkitQt1::Agent::Listener(padre)
    {
        m_reloj.setInterval(1000);
        connect(&m_reloj, &QTimer::timeout, this, [this] {
            if (m_espera > 0 && --m_espera == 0) {
                m_error.clear();
                m_reloj.stop();
            }
            Q_EMIT cambio();
        });
    }

    bool abierta() const { return m_resultado != nullptr; }
    QString app() const { return m_app; }
    QString icono() const { return m_icono; }
    QString frase() const { return m_frase; }
    QString nombre() const { return m_nombre; }
    QVariantList personas() const { return m_personas; }
    int persona() const { return m_persona; }
    void ponerPersona(int i)
    {
        if (i >= 0 && i < m_identidades.size() && i != m_persona) {
            m_persona = i;
            Q_EMIT cambio();
        }
    }
    QString detalles() const { return m_detalles; }
    QString error() const { return m_error; }
    int espera() const { return m_espera; }
    bool trabajando() const { return m_sesion != nullptr; }
    int fallo() const { return m_fallos; }

    Q_INVOKABLE void confirmar(const QString &clave)
    {
        if (!m_resultado || m_sesion || m_espera > 0 || clave.isEmpty())
            return;
        m_clave = clave;
        m_error.clear();
        m_sesion = new PolkitQt1::Agent::Session(m_identidades.at(m_persona), m_cookie, nullptr, this);
        connect(m_sesion, &PolkitQt1::Agent::Session::request, this, [this](const QString &, bool) {
            if (m_sesion)
                m_sesion->setResponse(m_clave);
            m_clave.fill(QLatin1Char(' '));
            m_clave.clear();
        });
        connect(m_sesion, &PolkitQt1::Agent::Session::completed, this, &Confirma::terminoSesion);
        m_sesion->initiate();
        Q_EMIT cambio();
    }

    Q_INVOKABLE void cancelar()
    {
        if (!m_resultado)
            return;
        if (m_sesion) {
            m_sesion->cancel();
            m_sesion->deleteLater();
            m_sesion = nullptr;
        }
        terminar();
    }

public Q_SLOTS:
    void initiateAuthentication(const QString &actionId, const QString &message, const QString &iconName,
                                const PolkitQt1::Details &details, const QString &cookie,
                                const PolkitQt1::Identity::List &identities, PolkitQt1::Agent::AsyncResult *result) override
    {
        Q_UNUSED(iconName)
        Q_UNUSED(details)
        if (m_resultado) {                  // ya hay una abierta: polkit no pide dos a la vez, por si acaso
            result->setError(QStringLiteral("Ya hay una confirmación abierta"));
            result->setCompleted();
            return;
        }
        m_resultado = result;
        m_cookie = cookie;
        m_identidades = identities;
        // Tras un fallo, polkit termina el pedido y la app pide otra vez al instante: el error se mantiene
        if (QDateTime::currentMSecsSinceEpoch() - m_ultimoFallo > 5000)
            m_error.clear();
        leerPersonas();
        describir(actionId, message);
        Q_EMIT cambio();
    }

    bool initiateAuthenticationFinish() override { return true; }

    void cancelAuthentication() override
    {
        cancelar();
    }

Q_SIGNALS:
    void cambio();
    void fallado();

private:
    void terminoSesion(bool ok)
    {
        m_sesion->deleteLater();
        m_sesion = nullptr;
        if (ok) {
            m_fallos = 0;
            terminar();
            // Aviso a nuestras apps: Archivos vuelve a intentar lo que pidió (si la espera de la
            // contraseña fue larga, su pedido pudo vencer mientras tanto)
            QDBusConnection::sessionBus().send(QDBusMessage::createSignal(QStringLiteral("/org/borealis/Confirma"),
                                                                         QStringLiteral("org.borealis.Confirma"),
                                                                         QStringLiteral("Confirmado")));
            return;
        }
        // "Esa no es. Inténtalo otra vez." y la misma espera creciente que el inicio de sesión
        ++m_fallos;
        m_ultimoFallo = QDateTime::currentMSecsSinceEpoch();
        m_espera = m_fallos >= 5 ? 300 : m_fallos >= 3 ? 30 : 0;
        m_error = m_espera > 0 ? QStringLiteral("Esa no es. Espera un momento antes de intentarlo de nuevo.")
                               : QStringLiteral("Esa no es. Inténtalo otra vez.");
        if (m_espera > 0)
            m_reloj.start();
        Q_EMIT fallado();
        Q_EMIT cambio();
    }

    void terminar()
    {
        if (m_resultado) {
            m_resultado->setCompleted();
            m_resultado = nullptr;
        }
        Q_EMIT cambio();
    }

    void leerPersonas()
    {
        m_personas.clear();
        m_persona = 0;
        const uid_t yo = getuid();
        for (int i = 0; i < m_identidades.size(); ++i) {
            const PolkitQt1::Identity &id = m_identidades.at(i);
            QString nombre = id.toString(), usuario;
            if (id.toString().startsWith(QLatin1String("unix-user:"))) {
                // "unix-user:alogus" o "unix-user:1000"
                const QString quien = id.toString().section(QLatin1Char(':'), 1);
                bool numero = false;
                const uint n = quien.toUInt(&numero);
                const passwd *p = numero ? getpwuid(n) : getpwnam(quien.toLocal8Bit().constData());
                const uid_t uid = p ? p->pw_uid : uid_t(-1);
                if (p) {
                    usuario = QString::fromUtf8(p->pw_name);
                    const QString real = QString::fromUtf8(p->pw_gecos).section(QLatin1Char(','), 0, 0).trimmed();
                    nombre = real.isEmpty() ? usuario : real;
                }
                if (uid == yo)
                    m_persona = i;          // tú primero, si administras
            }
            // La foto: la de AccountsService (la que se elige en Ajustes), si hay
            const QString foto = QStringLiteral("/var/lib/AccountsService/icons/") + usuario;
            m_personas.append(QVariantMap{{QStringLiteral("nombre"), nombre}, {QStringLiteral("usuario"), usuario},
                                          {QStringLiteral("foto"), !usuario.isEmpty() && QFile::exists(foto) ? QUrl::fromLocalFile(foto).toString() : QString()}});
        }
    }

    void describir(const QString &accion, const QString &mensaje)
    {
        m_app.clear();
        m_icono.clear();
        m_nombre.clear();
        QString queHace, deQuien = QStringLiteral("que es del sistema"), lugar;
        // El pedido que dejó una app nuestra (reciente: menos de 20 s)
        QFile f(QStandardPaths::writableLocation(QStandardPaths::GenericCacheLocation) + QStringLiteral("/borealis-confirma.json"));
        if (f.open(QIODevice::ReadOnly)) {
            const QJsonObject o = QJsonDocument::fromJson(f.readAll()).object();
            if (QDateTime::currentSecsSinceEpoch() - o.value(QStringLiteral("cuando")).toInteger() < 20) {
                m_app = o.value(QStringLiteral("app")).toString();
                m_icono = o.value(QStringLiteral("icono")).toString();
                queHace = o.value(QStringLiteral("accion")).toString();
                m_nombre = o.value(QStringLiteral("nombre")).toString();
                lugar = o.value(QStringLiteral("lugar")).toString();
                if (o.contains(QStringLiteral("deQuien")))
                    deQuien = o.value(QStringLiteral("deQuien")).toString();
            }
            f.close();
            f.remove();                     // se usa una sola vez
        }
        if (m_app.isEmpty()) {
            // Acciones conocidas, en palabras
            struct Conocida { const char *prefijo; const char *app; const char *icono; const char *que; };
            static const Conocida conocidas[] = {
                { "org.kde.kio.admin", "Archivos", "borealis-archivos", "abrir algo" },
                { "org.freedesktop.udisks2", "Archivos", "borealis-archivos", "cambiar un disco" },
                { "org.freedesktop.accounts", "Ajustes", "borealis-ajustes", "cambiar las cuentas de este PC" },
                { "org.freedesktop.timedate1", "Ajustes", "borealis-ajustes", "cambiar la hora del sistema" },
                { "org.freedesktop.hostname1", "Ajustes", "borealis-ajustes", "cambiar el nombre de este PC" },
                { "org.freedesktop.locale1", "Ajustes", "borealis-ajustes", "cambiar el idioma del sistema" },
                { "org.freedesktop.NetworkManager", "Ajustes", "borealis-ajustes", "cambiar la red de todo el equipo" },
                { "org.freedesktop.packagekit", "Tienda", "borealis-tienda", "instalar o quitar apps" },
                { "org.projectatomic.rpmostree1", "Actualizaciones", "borealis-ajustes", "actualizar Borealis" },
                { "org.freedesktop.Flatpak", "Tienda", "borealis-tienda", "instalar o quitar apps" },
            };
            for (const Conocida &c : conocidas) {
                if (accion.startsWith(QLatin1String(c.prefijo))) {
                    m_app = QString::fromUtf8(c.app);
                    m_icono = QString::fromUtf8(c.icono);
                    queHace = QString::fromUtf8(c.que);
                    break;
                }
            }
        }
        if (m_app.isEmpty()) {
            m_app = QStringLiteral("El sistema");
            m_icono = QStringLiteral("borealis-ajustes");
            m_frase = mensaje;              // lo que dice polkit, tal cual
        } else if (!m_nombre.isEmpty()) {
            m_frase = m_app + QStringLiteral(" quiere ") + queHace + QStringLiteral(" «%1», ") + deQuien + QStringLiteral(".");
        } else {
            m_frase = m_app + QStringLiteral(" quiere ") + queHace + QStringLiteral(".");
        }
        m_detalles = QStringLiteral("Acción: %1").arg(accion);
        if (!lugar.isEmpty())
            m_detalles += QStringLiteral("\nLugar: %1").arg(lugar);
        m_detalles += QStringLiteral("\nLa pide: %1").arg(m_app);
        m_detalles += QStringLiteral("\nDurante 5 minutos no te la volverá a pedir.");
    }

    PolkitQt1::Agent::AsyncResult *m_resultado = nullptr;
    PolkitQt1::Agent::Session *m_sesion = nullptr;
    PolkitQt1::Identity::List m_identidades;
    QString m_cookie, m_clave, m_app, m_icono, m_frase, m_nombre, m_detalles, m_error;
    QVariantList m_personas;
    int m_persona = 0;
    int m_fallos = 0;
    int m_espera = 0;
    qint64 m_ultimoFallo = 0;
    QTimer m_reloj;
};

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("borealis-confirma"));
    app.setDesktopFileName(QStringLiteral("org.borealis.confirma"));
    app.setQuitOnLastWindowClosed(false);
    // El tema de iconos de la persona (como servicio puede arrancar sin el de Plasma): Orbit si no hay otro
    {
        const QSettings kde(QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/kdeglobals"),
                            QSettings::IniFormat);
        QIcon::setThemeName(kde.value(QStringLiteral("Icons/Theme"), QStringLiteral("Orbit")).toString());
        QIcon::setFallbackThemeName(QStringLiteral("breeze-dark"));
    }

    Confirma confirma;
    PolkitQt1::UnixSessionSubject sesion(getpid());
    if (!confirma.registerListener(sesion, QStringLiteral("/org/borealis/ConfirmaQueEresTu"))) {
        qWarning("borealis-confirma: no se pudo registrar el agente (¿hay otro agente de polkit?)");
        return 1;
    }

    QQmlApplicationEngine motor;
    motor.rootContext()->setContextProperty(QStringLiteral("confirma"), &confirma);
    motor.load(QUrl::fromLocalFile(QStringLiteral("/usr/share/borealis/confirma/main.qml")));
    if (motor.rootObjects().isEmpty())
        return 1;
    return app.exec();
}

#include "main.moc"
