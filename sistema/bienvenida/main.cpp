/*
 * Borealis OS · Bienvenida (ficha os-bienvenida v3). Arranque de la app.
 * Modos:
 *   borealis-bienvenida            completa: los 6 pasos, Preparando y Tu PC está listo; lo que se elige se
 *                                  aplica en la sesión (escala, tamaño, negrita, reducir movimiento). La
 *                                  cuenta, el idioma, la hora y la red llegan con el primer arranque.
 *   borealis-bienvenida --repetir  Ajustes › Sistema › Repetir la bienvenida: privacidad, fondo, tamaño,
 *                                  Conoce, Apoya y Todo listo (hasta que exista la app Conoce Borealis)
 *   borealis-bienvenida --ensayo   se recorre entera sin cambiar nada (pastillas para saltar arriba)
 *   borealis-bienvenida --primer-arranque   pasos 1 a 5 en la sesión especial de primer arranque (la del
 *                                  usuario "plasma-setup" de KDE): idioma, teclado, hora, Wi-Fi de verdad y
 *                                  crear la cuenta (con el ayudante de plasma-setup). Al terminar sale de la
 *                                  sesión; lo elegido queda en /var/tmp/borealis-bienvenida-<usuario>.json.
 *   borealis-bienvenida --continuar  al entrar por primera vez a la cuenta nueva: paso 6 (escala),
 *                                  Preparando y Tu PC está listo.
 *                                  Si no hay nada pendiente para esta persona, se cierra sin mostrarse.
 * "sistema" para el QML: los fondos instalados, la hora de una ciudad, si el disco está cifrado, abrir
 * un enlace, correr programas (avisa al terminar) y guardar ajustes.
 * La interfaz vive en /usr/share/borealis/bienvenida/main.qml.
 */
#include "prueba.h"

#include <KAuth/Action>
#include <KAuth/ExecuteJob>
#include <KConfig>
#include <KConfigGroup>

#include <QDBusConnection>
#include <QDBusInterface>
#include <QDBusMetaType>
#include <QDBusObjectPath>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QDBusReply>
#include <QDateTime>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QRegularExpression>
#include <QTimer>
#include <sys/stat.h>

#include <algorithm>
#include <cmath>
#include <functional>
#include <QProcess>
#include <QSettings>
#include <QStandardPaths>
#include <pwd.h>
#include <unistd.h>
#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QImageReader>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QScreen>
#include <QTimeZone>
#include <QUrl>
#include <QVariantMap>

// Los ajustes de una conexión de NetworkManager (a{sa{sv}})
using AjustesRed = QMap<QString, QVariantMap>;
Q_DECLARE_METATYPE(AjustesRed)

static const QString NM = QStringLiteral("org.freedesktop.NetworkManager");

// Parte una línea de "nmcli -t" (los ":" dentro de un campo vienen como "\:")
static QStringList camposNmcli(const QString &linea)
{
    QStringList campos;
    QString actual;
    for (int i = 0; i < linea.size(); ++i) {
        if (linea[i] == QLatin1Char('\\') && i + 1 < linea.size()) {
            actual += linea[++i];
        } else if (linea[i] == QLatin1Char(':')) {
            campos << actual;
            actual.clear();
        } else {
            actual += linea[i];
        }
    }
    campos << actual;
    return campos;
}

class Sistema : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString modo READ modo CONSTANT)          // completa · repetir · ensayo
    Q_PROPERTY(bool ensayo READ ensayo CONSTANT)
    Q_PROPERTY(QString nombreReal READ nombreReal CONSTANT)  // el nombre de la cuenta (para repetir)
    Q_PROPERTY(bool discoCifrado READ discoCifrado CONSTANT)
    // Solo para revisar en GitHub: carpeta donde guardar una foto de cada pantalla (y luego se cierra)
    Q_PROPERTY(QString capturas READ capturas CONSTANT)

public:
    explicit Sistema(const QString &modo, QObject *padre = nullptr)
        : QObject(padre)
        , m_modo(modo)
    {
        // En la sesión especial, lo primero es quitar su entrada automática: así, al salir, aparece el
        // inicio de sesión (si la Bienvenida no termina, plasma-setup la vuelve a poner al arrancar)
        if (m_modo == QLatin1String("primera"))
            accionKde(QStringLiteral("removeautologin"), {}, [](bool, const QVariantMap &) { });
    }

    // ── Primer arranque ────────────────────────────────────────────────────────────────────────────

    // Las redes Wi-Fi a la vista y si hay cable: avisa con "redesListas"
    Q_INVOKABLE void buscarRedes()
    {
        auto *p = new QProcess(this);
        connect(p, &QProcess::finished, this, [this, p] {
            QVariantMap porNombre;
            const QStringList lineas = QString::fromUtf8(p->readAllStandardOutput()).split(QLatin1Char('\n'), Qt::SkipEmptyParts);
            for (const QString &l : lineas) {
                const QStringList c = camposNmcli(l);
                if (c.size() < 4 || c[1].isEmpty())
                    continue;
                const int senal = c[3].toInt();
                QVariantMap red = porNombre.value(c[1]).toMap();
                if (!red.isEmpty() && red.value(QStringLiteral("senal")).toInt() >= senal && c[0] != QLatin1String("*"))
                    continue;
                red[QStringLiteral("nombre")] = c[1];
                red[QStringLiteral("clave")] = !c[2].isEmpty() && c[2] != QLatin1String("--");
                red[QStringLiteral("senal")] = senal;
                red[QStringLiteral("conectada")] = red.value(QStringLiteral("conectada")).toBool() || c[0] == QLatin1String("*");
                porNombre[c[1]] = red;
            }
            QVariantList redes = porNombre.values();
            std::sort(redes.begin(), redes.end(), [](const QVariant &a, const QVariant &b) {
                return a.toMap().value(QStringLiteral("senal")).toInt() > b.toMap().value(QStringLiteral("senal")).toInt();
            });
            p->deleteLater();
            // ¿Cable conectado?
            auto *q = new QProcess(this);
            connect(q, &QProcess::finished, this, [this, q, redes] {
                bool cable = false;
                for (const QString &l : QString::fromUtf8(q->readAllStandardOutput()).split(QLatin1Char('\n'), Qt::SkipEmptyParts)) {
                    const QStringList c = camposNmcli(l);
                    if (c.size() >= 2 && c[0] == QLatin1String("ethernet") && c[1] == QLatin1String("connected"))
                        cable = true;
                }
                q->deleteLater();
                Q_EMIT redesListas(redes, cable);
            });
            q->start(QStringLiteral("nmcli"), {QStringLiteral("-t"), QStringLiteral("-f"), QStringLiteral("TYPE,STATE"), QStringLiteral("device")});
        });
        p->start(QStringLiteral("nmcli"), {QStringLiteral("-t"), QStringLiteral("-f"), QStringLiteral("IN-USE,SSID,SECURITY,SIGNAL"),
                                            QStringLiteral("device"), QStringLiteral("wifi"), QStringLiteral("list"),
                                            QStringLiteral("--rescan"), QStringLiteral("yes")});
    }

    // Conectarse a una red (la clave va por D-Bus, nunca en la línea de un programa): avisa con "redConectada"
    Q_INVOKABLE void conectarRed(const QString &nombre, const QString &clave)
    {
        QDBusConnection bus = QDBusConnection::systemBus();
        QString dispositivo;
        QDBusInterface nm(NM, QStringLiteral("/org/freedesktop/NetworkManager"), NM, bus);
        const QDBusReply<QList<QDBusObjectPath>> dispositivos = nm.call(QStringLiteral("GetDevices"));
        for (const QDBusObjectPath &d : dispositivos.value()) {
            QDBusInterface dev(NM, d.path(), NM + QStringLiteral(".Device"), bus);
            if (dev.property("DeviceType").toUInt() == 2) {   // Wi-Fi
                dispositivo = d.path();
                break;
            }
        }
        if (dispositivo.isEmpty()) {
            Q_EMIT redConectada(nombre, false);
            return;
        }
        AjustesRed ajustes;
        ajustes[QStringLiteral("connection")] = {{QStringLiteral("id"), nombre}, {QStringLiteral("type"), QStringLiteral("802-11-wireless")}};
        ajustes[QStringLiteral("802-11-wireless")] = {{QStringLiteral("ssid"), nombre.toUtf8()}, {QStringLiteral("mode"), QStringLiteral("infrastructure")}};
        if (!clave.isEmpty())
            ajustes[QStringLiteral("802-11-wireless-security")] = {{QStringLiteral("key-mgmt"), QStringLiteral("wpa-psk")}, {QStringLiteral("psk"), clave}};
        QDBusMessage m = QDBusMessage::createMethodCall(NM, QStringLiteral("/org/freedesktop/NetworkManager"), NM, QStringLiteral("AddAndActivateConnection"));
        m << QVariant::fromValue(ajustes) << QVariant::fromValue(QDBusObjectPath(dispositivo)) << QVariant::fromValue(QDBusObjectPath(QStringLiteral("/")));
        auto *w = new QDBusPendingCallWatcher(bus.asyncCall(m), this);
        connect(w, &QDBusPendingCallWatcher::finished, this, [this, w, nombre] {
            QDBusPendingReply<QDBusObjectPath, QDBusObjectPath> r = *w;
            w->deleteLater();
            if (r.isError()) {
                qWarning() << "Bienvenida: no se pudo conectar" << r.error().message();
                Q_EMIT redConectada(nombre, false);
                return;
            }
            esperarConexion(nombre, r.argumentAt<0>().path(), r.argumentAt<1>().path(), 0);
        });
    }

    // Idioma, teclado y hora de todo el equipo (localectl y timedatectl; los permite plasma-setup)
    Q_INVOKABLE void aplicarRegion(const QString &idioma, const QString &distribucion, const QString &variante, const QString &zona)
    {
        if (ensayo())
            return;
        QProcess::startDetached(QStringLiteral("localectl"), {QStringLiteral("set-locale"), QStringLiteral("LANG=") + idioma});
        QProcess::startDetached(QStringLiteral("localectl"), {QStringLiteral("set-x11-keymap"), distribucion, QStringLiteral("pc105"), variante});
        QProcess::startDetached(QStringLiteral("timedatectl"), {QStringLiteral("set-timezone"), zona});
    }

    // Un nombre de usuario técnico a partir del nombre (sin tildes ni espacios; no se muestra)
    Q_INVOKABLE QString usuarioPara(const QString &nombre) const
    {
        QString base = nombre.normalized(QString::NormalizationForm_D).toLower();
        base.remove(QRegularExpression(QStringLiteral("[^a-z0-9]")));
        while (!base.isEmpty() && base[0].isDigit())
            base.remove(0, 1);
        base = base.left(24);
        if (base.isEmpty())
            base = QStringLiteral("persona");
        QString u = base;
        for (int n = 2; getpwnam(u.toLocal8Bit().constData()); ++n)
            u = base + QString::number(n);
        return u;
    }

    // Crear la cuenta (ayudante de plasma-setup), dejar lo elegido para la continuación y marcar el
    // primer arranque como hecho. Avisa con "cuentaLista(bien, usuario)".
    Q_INVOKABLE void crearCuenta(const QString &nombre, const QString &clave, const QVariantMap &elegido)
    {
        if (ensayo()) {
            Q_EMIT cuentaLista(true, QString());
            return;
        }
        const QString usuario = usuarioPara(nombre);
        const KConfig ps(QStringLiteral("plasmasetuprc"));
        QStringList grupos = ps.group(QStringLiteral("Accounts")).readEntry("UserGroups", QStringLiteral("wheel")).split(QLatin1Char(','), Qt::SkipEmptyParts);
        if (grupos.isEmpty())
            grupos << QStringLiteral("wheel");
        accionKde(QStringLiteral("createuser"),
                  {{QStringLiteral("username"), usuario}, {QStringLiteral("fullName"), nombre.trimmed()},
                   {QStringLiteral("password"), clave.toUtf8()}, {QStringLiteral("extraGroups"), grupos}},
                  [this, usuario, elegido](bool bien, const QVariantMap &) {
                      if (!bien) {
                          Q_EMIT cuentaLista(false, usuario);
                          return;
                      }
                      // Lo elegido (sin la clave) para seguir en su sesión; solo lo lee esa persona
                      QFile f(QStringLiteral("/var/tmp/borealis-bienvenida-") + usuario + QStringLiteral(".json"));
                      if (f.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
                          f.write(QJsonDocument(QJsonObject::fromVariantMap(elegido)).toJson());
                          f.close();
                          chmod(QFile::encodeName(f.fileName()).constData(), 0644);
                      }
                      accionKde(QStringLiteral("createflagfile"), {}, [this, usuario](bool, const QVariantMap &) {
                          Q_EMIT cuentaLista(true, usuario);
                      });
                  });
    }

    // Salir de la sesión especial (aparece el inicio de sesión con la cuenta nueva)
    Q_INVOKABLE void salirDeSesion() const
    {
        if (ensayo()) {
            QGuiApplication::quit();
            return;
        }
        QDBusConnection::sessionBus().asyncCall(QDBusMessage::createMethodCall(
            QStringLiteral("org.kde.Shutdown"), QStringLiteral("/Shutdown"), QStringLiteral("org.kde.Shutdown"), QStringLiteral("logout")));
    }

    // Al seguir en la cuenta nueva: lo elegido en los pasos 1 a 5 (vacío si no hay nada pendiente)
    QVariantMap continuacion() const
    {
        if (leer(QStringLiteral("borealisrc"), QStringLiteral("Bienvenida"), QStringLiteral("Hecha")) == QLatin1String("true"))
            return {};
        const passwd *pw = getpwuid(getuid());
        if (!pw)
            return {};
        QFile f(QStringLiteral("/var/tmp/borealis-bienvenida-") + QString::fromLocal8Bit(pw->pw_name) + QStringLiteral(".json"));
        if (!f.open(QIODevice::ReadOnly))
            return {};
        return QJsonDocument::fromJson(f.readAll()).object().toVariantMap();
    }
    Q_INVOKABLE QVariantMap elegidoAntes() const
    {
        return continuacion();
    }

    // Tu avatar como la foto de tu cuenta (AccountsService; cada persona puede cambiar la suya)
    Q_INVOKABLE void ponerAvatar(const QString &ruta) const
    {
        if (ensayo())
            return;
        QDBusConnection bus = QDBusConnection::systemBus();
        QDBusInterface cuentas(QStringLiteral("org.freedesktop.Accounts"), QStringLiteral("/org/freedesktop/Accounts"),
                               QStringLiteral("org.freedesktop.Accounts"), bus);
        const QDBusReply<QDBusObjectPath> yo = cuentas.call(QStringLiteral("FindUserById"), qint64(getuid()));
        if (!yo.isValid())
            return;
        QDBusInterface usuario(QStringLiteral("org.freedesktop.Accounts"), yo.value().path(), QStringLiteral("org.freedesktop.Accounts.User"), bus);
        usuario.asyncCall(QStringLiteral("SetIconFile"), ruta);
    }
    Q_INVOKABLE QString rutaAvatar() const
    {
        const QString dir = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation) + QStringLiteral("/borealis");
        QDir().mkpath(dir);
        return dir + QStringLiteral("/avatar.png");
    }

    QString modo() const
    {
        return m_modo;
    }
    bool ensayo() const
    {
        return m_modo == QLatin1String("ensayo");
    }

    // El primer nombre de la cuenta (el "nombre completo"; si no hay, el de usuario)
    QString nombreReal() const
    {
        const passwd *pw = getpwuid(getuid());
        if (!pw)
            return QString();
        QString completo = QString::fromLocal8Bit(pw->pw_gecos).section(QLatin1Char(','), 0, 0).trimmed();
        if (completo.isEmpty())
            completo = QString::fromLocal8Bit(pw->pw_name);
        return completo.section(QLatin1Char(' '), 0, 0);
    }

    // Paso 6 (escala): las pantallas encendidas, su escala de ahora y la recomendada, según kscreen-doctor.
    // [{ nombre: "eDP-1", escala: 1.5, recomendada: 2.0 }]. Solo lee: también en el ensayo.
    Q_INVOKABLE QVariantList pantallas() const
    {
        QProcess p;
        p.start(QStringLiteral("kscreen-doctor"), {QStringLiteral("-j")});
        QVariantList lista;
        if (!p.waitForFinished(4000))
            return lista;
        const auto salidas = QJsonDocument::fromJson(p.readAllStandardOutput()).object().value(QStringLiteral("outputs")).toArray();
        for (const auto &v : salidas) {
            const auto o = v.toObject();
            if (!o.value(QStringLiteral("enabled")).toBool())
                continue;
            // La resolución del modo actual (o la de la salida, si no se encuentra)
            QSize modo(o.value(QStringLiteral("size")).toObject().value(QStringLiteral("width")).toInt(),
                       o.value(QStringLiteral("size")).toObject().value(QStringLiteral("height")).toInt());
            const auto actual = o.value(QStringLiteral("currentModeId")).toVariant().toString();
            for (const auto &m : o.value(QStringLiteral("modes")).toArray()) {
                const auto mo = m.toObject();
                if (mo.value(QStringLiteral("id")).toVariant().toString() == actual) {
                    modo = QSize(mo.value(QStringLiteral("size")).toObject().value(QStringLiteral("width")).toInt(),
                                 mo.value(QStringLiteral("size")).toObject().value(QStringLiteral("height")).toInt());
                    break;
                }
            }
            const QSize mm(o.value(QStringLiteral("sizeMM")).toObject().value(QStringLiteral("width")).toInt(),
                           o.value(QStringLiteral("sizeMM")).toObject().value(QStringLiteral("height")).toInt());
            const bool interna = o.value(QStringLiteral("type")).toInt() == 7;   // KScreen::Output::Panel
            lista.append(QVariantMap{{QStringLiteral("nombre"), o.value(QStringLiteral("name")).toString()},
                                     {QStringLiteral("escala"), o.value(QStringLiteral("scale")).toDouble(1.0)},
                                     {QStringLiteral("recomendada"), escalaRecomendada(modo, mm, interna)}});
        }
        return lista;
    }

    // La escala que KDE elige para una pantalla nueva: el mismo cálculo de KWin
    // (OutputConfigurationStore::chooseScale), para que "Recomendada" no dependa de cómo quedó la pantalla.
    static double escalaRecomendada(const QSize &modo, const QSize &mm, bool interna)
    {
        if (mm.width() < 3 || mm.height() < 3 || modo.isEmpty())
            return 1.0;
        double dpiObjetivo;
        double minimo;
        if (interna) {
            const QString chasis = QDBusInterface(QStringLiteral("org.freedesktop.hostname1"), QStringLiteral("/org/freedesktop/hostname1"),
                                                  QStringLiteral("org.freedesktop.hostname1"), QDBusConnection::systemBus())
                                       .property("Chassis").toString();
            const bool telefono = chasis == QLatin1String("handset") || chasis == QLatin1String("watch");
            const bool tableta = chasis == QLatin1String("tablet");
            const bool tapa = !QDir(QStringLiteral("/proc/acpi/button/lid")).entryList(QDir::Dirs | QDir::NoDotAndDotDot).isEmpty()
                              || chasis == QLatin1String("laptop") || chasis == QLatin1String("convertible");
            if (!telefono && !tableta && tapa) {
                dpiObjetivo = 125;
                minimo = 800;
            } else if (tableta || (!telefono && std::min(mm.width(), mm.height()) > 90)) {
                dpiObjetivo = 130;
                minimo = 720;
            } else {
                dpiObjetivo = 135;
                minimo = 360;
            }
        } else {
            dpiObjetivo = mm.height() > 500 ? 30.5 : 96;   // televisor o monitor
            minimo = 800;
        }
        const double dpiX = modo.width() / (mm.width() / 25.4);
        const double escalaX = std::clamp(dpiX / dpiObjetivo, 1.0, std::clamp(modo.width() / minimo, 1.0, 3.0));
        const double dpiY = modo.height() / (mm.height() / 25.4);
        const double escalaY = std::clamp(dpiY / dpiObjetivo, 1.0, std::clamp(modo.height() / minimo, 1.0, 3.0));
        double escala = std::round(100.0 * std::min(escalaX, escalaY) / 5) * 5 / 100.0;
        if (escala < 1.20)
            return 1.0;
        const double entera = std::round(escala);
        return std::abs(entera - escala) < 0.06 ? entera : escala;
    }

    // Correr un programa; al terminar avisa con "terminado(id, bien)". Nunca en el ensayo.
    Q_INVOKABLE void correr(const QString &id, const QString &programa, const QStringList &argumentos)
    {
        if (ensayo()) {
            Q_EMIT terminado(id, true);
            return;
        }
        auto *p = new QProcess(this);
        connect(p, &QProcess::finished, this, [this, p, id](int codigo, QProcess::ExitStatus estado) {
            Q_EMIT terminado(id, estado == QProcess::NormalExit && codigo == 0);
            p->deleteLater();
        });
        connect(p, &QProcess::errorOccurred, this, [this, p, id](QProcess::ProcessError e) {
            if (e == QProcess::FailedToStart) {
                Q_EMIT terminado(id, false);
                p->deleteLater();
            }
        });
        p->start(programa, argumentos);
    }

    // Un ajuste en ~/.config/<archivo> (formato de KDE: borealisrc, kdeglobals…). Nunca en el ensayo.
    Q_INVOKABLE void guardar(const QString &archivo, const QString &grupo, const QString &clave, const QString &valor, bool avisar = false)
    {
        if (ensayo())
            return;
        KConfig c(archivo);
        KConfigGroup g = c.group(grupo);
        // "avisar": las apps abiertas se enteran al momento (p. ej. la velocidad de las animaciones)
        g.writeEntry(clave, valor, avisar ? KConfigBase::Notify | KConfigBase::Persistent : KConfigBase::Persistent);
        c.sync();
    }
    Q_INVOKABLE QString leer(const QString &archivo, const QString &grupo, const QString &clave, const QString &porDefecto = QString()) const
    {
        KConfig c(archivo);
        return c.group(grupo).readEntry(clave, porDefecto);
    }

    // Que Aura salude al cerrar la Bienvenida (Aura revisa su archivo cada segundo)
    Q_INVOKABLE void pedirSaludo() const
    {
        if (ensayo())
            return;
        QSettings s(QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/borealis-aura.conf"),
                    QSettings::IniFormat);
        s.setValue(QStringLiteral("Aura/saludar"), true);
        s.sync();
    }

    // Al llegar al escritorio: Conoce Borealis se fija en la Barra y se abre sola a los ~2,6 s
    // (ficha os-bienvenida § 5). Queda corriendo aunque la Bienvenida se cierre.
    Q_INVOKABLE void abrirConoce() const
    {
        if (ensayo())
            return;
        QProcess::startDetached(QStringLiteral("borealis-conoce"), {QStringLiteral("--primera")});
    }

    QString capturas() const
    {
        return qEnvironmentVariable("BOREALIS_CAPTURAS");
    }

    // ¿El disco del sistema está cifrado? (algún volumen de dm-crypt abierto)
    bool discoCifrado() const
    {
        const QDir bloques(QStringLiteral("/sys/block"));
        for (const QString &b : bloques.entryList({QStringLiteral("dm-*")}, QDir::Dirs | QDir::System)) {
            QFile f(bloques.filePath(b) + QStringLiteral("/dm/uuid"));
            if (f.open(QIODevice::ReadOnly) && f.readAll().startsWith("CRYPT-"))
                return true;
        }
        return false;
    }

    // La miniatura de un paquete de fondos (/usr/share/wallpapers/<carpeta>)
    Q_INVOKABLE QString miniatura(const QString &carpeta) const
    {
        const QString r = QStringLiteral("/usr/share/wallpapers/") + carpeta + QStringLiteral("/contents/screenshot.png");
        return QFileInfo::exists(r) ? QUrl::fromLocalFile(r).toString() : QString();
    }

    // La imagen del paquete que mejor cubre la pantalla: la más chica que no sea menor que ella
    // (si ninguna alcanza, la más grande)
    Q_INVOKABLE QString imagen(const QString &carpeta) const
    {
        QSize pantalla(1920, 1080);
        if (QScreen *s = QGuiApplication::primaryScreen())
            pantalla = s->size() * s->devicePixelRatio();
        const QDir dir(QStringLiteral("/usr/share/wallpapers/") + carpeta + QStringLiteral("/contents/images"));
        QString mejor, mayor;
        qint64 areaMejor = -1, areaMayor = -1;
        for (const QFileInfo &f : dir.entryInfoList(QDir::Files)) {
            const QSize t = QImageReader(f.filePath()).size();
            if (!t.isValid())
                continue;
            const qint64 area = qint64(t.width()) * t.height();
            if (area > areaMayor) {
                areaMayor = area;
                mayor = f.filePath();
            }
            if (t.width() >= pantalla.width() && t.height() >= pantalla.height() && (areaMejor < 0 || area < areaMejor)) {
                areaMejor = area;
                mejor = f.filePath();
            }
        }
        const QString r = mejor.isEmpty() ? mayor : mejor;
        return r.isEmpty() ? miniatura(carpeta) : QUrl::fromLocalFile(r).toString();
    }

    // La hora ahora mismo en una zona horaria ("America/Bogota"): {hora, minuto}
    Q_INVOKABLE QVariantMap horaEn(const QString &zona) const
    {
        const QTimeZone z(zona.toUtf8());
        const QDateTime ahora = QDateTime::currentDateTime().toTimeZone(z.isValid() ? z : QTimeZone::systemTimeZone());
        return {{QStringLiteral("hora"), ahora.time().hour()}, {QStringLiteral("minuto"), ahora.time().minute()}};
    }

    // Diferencia con UTC de una zona, en horas (para mostrar "UTC −5")
    Q_INVOKABLE double utcDe(const QString &zona) const
    {
        const QTimeZone z(zona.toUtf8());
        return z.isValid() ? z.offsetFromUtc(QDateTime::currentDateTimeUtc()) / 3600.0 : 0.0;
    }

    Q_INVOKABLE void abrirEnlace(const QString &enlace) const
    {
        QDesktopServices::openUrl(QUrl(enlace));
    }

Q_SIGNALS:
    void terminado(const QString &id, bool bien);
    void redesListas(const QVariantList &redes, bool cable);
    void redConectada(const QString &nombre, bool bien);
    void cuentaLista(bool bien, const QString &usuario);

private:
    // Una acción del ayudante de plasma-setup (org.kde.plasmasetup.<nombre>; polkit la permite sin
    // clave solo al usuario de la sesión especial)
    void accionKde(const QString &nombre, const QVariantMap &argumentos, std::function<void(bool, const QVariantMap &)> alTerminar)
    {
        KAuth::Action a(QStringLiteral("org.kde.plasmasetup.") + nombre);
        a.setHelperId(QStringLiteral("org.kde.plasmasetup"));
        a.setArguments(argumentos);
        KAuth::ExecuteJob *job = a.execute();
        connect(job, &KJob::result, this, [job, nombre, alTerminar] {
            const bool bien = job->error() == 0;
            if (!bien)
                qWarning() << "Bienvenida:" << nombre << "falló:" << job->errorString();
            alTerminar(bien, job->data());
        });
        job->start();
    }

    // Espera a que la red quede conectada (hasta 25 s); si no, borra la conexión a medias
    void esperarConexion(const QString &nombre, const QString &ajustes, const QString &activa, int vuelta)
    {
        QDBusInterface ac(NM, activa, NM + QStringLiteral(".Connection.Active"), QDBusConnection::systemBus());
        const uint estado = ac.isValid() ? ac.property("State").toUInt() : 4;
        if (estado == 2) {   // conectada
            Q_EMIT redConectada(nombre, true);
            return;
        }
        if (estado >= 3 || vuelta >= 50) {   // se cayó o tardó demasiado
            QDBusConnection::systemBus().asyncCall(QDBusMessage::createMethodCall(NM, ajustes, NM + QStringLiteral(".Settings.Connection"), QStringLiteral("Delete")));
            Q_EMIT redConectada(nombre, false);
            return;
        }
        QTimer::singleShot(500, this, [this, nombre, ajustes, activa, vuelta] { esperarConexion(nombre, ajustes, activa, vuelta + 1); });
    }

    QString m_modo;
};

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("borealis-bienvenida"));
    app.setApplicationDisplayName(QStringLiteral("Bienvenida"));
    app.setDesktopFileName(QStringLiteral("org.borealis.bienvenida"));

    const QStringList args = app.arguments();
    QString modo = QStringLiteral("completa");
    if (args.contains(QStringLiteral("--ensayo")) || !qEnvironmentVariableIsEmpty("BOREALIS_CAPTURAS"))
        modo = QStringLiteral("ensayo");
    else if (args.contains(QStringLiteral("--repetir")))
        modo = QStringLiteral("repetir");
    else if (args.contains(QStringLiteral("--primer-arranque")))
        modo = QStringLiteral("primera");
    else if (args.contains(QStringLiteral("--continuar")))
        modo = QStringLiteral("continuar");
    qDBusRegisterMetaType<AjustesRed>();
    Sistema sistema(modo);
    // Al entrar a cualquier cuenta corre "--continuar": solo se muestra si esta persona tiene algo pendiente
    if (modo == QLatin1String("continuar") && sistema.continuacion().isEmpty())
        return 0;
    QQmlApplicationEngine motor;
    motor.rootContext()->setContextProperty(QStringLiteral("sistema"), &sistema);
    motor.load(QUrl::fromLocalFile(Borealis::carpetaInterfaz(QStringLiteral("bienvenida")) + QStringLiteral("/bienvenida/main.qml")));
    if (motor.rootObjects().isEmpty())
        return 1;
    return app.exec();
}

#include "main.moc"
