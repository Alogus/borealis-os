// Borealis OS · lo que el menú de la ventana de nuestras apps le pide al sistema (KWin), igual que
// el marco (sistema/marco/marco.cpp › abrirMenu): acomodar, siempre encima y mover a otro Espacio.
// En QML: ventanaSistema.atajo("Window Quick Tile Left"), ventanaSistema.espacios()
#pragma once

#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QObject>
#include <QSettings>
#include <QStandardPaths>
#include <QStringList>

namespace Borealis
{
class VentanaSistema : public QObject
{
    Q_OBJECT
public:
    using QObject::QObject;

    // Un atajo de KWin por su nombre (los mismos que usa el marco)
    Q_INVOKABLE void atajo(const QString &nombre) const
    {
        QDBusMessage m = QDBusMessage::createMethodCall(QStringLiteral("org.kde.kglobalaccel"),
                                                        QStringLiteral("/component/kwin"),
                                                        QStringLiteral("org.kde.kglobalaccel.Component"),
                                                        QStringLiteral("invokeShortcut"));
        m << nombre;
        QDBusConnection::sessionBus().asyncCall(m);
    }

    // Los nombres de los Espacios de la persona (uno o más)
    Q_INVOKABLE QStringList espacios() const
    {
        QSettings kwin(QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/kwinrc"),
                       QSettings::IniFormat);
        const int n = qMax(1, kwin.value(QStringLiteral("Desktops/Number"), 1).toInt());
        QStringList l;
        for (int i = 1; i <= n; ++i)
            l << kwin.value(QStringLiteral("Desktops/Name_%1").arg(i), QStringLiteral("Espacio %1").arg(i)).toString();
        return l;
    }
};
}
