/*
 * Borealis OS · la píldora de controles para la cabecera de nuestras apps (QML: Borealis.Comun 1.0 › Pildora).
 * Dibuja con el MISMO código que el marco del sistema (pildora.h), con QPainter, en una imagen del
 * tamaño EXACTO en píxeles de la pantalla y puesta sobre la rejilla de píxeles (sin suavizado al
 * colocarla): nítida a 100, 125 y 150 %, como la del marco. La app solo responde a minimizar /
 * maximizar / cerrar.
 * Registro (main.cpp): qmlRegisterType<Borealis::PildoraQml>("Borealis.Comun", 1, 0, "Pildora");
 */
#pragma once

#include "pildora.h"

#include <QHoverEvent>
#include <QImage>
#include <QMouseEvent>
#include <QQuickItem>
#include <QQuickWindow>
#include <QSGSimpleTextureNode>
#include <QSGTexture>
#include <QTimer>

#include <cmath>

namespace Borealis
{

class PildoraQml : public QQuickItem
{
    Q_OBJECT
    Q_PROPERTY(bool maximizada READ maximizada WRITE ponerMaximizada NOTIFY maximizadaChanged)
    Q_PROPERTY(bool compacto READ compacto CONSTANT)
    Q_PROPERTY(qreal altoBarra READ altoBarra CONSTANT)
    // Ventanitas (por ejemplo "Elegir otra app…" de Archivos): la píldora lleva solo cerrar
    Q_PROPERTY(bool soloCerrar READ soloCerrar WRITE ponerSoloCerrar NOTIFY soloCerrarChanged)

public:
    explicit PildoraQml(QQuickItem *padre = nullptr)
        : QQuickItem(padre)
        , m_compacto(Pildora::leerCompacto())
    {
        setFlag(ItemHasContents, true);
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
            Q_EMIT etiqueta(Pildora::etiqueta(Pildora::Boton(logico(m_encima)), m_maximizada), g.center().x(), g.bottom());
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
    bool soloCerrar() const { return m_soloCerrar; }
    void ponerSoloCerrar(bool s)
    {
        if (s == m_soloCerrar)
            return;
        m_soloCerrar = s;
        setImplicitWidth(Pildora::anchoPara(botones(), m_compacto));
        Q_EMIT soloCerrarChanged();
        update();
    }
    bool compacto() const { return m_compacto; }
    qreal altoBarra() const { return Pildora::medidas(m_compacto).barra; }

    QSGNode *updatePaintNode(QSGNode *viejo, UpdatePaintNodeData *) override
    {
        auto *nodo = static_cast<QSGSimpleTextureNode *>(viejo);
        if (!window() || width() <= 0 || height() <= 0) {
            delete nodo;
            return nullptr;
        }
        const qreal dpr = window()->effectiveDevicePixelRatio();
        // Dónde cae la píldora en píxeles de la pantalla: se corre hasta el píxel entero más cercano
        const QPointF enEscena = mapToScene(QPointF(0, 0));
        const QPointF fisico(enEscena.x() * dpr, enEscena.y() * dpr);
        const QPointF corrido(std::round(fisico.x()) - fisico.x(), std::round(fisico.y()) - fisico.y());
        const QSize lado(int(std::ceil(width() * dpr)), int(std::ceil(height() * dpr)));

        QImage img(lado, QImage::Format_ARGB32_Premultiplied);
        img.fill(Qt::transparent);
        {
            QPainter p(&img);
            p.scale(dpr, dpr);
            Pildora::pintarFondo(&p, QRectF(0, 0, width(), height()));
            for (int i = 0; i < botones(); ++i)
                Pildora::pintarBoton(&p, rectDe(i), Pildora::Boton(logico(i)), m_encima == i, m_presionado == i, m_maximizada);
        }
        if (!nodo) {
            nodo = new QSGSimpleTextureNode;
            nodo->setOwnsTexture(true);
        }
        nodo->setTexture(window()->createTextureFromImage(img));
        nodo->setFiltering(QSGTexture::Nearest);       // 1 píxel de la imagen = 1 píxel de la pantalla
        nodo->setRect(QRectF(corrido.x() / dpr, corrido.y() / dpr, lado.width() / dpr, lado.height() / dpr));
        return nodo;
    }

protected:
    void geometryChange(const QRectF &nueva, const QRectF &vieja) override
    {
        QQuickItem::geometryChange(nueva, vieja);
        update();
    }
    void itemChange(ItemChange c, const ItemChangeData &d) override
    {
        QQuickItem::itemChange(c, d);
        if (c == ItemDevicePixelRatioHasChanged || c == ItemSceneChange)
            update();
    }

Q_SIGNALS:
    void maximizadaChanged();
    void soloCerrarChanged();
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
        const int i = m_presionado;
        m_presionado = -1;
        update();
        if (i < 0 || botonEn(e->position()) != i)
            return;
        const int b = logico(i);
        if (b == Pildora::Minimizar)
            Q_EMIT minimizar();
        else if (b == Pildora::Maximizar)
            Q_EMIT alternarMaximizar();
        else
            Q_EMIT cerrar();
    }

private:
    int botones() const { return m_soloCerrar ? 1 : 3; }
    // Lugar en la píldora → qué botón es (con solo cerrar, el único es Cerrar)
    int logico(int i) const { return m_soloCerrar ? int(Pildora::Cerrar) : i; }
    QRectF rectDe(int i) const
    {
        const Pildora::Medidas md = Pildora::medidas(m_compacto);
        return QRectF(3 + i * md.ancho, (height() - md.boton) / 2, md.ancho, md.boton);
    }
    int botonEn(const QPointF &p) const
    {
        for (int i = 0; i < botones(); ++i)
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
    bool m_soloCerrar = false;
    bool m_maximizada = false;
    int m_encima = -1;
    int m_presionado = -1;
    QTimer m_espera;
};

} // namespace Borealis
