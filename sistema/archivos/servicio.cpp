// Borealis OS · Archivos · servicio org.freedesktop.FileManager1 (ver servicio.h)
#include "servicio.h"

#include <QCoreApplication>
#include <QDBusConnection>
#include <QProcess>

ServicioArchivos::ServicioArchivos(QObject *padre)
    : QObject(padre)
{
    m_reposo.setSingleShot(true);
    m_reposo.setInterval(60000);
    connect(&m_reposo, &QTimer::timeout, qApp, &QCoreApplication::quit);
    m_reposo.start();
}

bool ServicioArchivos::registrar()
{
    QDBusConnection bus = QDBusConnection::sessionBus();
    if (!bus.registerService(QStringLiteral("org.freedesktop.FileManager1")))
        return false;
    return bus.registerObject(QStringLiteral("/org/freedesktop/FileManager1"), this, QDBusConnection::ExportScriptableSlots);
}

void ServicioArchivos::abrir(const QStringList &uris)
{
    // Una ventana por pedido. Si es un archivo, Archivos abre su carpeta con ese archivo elegido.
    for (const QString &u : uris)
        QProcess::startDetached(QStringLiteral("borealis-archivos"), {u});
    m_reposo.start();
}

void ServicioArchivos::ShowFolders(const QStringList &uris, const QString &)
{
    abrir(uris);
}

void ServicioArchivos::ShowItems(const QStringList &uris, const QString &)
{
    abrir(uris);
}

void ServicioArchivos::ShowItemProperties(const QStringList &uris, const QString &)
{
    // Archivos muestra los detalles en su panel: se abre la carpeta con el archivo elegido
    abrir(uris);
}
