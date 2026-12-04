#include "grosor.h"

#include <QDir>
#include <QFileInfo>
#include <QSettings>
#include <QStandardPaths>

Grosor::Grosor(QObject *padre)
    : QObject(padre)
{
    // Se mira la carpeta (el archivo puede no existir todavía, o reemplazarse al guardarse)
    connect(&m_vigia, &QFileSystemWatcher::fileChanged, this, &Grosor::leer);
    connect(&m_vigia, &QFileSystemWatcher::directoryChanged, this, &Grosor::leer);
    leer();
}

QString Grosor::archivo() const
{
    return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/borealis-textorc");
}

void Grosor::mirar()
{
    const QString carpeta = QFileInfo(archivo()).absolutePath();
    if (!m_vigia.directories().contains(carpeta))
        m_vigia.addPath(carpeta);
    if (QFileInfo::exists(archivo()) && !m_vigia.files().contains(archivo()))
        m_vigia.addPath(archivo());
}

void Grosor::leer()
{
    mirar();
    QSettings s(archivo(), QSettings::IniFormat);
    QString n = s.value(QStringLiteral("Texto/grosor"), QStringLiteral("regular")).toString();
    if (n != QLatin1String("ligero") && n != QLatin1String("negrita"))
        n = QStringLiteral("regular");
    if (n == m_nivel)
        return;
    m_nivel = n;
    Q_EMIT cambio();
}

void Grosor::ponerNivel(const QString &nivel)
{
    if (nivel != QLatin1String("ligero") && nivel != QLatin1String("regular") && nivel != QLatin1String("negrita"))
        return;
    {
        QSettings s(archivo(), QSettings::IniFormat);
        s.setValue(QStringLiteral("Texto/grosor"), nivel);
    }
    leer();
}

int Grosor::contenido() const
{
    return m_nivel == QLatin1String("ligero") ? 300 : m_nivel == QLatin1String("negrita") ? 700 : 400;
}
int Grosor::boton() const
{
    return m_nivel == QLatin1String("ligero") ? 500 : m_nivel == QLatin1String("negrita") ? 700 : 600;
}
int Grosor::titulo() const
{
    return m_nivel == QLatin1String("ligero") ? 600 : m_nivel == QLatin1String("negrita") ? 800 : 700;
}
