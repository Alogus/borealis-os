/*
 * Borealis OS · la píldora de controles para la cabecera de nuestras apps (QML: Borealis.Comun 1.0 › Pildora).
 * Dibuja con el MISMO código que el marco del sistema (pildora.h), con QPainter a la escala de la
 * pantalla: nítida a 100, 125 y 150 %. La app solo responde a minimizar / maximizar / cerrar.
 * Registro (main.cpp): qmlRegisterType<Borealis::PildoraQml>("Borealis.Comun", 1, 0, "Pildora");
 */
#pragma once

#include "pildora.h"

#include <QHoverEvent>
#include <QMouseEvent>
#include <QQuickPaintedItem>
#include <QTimer>

namespace Borealis
{

class PildoraQml : public QQuickPaintedItem
{
    Q_OBJECT
    Q_PROPERTY(bool maximizada READ maximizada WRITE ponerMaximizada NOTIFY maximizadaChanged)
    Q_PROPERTY(bool compacto READ compacto CONSTANT)
    Q_PROPERTY(qreal altoBarra READ altoBarra CONSTANT)

public:
    explicit PildoraQml(QQuickItem *padre = nullptr)
        : QQuickPaintedItem(padre)
        , m_compacto(Pildora::leerCompacto())
    {
        setAntialiasing(true);
        setAcceptHoverEvents(true);
        setAcceptedMouseButtons(Qt::LeftButton);
        const Pildora::Medidas md = Pildora::medidas(m_compacto);
        setImplicitWidth(Pildora::anchoPara(3, m_compacto));
        setImplicitHeight(md.pastilla);
        m_espera.setSingleShot(true);
        m_espera.setInterval(350);
        connect(&m_espera, &QTimer::timeout, this, [this] {
            if (m_encima < 0)
                return;
            const QRectF g = rectDe(m_encima);
            Q_EMIT etiqueta(Pildora::etiqueta(Pildora::Boton(m_encima), m_maximizada), g.center().x(), g.bottom());
        });
    }

    bool maximizada() const { return m_maximizada; }
    void ponerMaximizada(bool m)
    {
        if (m == m_maximizada)
            return;
        m_maximizada = m;
        Q_EMIT maximizadaChanged();
        update();
    }
    bool compacto() const { return m_compacto; }
    qreal altoBarra() const { return Pildora::medidas(m_compacto).barra; }

    void paint(QPainter *p) override
    {
        Pildora::pintarFondo(p, QRectF(0, 0, width(), height()));
        for (int i = 0; i < 3; ++i)
            Pildora::pintarBoton(p, rectDe(i), Pildora::Boton(i), m_encima == i, m_presionado == i, m_maximizada);
    }

Q_SIGNALS:
    void maximizadaChanged();
    void minimizar();
    void alternarMaximizar();
    void cerrar();
    void etiqueta(const QString &texto, qreal centroX, qreal abajo);
    void sinEtiqueta();

protected:
    void hoverEnterEvent(QHoverEvent *e) override { mirar(e->position()); }
    void hoverMoveEvent(QHoverEvent *e) override { mirar(e->position()); }
    void hoverLeaveEvent(QHoverEvent *) override { mirar(QPointF(-1, -1)); }
    void mousePressEvent(QMouseEvent *e) override
    {
        m_espera.stop();
        Q_EMIT sinEtiqueta();
        m_presionado = botonEn(e->position());
        e->setAccepted(m_presionado >= 0);
        update();
    }
    void mouseReleaseEvent(QMouseEvent *e) override
    {
        const int b = m_presionado;
        m_presionado = -1;
        update();
        if (b < 0 || botonEn(e->position()) != b)
            return;
        if (b == Pildora::Minimizar)
            Q_EMIT minimizar();
        else if (b == Pildora::Maximizar)
            Q_EMIT alternarMaximizar();
        else
            Q_EMIT cerrar();
    }

private:
    QRectF rectDe(int i) const
    {
        const Pildora::Medidas md = Pildora::medidas(m_compacto);
        return QRectF(3 + i * md.ancho, (height() - md.boton) / 2, md.ancho, md.boton);
    }
    int botonEn(const QPointF &p) const
    {
        for (int i = 0; i < 3; ++i)
            if (rectDe(i).contains(p))
                return i;
        return -1;
    }
    void mirar(const QPointF &p)
    {
        const int b = botonEn(p);
        if (b == m_encima)
            return;
        m_encima = b;
        Q_EMIT sinEtiqueta();
        if (b >= 0)
            m_espera.start();
        else
            m_espera.stop();
        update();
    }

    bool m_compacto = false;
    bool m_maximizada = false;
    int m_encima = -1;
    int m_presionado = -1;
    QTimer m_espera;
};

} // namespace Borealis
