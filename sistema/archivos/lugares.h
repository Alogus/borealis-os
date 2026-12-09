// Borealis OS · Archivos · el panel izquierdo (ficha os-archivos § 1): tus carpetas, los discos
// (Este PC con su espacio libre y las memorias USB) y la Papelera con su número de elementos.
#pragma once

#include <QFileSystemWatcher>
#include <QObject>
#include <QTimer>
#include <QVariantList>

class Lugares : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString casa READ casa CONSTANT)
    Q_PROPERTY(QString papelera READ papelera CONSTANT)
    Q_PROPERTY(QVariantList carpetas READ carpetas CONSTANT)
    Q_PROPERTY(QVariantList discos READ discos NOTIFY discosChanged)
    Q_PROPERTY(int enPapelera READ enPapelera NOTIFY enPapeleraChanged)
    Q_PROPERTY(double libre READ libre NOTIFY discosChanged)
    Q_PROPERTY(double total READ total NOTIFY discosChanged)

public:
    explicit Lugares(QObject *padre = nullptr);

    QString casa() const;
    QString papelera() const { return m_papelera; }
    QVariantList carpetas() const { return m_carpetas; }
    QVariantList discos() const { return m_discos; }
    int enPapelera() const { return m_enPapelera; }
    double libre() const { return m_libre; }
    double total() const { return m_total; }

    // El nombre que se ve para una ruta (Inicio, Documentos, el nombre de la USB…)
    Q_INVOKABLE QString nombreDe(const QString &ruta) const;
    // La ruta en pastillas: [{nombre, ruta}] desde Inicio, Este PC o la USB
    Q_INVOKABLE QVariantList migas(const QString &ruta) const;
    // Espacio de un disco (para la barra de estado dentro de una USB)
    Q_INVOKABLE QVariantMap espacioDe(const QString &ruta) const;
    // Volver a mirar los discos ya (por ejemplo, tras cambiarle el nombre a uno)
    Q_INVOKABLE void releer() { leerDiscos(); }

Q_SIGNALS:
    void discosChanged();
    void enPapeleraChanged();

private:
    void leerDiscos();
    void contarPapelera();

    QString m_papelera;
    QVariantList m_carpetas;
    QVariantList m_discos;
    int m_enPapelera = 0;
    double m_libre = 0;
    double m_total = 0;
    QFileSystemWatcher m_vigia;
    QTimer m_espacio;
};
