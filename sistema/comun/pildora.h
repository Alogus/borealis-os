/*
 * Borealis OS · LA píldora de controles de las ventanas (os-cabecera-borealis v1.1 § 0; os-ventanas § 2).
 * Un solo código para dibujarla: lo usan el marco del sistema (sistema/marco, apps de terceros) y la
 * cabecera de nuestras apps (sistema/comun/pildora_qml.h). Si cambia aquí, cambia en todas las ventanas.
 *
 * Barra 48 (Compacto 40) · píldora 32 (28), radio completo, blanco 9 % · botones 34 × 26 (32 × 22),
 * radio completo · icono blanco 80 %, pleno encendido · encima blanco 24 %, presionado 32 % ·
 * Cerrar encendido en Nova con el icono en Night · maximizada: Restaurar.
 * Iconos: Minimizar y Cerrar 18, Maximizar/Restaurar 17 (Compacto 16 y 15), trazo 2.
 */
#pragma once

#include <QColor>
#include <QPainter>
#include <QPainterPath>
#include <QRectF>
#include <QSettings>
#include <QStandardPaths>
#include <QString>

namespace Borealis::Pildora
{

enum Boton { Minimizar = 0, Maximizar = 1, Cerrar = 2 };

struct Medidas {
    qreal barra;    // alto de la barra de título / cabecera
    qreal pastilla; // alto de la píldora
    qreal boton;    // alto de cada botón
    qreal ancho;    // ancho de cada botón
};
inline Medidas medidas(bool compacto)
{
    return compacto ? Medidas{40, 28, 22, 32} : Medidas{48, 32, 26, 34};
}
// Ancho de la píldora con n botones (3 de aire a cada lado)
inline qreal anchoPara(int botones, bool compacto)
{
    return botones > 0 ? 6 + botones * medidas(compacto).ancho : 0;
}

// Ajustes › Ventanas › Compacto (lo escribe Ajustes; lo leen el marco y nuestras apps)
inline bool leerCompacto()
{
    QSettings s(QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/borealis-ventanasrc"),
                QSettings::IniFormat);
    return s.value(QStringLiteral("Marco/compacto"), false).toBool();
}

inline QString etiqueta(Boton b, bool maximizada)
{
    switch (b) {
    case Minimizar:
        return QStringLiteral("Minimizar");
    case Maximizar:
        return maximizada ? QStringLiteral("Restaurar") : QStringLiteral("Maximizar");
    default:
        return QStringLiteral("Cerrar");
    }
}

// El fondo de la píldora
inline void pintarFondo(QPainter *p, const QRectF &r)
{
    p->save();
    p->setRenderHint(QPainter::Antialiasing);
    p->setPen(Qt::NoPen);
    p->setBrush(QColor(255, 255, 255, 23));
    p->drawRoundedRect(r, r.height() / 2, r.height() / 2);
    p->restore();
}

// Un botón (g: su rectángulo)
inline void pintarBoton(QPainter *p, const QRectF &g, Boton tipo, bool encima, bool presionado, bool maximizada)
{
    static const QColor nova(0xFF, 0x6F, 0x6F);
    static const QColor night(0x17, 0x15, 0x19);
    const bool cerrar = tipo == Cerrar;
    const bool encendido = encima || presionado;
    p->save();
    p->setRenderHint(QPainter::Antialiasing);
    if (encendido) {
        p->setPen(Qt::NoPen);
        p->setBrush(cerrar ? nova : QColor(255, 255, 255, presionado ? 82 : 61));
        p->drawRoundedRect(g, g.height() / 2, g.height() / 2);
    }
    const QColor tinta = cerrar ? (encendido ? night : QColor(Qt::white)) : QColor(255, 255, 255, encendido ? 255 : 204);
    // Iconos (cabecera v1.1 § 0, 2026-12-03): Minimizar y Cerrar 18, Maximizar/Restaurar 17;
    // Compacto (botones de 22) 16 y 15. Trazo 2 sobre la rejilla de 24, como los SVG del prototipo.
    const bool compacto = g.height() < 24;
    const qreal lado = tipo == Maximizar ? (compacto ? 15 : 17) : (compacto ? 16 : 18);
    const qreal trazo = 2.0;
    p->translate(g.center().x() - lado / 2, g.center().y() - lado / 2);
    p->scale(lado / 24.0, lado / 24.0);
    QPen pluma(tinta, trazo);
    pluma.setCapStyle(Qt::RoundCap);
    pluma.setJoinStyle(Qt::RoundJoin);
    p->setPen(pluma);
    p->setBrush(Qt::NoBrush);
    switch (tipo) {
    case Minimizar:
        p->drawLine(QPointF(6.5, 12), QPointF(17.5, 12));
        break;
    case Maximizar:
        if (maximizada) {
            QPainterPath r;
            r.moveTo(9, 9);
            r.lineTo(9, 6.5);
            r.lineTo(17.5, 6.5);
            r.lineTo(17.5, 15);
            r.lineTo(15, 15);
            r.addRect(QRectF(6.5, 9, 8.5, 8.5));
            p->drawPath(r);
        } else {
            p->drawRoundedRect(QRectF(6, 6, 12, 12), 1.5, 1.5);
        }
        break;
    default:
        p->drawLine(QPointF(7, 7), QPointF(17, 17));
        p->drawLine(QPointF(17, 7), QPointF(7, 17));
        break;
    }
    p->restore();
}

} // namespace Borealis::Pildora
