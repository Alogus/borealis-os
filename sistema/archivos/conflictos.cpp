// Borealis OS · Archivos · conflictos al copiar o mover (ver conflictos.h)
#include "conflictos.h"

#include <KFileUtils>

#include <QDateTime>
#include <QFileInfo>
#include <QMimeDatabase>

void Preguntador::askUserRename(KJob *job, const QString &, const QUrl &src, const QUrl &dest, KIO::RenameDialog_Options options,
                                KIO::filesize_t sizeSrc, KIO::filesize_t sizeDest, const QDateTime &, const QDateTime &,
                                const QDateTime &mtimeSrc, const QDateTime &mtimeDest)
{
    // Carpeta sobre carpeta: se juntan (solo se pregunta por los archivos que choquen)
    if ((options & KIO::RenameDialog_DestIsDirectory) && (options & KIO::RenameDialog_SourceIsDirectory)) {
        Q_EMIT askUserRenameResult(KIO::Result_OverwriteAll, QUrl(), job);
        return;
    }
    // El archivo sobre sí mismo (pegar en la misma carpeta): una copia con otro nombre
    if (options & KIO::RenameDialog_OverwriteItself) {
        const QUrl carpeta = dest.adjusted(QUrl::RemoveFilename);
        QUrl nuevo = carpeta;
        nuevo.setPath(carpeta.path() + KFileUtils::suggestName(carpeta, dest.fileName()));
        Q_EMIT askUserRenameResult(KIO::Result_Rename, nuevo, job);
        return;
    }
    const QFileInfo destino(dest.toLocalFile());
    const auto lado = [](const QUrl &u, KIO::filesize_t tamano, const QDateTime &fecha) {
        // El icono del tipo de archivo (el mismo de la cuadrícula); la miniatura va encima si la hay
        static const QMimeDatabase tipos;
        const QMimeType t = tipos.mimeTypeForUrl(u);
        return QVariantMap{ { QStringLiteral("ruta"), u.isLocalFile() ? u.toLocalFile() : u.toString() },
                            { QStringLiteral("icono"), t.iconName() },
                            { QStringLiteral("iconoRespaldo"), t.genericIconName() },
                            { QStringLiteral("tamano"), double(tamano) },
                            { QStringLiteral("fecha"), fecha.isValid() ? double(fecha.toMSecsSinceEpoch()) : 0.0 } };
    };
    QVariantMap datos;
    datos.insert(QStringLiteral("nombre"), dest.fileName());
    datos.insert(QStringLiteral("carpetaRuta"), destino.absolutePath());
    datos.insert(QStringLiteral("origen"), lado(src, sizeSrc, mtimeSrc));
    datos.insert(QStringLiteral("existente"), lado(dest, sizeDest, mtimeDest));
    datos.insert(QStringLiteral("varios"), bool(options & KIO::RenameDialog_MultipleItems));
    datos.insert(QStringLiteral("destUrl"), dest);
    Q_EMIT pregunta(job, datos);
}

void Preguntador::askUserSkip(KJob *job, KIO::SkipDialog_Options, const QString &)
{
    Q_EMIT askUserSkipResult(KIO::Result_AutoSkip, job);
}

void Preguntador::askUserDelete(const QList<QUrl> &urls, DeletionType deletionType, ConfirmationType, QWidget *parent)
{
    // Archivos confirma antes, con su propia franja
    Q_EMIT askUserDeleteResult(true, urls, deletionType, parent);
}

void Preguntador::requestUserMessageBox(MessageDialogType, const QString &, const QString &, const QString &, const QString &,
                                        const QString &, const QString &, const QString &, const QString &, QWidget *)
{
    Q_EMIT messageBoxResult(2);   // "Cancelar": en archivos del propio equipo no debería pasar
}

void Preguntador::askIgnoreSslErrors(const QVariantMap &, QWidget *)
{
    Q_EMIT askIgnoreSslErrorsResult(0);
}
