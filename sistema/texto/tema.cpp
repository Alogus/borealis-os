#include "tema.h"

#include <QFileInfo>
#include <QProcess>
#include <QSettings>
#include <QStandardPaths>

namespace
{
// El orden del selector (ficha § 2, 2026-12-13): Borealis primero; de cálido a frío; Moon, la neutra, al final
const QStringList nombres = { QStringLiteral("Borealis"), QStringLiteral("Venus"), QStringLiteral("Mars"),
                              QStringLiteral("Earth"), QStringLiteral("Neptune"), QStringLiteral("Moon") };
const QColor lily(0xb7, 0x9c, 0xfe), peach(0xe9, 0x97, 0x94), melon(0xfe, 0x95, 0x65),
    neptune(0x7d, 0xb8, 0xff), aurora(0x7f, 0xe3, 0xb0), mango(0xff, 0xde, 0x8a),
    lunaBase(0xb2, 0xc4, 0xe8), lunaClara(0xd1, 0xdc, 0xf3), lunaOscura(0xa0, 0xa8, 0xc8);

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
                            : e == QLatin1String("aurora")                              ? QStringLiteral("Earth")
                                                                                         : QStringLiteral("Borealis");
            if (m != QLatin1String("Borealis")) {
                s.setValue(QStringLiteral("Apariencia/Mezcla"), m);
                s.sync();
                m_mezcla = m;
                aplicarAlSistema();
            }
        }
    }
    // Uranus pasó a llamarse Earth (2026-12-13): mismos colores, otro nombre y otro tema de carpetas
    if (s.value(QStringLiteral("Apariencia/Mezcla")).toString() == QLatin1String("Uranus")) {
        s.setValue(QStringLiteral("Apariencia/Mezcla"), QStringLiteral("Earth"));
        s.sync();
        m_mezcla = QStringLiteral("Earth");
        aplicarAlSistema();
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
    if (m == QLatin1String("Uranus"))
        m = QStringLiteral("Earth");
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
    // Uno después del otro: los dos reescriben kdeglobals, y la herramienta del color termina de guardar
    // un poco después de volver (con el tema de carpetas que leyó antes). Por eso: el color, una pausa,
    // las carpetas, y una comprobación al final (si el tema quedó pisado, se aplica otra vez).
    const QString iconos = m_mezcla == QLatin1String("Borealis") ? QStringLiteral("Orbit") : QStringLiteral("Orbit-") + m_mezcla;
    // Los datos se guardan al empezar ($1 color, $2 carpetas, $3 mezcla): dentro de una función, $1..$3
    // son los de la función (vacíos), y la comprobación se retiraba siempre sin cambiar las carpetas
    QProcess::startDetached(QStringLiteral("sh"),
        { QStringLiteral("-c"),
          QStringLiteral(
              "color=\"$1\"; tema=\"$2\"; mezcla=\"$3\"; "
              "carpetas() { if [ -x /usr/libexec/plasma-changeicons ]; then /usr/libexec/plasma-changeicons \"$tema\"; "
              "else kwriteconfig6 --file kdeglobals --group Icons --key Theme \"$tema\" && "
              "dbus-send --session --type=signal /KIconLoader org.kde.KIconLoader.iconChanged int32:0; fi; }; "
              // Si mientras tanto se eligió otra mezcla, este intento se retira (no pisa la nueva)
              "sigue() { [ \"$(kreadconfig6 --file borealisrc --group Apariencia --key Mezcla)\" = \"$mezcla\" ]; }; "
              "plasma-apply-colorscheme --accent-color \"$color\" >/dev/null 2>&1; sleep 1; sigue || exit 0; carpetas; "
              "for i in 1 2 3; do sleep 2; sigue || exit 0; "
              "[ \"$(kreadconfig6 --file kdeglobals --group Icons --key Theme)\" = \"$tema\" ] && break; carpetas; done"),
          QStringLiteral("sh"), baseDe(m_mezcla).name(), iconos, m_mezcla });
}

QColor Tema::baseDe(const QString &m) const
{
    if (m == QLatin1String("Mars"))
        return melon;
    if (m == QLatin1String("Neptune"))
        return neptune;
    if (m == QLatin1String("Venus"))
        return mango;
    if (m == QLatin1String("Earth"))
        return aurora;
    if (m == QLatin1String("Moon"))
        return lunaBase;
    return lily;                                  // Borealis
}

QVariantList Tema::degradadoDe(const QString &m) const
{
    // Borealis: el degradado de la marca, igual que hoy (Lily → Peach → Melon)
    if (m == QLatin1String("Venus"))
        return { mango, mezclar(mango, peach, 0.5), peach };     // Mango → Peach, 50 / 50
    if (m == QLatin1String("Mars"))
        return { melon, mezclar(melon, peach, 0.55), peach };
    if (m == QLatin1String("Neptune"))
        return { neptune, mezclar(neptune, lily, 0.55), lily };
    if (m == QLatin1String("Earth"))
        return { aurora, mezclar(aurora, neptune, 0.55), neptune };
    if (m == QLatin1String("Moon"))
        return { lunaClara, mezclar(lunaClara, lunaOscura, 0.5), lunaOscura };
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
