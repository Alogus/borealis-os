// Borealis OS · Archivos · miniaturas (ver miniaturas.h)
#include "miniaturas.h"

#include <KFileItem>
#include <KIO/PreviewJob>

#include <QCoreApplication>
#include <QImage>
#include <QPixmap>
#include <QPointer>
#include <QUrl>

namespace {

class RespuestaMiniatura : public QQuickImageResponse
{
public:
    RespuestaMiniatura(const QString &ruta, const QSize &pedido)
    {
        const QSize lado = pedido.isValid() && !pedido.isEmpty() ? pedido.expandedTo(QSize(128, 128)) : QSize(256, 256);
        // Los trabajos de KIO viven en el hilo de la ventana
        QPointer<RespuestaMiniatura> yo(this);
        QMetaObject::invokeMethod(QCoreApplication::instance(), [yo, ruta, lado] {
            if (!yo)
                return;
            KFileItem item(QUrl::fromLocalFile(ruta));
            auto *trabajo = KIO::filePreview(KFileItemList{item}, lado);
            trabajo->setScaleType(KIO::PreviewJob::ScaledAndCached);
            trabajo->setIgnoreMaximumSize(false);
            yo->m_trabajo = trabajo;
            QObject::connect(trabajo, &KIO::PreviewJob::gotPreview, trabajo, [yo](const KFileItem &, const QPixmap &p) {
                if (yo)
                    yo->m_imagen = p.toImage();
            });
            QObject::connect(trabajo, &KJob::result, trabajo, [yo] {
                if (yo) {
                    yo->m_trabajo = nullptr;
                    Q_EMIT yo->finished();
                }
            });
        }, Qt::QueuedConnection);
    }

    QQuickTextureFactory *textureFactory() const override
    {
        return QQuickTextureFactory::textureFactoryForImage(m_imagen);
    }

    void cancel() override
    {
        QPointer<KIO::PreviewJob> t = m_trabajo;
        QMetaObject::invokeMethod(QCoreApplication::instance(), [t] {
            if (t)
                t->kill(KJob::EmitResult);   // así la respuesta termina (vacía)
        }, Qt::QueuedConnection);
    }

    QImage m_imagen;
    QPointer<KIO::PreviewJob> m_trabajo;
};

} // namespace

QQuickImageResponse *ProveedorMiniaturas::requestImageResponse(const QString &id, const QSize &pedido)
{
    return new RespuestaMiniatura(QUrl::fromPercentEncoding(id.toUtf8()), pedido);
}
