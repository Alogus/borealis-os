// Borealis OS · Archivos como gestor de archivos predeterminado (ficha os-archivos § 10).
// "borealis-archivos --servicio" atiende org.freedesktop.FileManager1 en el bus de la sesión: lo que
// otras apps piden ("Mostrar en la carpeta" de Firefox, "Abrir la carpeta"…) se abre en Archivos.
// No muestra ventana: cada pedido abre una ventana de Archivos aparte y el servicio se va solo
// después de un minuto sin pedidos (el bus lo vuelve a arrancar cuando haga falta).
#pragma once

#include <QObject>
#include <QStringList>
#include <QTimer>

class ServicioArchivos : public QObject
{
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.freedesktop.FileManager1")

public:
    explicit ServicioArchivos(QObject *padre = nullptr);
    bool registrar();

public Q_SLOTS:
    Q_SCRIPTABLE void ShowFolders(const QStringList &uris, const QString &inicio);
    Q_SCRIPTABLE void ShowItems(const QStringList &uris, const QString &inicio);
    Q_SCRIPTABLE void ShowItemProperties(const QStringList &uris, const QString &inicio);

private:
    void abrir(const QStringList &uris);
    QTimer m_reposo;
};
