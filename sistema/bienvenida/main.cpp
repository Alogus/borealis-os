/*
 * Borealis OS · Bienvenida (ficha os-bienvenida v2.1). Arranque de la app.
 * Tres modos:
 *   borealis-bienvenida            completa: todos los pasos; lo que se elige se aplica en la sesión
 *                                  (fondo, tamaño, negrita, reducir movimiento). La cuenta, el idioma, la
 *                                  hora y la red llegan con el primer arranque (parte 3c).
 *   borealis-bienvenida --repetir  Ajustes › Sistema › Repetir la bienvenida: 6, 7, 8, Conoce, Apoya y Todo listo
 *   borealis-bienvenida --ensayo   se recorre entera sin cambiar nada (pastillas para saltar arriba)
 * "sistema" para el QML: los fondos instalados, la hora de una ciudad, si el disco está cifrado, abrir
 * un enlace, correr programas (avisa al terminar) y guardar ajustes.
 * La interfaz vive en /usr/share/borealis/bienvenida/main.qml.
 */
#include "prueba.h"

#include <KConfig>
#include <KConfigGroup>

#include <QDateTime>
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

private:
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
    Sistema sistema(modo);
    QQmlApplicationEngine motor;
    motor.rootContext()->setContextProperty(QStringLiteral("sistema"), &sistema);
    motor.load(QUrl::fromLocalFile(Borealis::carpetaInterfaz(QStringLiteral("bienvenida")) + QStringLiteral("/bienvenida/main.qml")));
    if (motor.rootObjects().isEmpty())
        return 1;
    return app.exec();
}

#include "main.moc"
