// Borealis OS · Archivos · conflictos al copiar o mover (entrega 3 § 3.2).
// KIO le pregunta a esta pieza qué hacer cuando ya existe un archivo con ese nombre; ella pasa la
// pregunta a Archivos (ventanita "«foto.jpg» ya existe en «Imágenes»") y devuelve la respuesta.
//  - Carpeta sobre carpeta con el mismo nombre: se juntan sin preguntar.
//  - Pegar en la misma carpeta (el archivo sobre sí mismo): "foto (1).jpg", sin preguntar.
//  - Otros problemas de un archivo (sin permiso…): se salta ese y el resto sigue.
#pragma once

#include <KIO/AskUserActionInterface>

#include <QDateTime>
#include <QVariantMap>

class Preguntador : public KIO::AskUserActionInterface
{
    Q_OBJECT
public:
    explicit Preguntador(QObject *padre = nullptr)
        : KIO::AskUserActionInterface(padre)
    {
    }

    void askUserRename(KJob *job, const QString &title, const QUrl &src, const QUrl &dest, KIO::RenameDialog_Options options,
                       KIO::filesize_t sizeSrc, KIO::filesize_t sizeDest, const QDateTime &ctimeSrc, const QDateTime &ctimeDest,
                       const QDateTime &mtimeSrc, const QDateTime &mtimeDest) override;
    void askUserSkip(KJob *job, KIO::SkipDialog_Options options, const QString &errorText) override;
    void askUserDelete(const QList<QUrl> &urls, DeletionType deletionType, ConfirmationType confirmationType,
                       QWidget *parent) override;
    void requestUserMessageBox(MessageDialogType type, const QString &text, const QString &title,
                               const QString &primaryActionText, const QString &secondatyActionText,
                               const QString &primaryActionIconName, const QString &secondatyActionIconName,
                               const QString &dontAskAgainName, const QString &details, QWidget *parent) override;
    void askIgnoreSslErrors(const QVariantMap &sslErrorData, QWidget *parent) override;

Q_SIGNALS:
    // Para Archivos: { nombre, destino, origen: {ruta, tamano, fecha}, existente: {…}, varios }
    void pregunta(KJob *trabajo, const QVariantMap &datos);
};
