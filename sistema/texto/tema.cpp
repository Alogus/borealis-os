#include "tema.h"

#include <QFileInfo>
#include <QProcess>
#include <QSettings>
#include <QStandardPaths>

namespace
{
const QStringList nombres = { QStringLiteral("Borealis"), QStringLiteral("Venus"), QStringLiteral("Mars"),
                              QStringLiteral("Neptune"), QStringLiteral("Uranus") };
const QColor lily(0xb7, 0x9c, 0xfe), peach(0xe9, 0x97, 0x94), melon(0xfe, 0x95, 0x65),
    neptune(0x7d, 0xb8, 0xff), aurora(0x7f, 0xe3, 0xb0);

QColor mezclar(const QColor &a, const QColor &b, double t)
{
    return QColor::fromRgbF(a.redF() + (b.redF() - a.redF()) * t, a.greenF() + (b.greenF() - a.greenF()) * t,
                            a.blueF() + (b.blueF() - a.blueF()) * t);
}

QString configDir()
{
    return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
}
} // namespace

Tema::Tema(QObject *padre)
    : QObject(padre)
{
    connect(&m_vigia, &QFileSystemWatcher::fileChanged, this, &Tema::leer);
    connect(&m_vigia, &QFileSystemWatcher::directoryChanged, this, &Tema::leer);
    // Migración (§ 8): quien tenía un color suelto pasa a su mezcla, una sola vez
    QSettings s(archivo(), QSettings::IniFormat);
    if (!s.contains(QStringLiteral("Apariencia/Mezcla"))) {
        const QString viejo = configDir() + QStringLiteral("/borealis-aparienciarc");
        if (QFileInfo::exists(viejo)) {
            const QString e = QSettings(viejo, QSettings::IniFormat).value(QStringLiteral("Apariencia/enfasis")).toString();
            const QString m = e == QLatin1String("peach") || e == QLatin1String("melon") ? QStringLiteral("Mars")
                            : e == QLatin1String("neptune")                             ? QStringLiteral("Neptune")
                            : e == QLatin1String("aurora")                              ? QStringLiteral("Uranus")
                                                                                         : QStringLiteral("Borealis");
            if (m != QLatin1String("Borealis")) {
                s.setValue(QStringLiteral("Apariencia/Mezcla"), m);
                s.sync();
                m_mezcla = m;
                aplicarAlSistema();
            }
        }
    }
    leer();
}

QString Tema::archivo()
{
    return configDir() + QStringLiteral("/borealisrc");
}

void Tema::mirar()
{
    const QString carpeta = QFileInfo(archivo()).absolutePath();
    if (!m_vigia.directories().contains(carpeta))
        m_vigia.addPath(carpeta);
    if (QFileInfo::exists(archivo()) && !m_vigia.files().contains(archivo()))
        m_vigia.addPath(archivo());
}

void Tema::leer()
{
    mirar();
    QSettings s(archivo(), QSettings::IniFormat);
    QString m = s.value(QStringLiteral("Apariencia/Mezcla"), QStringLiteral("Borealis")).toString();
    if (!nombres.contains(m))
        m = QStringLiteral("Borealis");
    if (m == m_mezcla)
        return;
    m_mezcla = m;
    Q_EMIT cambio();
}

void Tema::ponerMezcla(const QString &mezcla)
{
    if (!nombres.contains(mezcla) || mezcla == m_mezcla)
        return;
    {
        QSettings s(archivo(), QSettings::IniFormat);
        s.setValue(QStringLiteral("Apariencia/Mezcla"), mezcla);
    }
    m_mezcla = mezcla;
    Q_EMIT cambio();
    aplicarAlSistema();
}

// Plasma maneja un solo color: el base (las apps de KDE y de terceros lo toman). Y las carpetas de la mezcla.
void Tema::aplicarAlSistema()
{
    QProcess::startDetached(QStringLiteral("plasma-apply-colorscheme"),
                            { QStringLiteral("--accent-color"), baseDe(m_mezcla).name() });
    const QString iconos = m_mezcla == QLatin1String("Borealis") ? QStringLiteral("Orbit") : QStringLiteral("Orbit-") + m_mezcla;
    const QString cambiar = QStringLiteral("/usr/libexec/plasma-changeicons");
    if (QFileInfo::exists(cambiar)) {
        QProcess::startDetached(cambiar, { iconos });
    } else {
        // Sin la herramienta de Plasma: se escribe y se avisa a las apps abiertas
        QProcess::startDetached(QStringLiteral("sh"),
            { QStringLiteral("-c"),
              QStringLiteral("kwriteconfig6 --file kdeglobals --group Icons --key Theme \"$1\" && "
                             "dbus-send --session --type=signal /KIconLoader org.kde.KIconLoader.iconChanged int32:0"),
              QStringLiteral("sh"), iconos });
    }
}

QColor Tema::baseDe(const QString &m) const
{
    if (m == QLatin1String("Mars"))
        return melon;
    if (m == QLatin1String("Neptune"))
        return neptune;
    if (m == QLatin1String("Uranus"))
        return aurora;
    return lily;                                  // Borealis y Venus
}

QVariantList Tema::degradadoDe(const QString &m) const
{
    // Borealis: el degradado de la marca, igual que hoy (Lily → Peach → Melon)
    if (m == QLatin1String("Venus"))
        return { lily, mezclar(lily, peach, 0.55), peach };
    if (m == QLatin1String("Mars"))
        return { melon, mezclar(melon, peach, 0.55), peach };
    if (m == QLatin1String("Neptune"))
        return { neptune, mezclar(neptune, lily, 0.55), lily };
    if (m == QLatin1String("Uranus"))
        return { aurora, mezclar(aurora, neptune, 0.55), neptune };
    return { lily, peach, melon };
}

QColor Tema::uno() const { return degradadoDe(m_mezcla).at(0).value<QColor>(); }
QColor Tema::medio() const { return degradadoDe(m_mezcla).at(1).value<QColor>(); }
QColor Tema::dos() const { return degradadoDe(m_mezcla).at(2).value<QColor>(); }

QVariantList Tema::mezclas() const
{
    QVariantList l;
    for (const QString &n : nombres) {
        const QVariantList d = degradadoDe(n);
        l.append(QVariantMap{ { QStringLiteral("nombre"), n }, { QStringLiteral("base"), baseDe(n) },
                              { QStringLiteral("uno"), d.at(0) }, { QStringLiteral("medio"), d.at(1) },
                              { QStringLiteral("dos"), d.at(2) } });
    }
    return l;
}
