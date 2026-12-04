/*
 * Borealis OS · modo prueba de nuestras apps (solo en versiones alfa).
 * Con "borealis-prueba archivos" (o ajustes), la app lee su interfaz (QML, iconos, textos) de la carpeta
 * compartida con el PC de trabajo en vez de /usr/share/borealis: los cambios visuales se ven en segundos,
 * sin construir una imagen. Abierta de la forma normal, la app no cambia en nada.
 * En la beta y la estable se compila SIN esto (cmake -DBOREALIS_MODO_PRUEBA=OFF): no existe.
 */
#pragma once

#include <QFileInfo>
#include <QString>

#include <cstdio>

namespace Borealis
{

inline QString carpetaPrueba(const QString &app)
{
#ifdef BOREALIS_MODO_PRUEBA
    const QString prueba = qEnvironmentVariable("BOREALIS_PRUEBA");
    if (!prueba.isEmpty() && QFileInfo::exists(prueba + QLatin1Char('/') + app + QStringLiteral("/main.qml")))
        return prueba;
#else
    Q_UNUSED(app);
#endif
    return QString();
}

// Dónde vive la interfaz de la app
inline QString carpetaInterfaz(const QString &app)
{
    const QString prueba = carpetaPrueba(app);
    if (!prueba.isEmpty()) {
        std::fprintf(stderr, "Borealis · modo prueba: %s lee su interfaz de %s\n", qPrintable(app), qPrintable(prueba));
        return prueba;
    }
    return QStringLiteral("/usr/share/borealis");
}

} // namespace Borealis
