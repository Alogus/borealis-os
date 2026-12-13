/*
 * Borealis OS · Color de énfasis = mezclas (os-parche-color-enfasis).
 * import Borealis.Texto  →  Tema.base · Tema.uno / Tema.medio / Tema.dos (degradado) · Tema.multicolor
 *                           Tema.deSeccion(color) · Tema.mezcla (Borealis|Venus|Mars|Earth|Neptune|Moon)
 *
 * Una mezcla tiene un degradado (lo que tiene relleno: interruptores, botón principal, aro de foco,
 * checks, carpetas grandes) y un color base (lo fino: títulos, enlaces, tintes, iconos de buscar).
 * Borealis es la predeterminada y se ve como siempre: multicolor, con Lily como base.
 *
 * Se guarda en ~/.config/borealisrc ([Apariencia] Mezcla=…) y se aplica al instante: cada pieza mira el
 * archivo y cambia sola. Al elegirla (Ajustes) también se cambian el énfasis de Plasma (AccentColor, el
 * color base) y el tema de iconos (carpetas Orbit de la mezcla).
 */
#pragma once

#include <QColor>
#include <QFileSystemWatcher>
#include <QObject>
#include <QString>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

class Tema : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QString mezcla READ mezcla WRITE ponerMezcla NOTIFY cambio)
    Q_PROPERTY(QColor base READ base NOTIFY cambio)
    Q_PROPERTY(QColor uno READ uno NOTIFY cambio)
    Q_PROPERTY(QColor medio READ medio NOTIFY cambio)
    Q_PROPERTY(QColor dos READ dos NOTIFY cambio)
    Q_PROPERTY(bool multicolor READ multicolor NOTIFY cambio)
    Q_PROPERTY(QVariantList mezclas READ mezclas CONSTANT)

public:
    explicit Tema(QObject *padre = nullptr);

    QString mezcla() const { return m_mezcla; }
    void ponerMezcla(const QString &mezcla);    // lo usa Ajustes: guarda, cambia Plasma y avisa a todas las piezas
    QColor base() const { return baseDe(m_mezcla); }
    QColor uno() const;
    QColor medio() const;
    QColor dos() const;
    bool multicolor() const { return m_mezcla == QLatin1String("Borealis"); }
    QVariantList mezclas() const;

    // El color de una sección (títulos, tarjeta elegida de Ajustes): el suyo con Borealis; si no, el base
    // Desde QML se llama con Tema.mezcla de segundo: así el color se recalcula al cambiar la mezcla
    Q_INVOKABLE QColor deSeccion(const QColor &propio, const QString &mezcla = QString()) const
    {
        Q_UNUSED(mezcla)
        return multicolor() ? propio : base();
    }
    Q_INVOKABLE QColor baseDe(const QString &mezcla) const;
    Q_INVOKABLE QVariantList degradadoDe(const QString &mezcla) const;

Q_SIGNALS:
    void cambio();

private:
    void leer();
    void mirar();
    void aplicarAlSistema();
    static QString archivo();

    QString m_mezcla = QStringLiteral("Borealis");
    QFileSystemWatcher m_vigia;
};
