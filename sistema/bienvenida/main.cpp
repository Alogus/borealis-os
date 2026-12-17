/*
 * Borealis OS · Bienvenida (ficha os-bienvenida v2.1). Arranque de la app.
 * Parte 3a: todas las pantallas en modo ensayo. Se ve y se recorre entera, pero no cambia nada del
 * sistema (no crea la cuenta, no conecta redes, no cambia idioma, hora ni fondo).
 * "sistema" para el QML: los fondos instalados, la hora de una ciudad, si el disco está cifrado y abrir
 * un enlace en el navegador.
 * La interfaz vive en /usr/share/borealis/bienvenida/main.qml.
 * Uso: borealis-bienvenida
 */
#include "prueba.h"

#include <QDateTime>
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
    // Parte 3a: siempre es un ensayo
    Q_PROPERTY(bool ensayo READ ensayo CONSTANT)
    Q_PROPERTY(bool discoCifrado READ discoCifrado CONSTANT)
    // Solo para revisar en GitHub: carpeta donde guardar una foto de cada pantalla (y luego se cierra)
    Q_PROPERTY(QString capturas READ capturas CONSTANT)

public:
    using QObject::QObject;

    bool ensayo() const
    {
        return true;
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
};

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("borealis-bienvenida"));
    app.setApplicationDisplayName(QStringLiteral("Bienvenida"));
    app.setDesktopFileName(QStringLiteral("org.borealis.bienvenida"));

    Sistema sistema;
    QQmlApplicationEngine motor;
    motor.rootContext()->setContextProperty(QStringLiteral("sistema"), &sistema);
    motor.load(QUrl::fromLocalFile(Borealis::carpetaInterfaz(QStringLiteral("bienvenida")) + QStringLiteral("/bienvenida/main.qml")));
    if (motor.rootObjects().isEmpty())
        return 1;
    return app.exec();
}

#include "main.moc"
