// Borealis OS · Archivos · miniaturas de fotos y videos (ficha os-archivos-velocidad § 2.4):
// solo para lo que se ve, en segundo plano y con la caché estándar de miniaturas del sistema
// (las hace el servicio de miniaturas de KDE). En QML: "image://miniatura/<ruta>".
#pragma once

#include <QQuickAsyncImageProvider>

class ProveedorMiniaturas : public QQuickAsyncImageProvider
{
public:
    QQuickImageResponse *requestImageResponse(const QString &id, const QSize &pedido) override;
};
