// Borealis OS · Archivos · lo que hay en la carpeta abierta (fichas os-archivos § 2 y
// os-archivos-velocidad § 3 y § 4). Solo existe lo que se ve: la cuadrícula y la lista de QML
// piden las filas visibles a este modelo.
#pragma once

#include "lector.h"

#include <QAbstractListModel>
#include <QElapsedTimer>
#include <QFileSystemWatcher>
#include <QHash>
#include <QSet>
#include <QTimer>
#include <QVariantMap>

#include <list>

class ModeloCarpeta : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(QString ruta READ ruta NOTIFY rutaChanged)
    Q_PROPERTY(bool cargando READ cargando NOTIFY estadoChanged)      // pasados 300 ms: "Cargando… n"
    Q_PROPERTY(bool listo READ listo NOTIFY estadoChanged)            // terminó de leer
    Q_PROPERTY(bool lenta READ lenta NOTIFY estadoChanged)            // 10 s sin terminar
    Q_PROPERTY(bool ordenando READ ordenando NOTIFY estadoChanged)    // esperando tamaños o fechas para ordenar
    Q_PROPERTY(bool existe READ existe NOTIFY estadoChanged)          // se pudo abrir
    Q_PROPERTY(int contados READ contados NOTIFY contadosChanged)
    Q_PROPERTY(int total READ total NOTIFY totalChanged)
    Q_PROPERTY(QString orden READ orden WRITE setOrden NOTIFY ordenChanged)
    Q_PROPERTY(bool ascendente READ ascendente WRITE setAscendente NOTIFY ordenChanged)
    Q_PROPERTY(QString filtro READ filtro WRITE setFiltro NOTIFY filtroChanged)
    Q_PROPERTY(int elegidos READ elegidos NOTIFY eleccionChanged)       // cuántos hay elegidos

public:
    enum Rol {
        Nombre = Qt::UserRole + 1,
        Ruta,
        Carpeta,
        Icono,
        IconoRespaldo,
        Tipo,
        Tamano,
        Cambiado,
        Creado,
        Vacia,
        Miniatura,
        Nuevo,
        TieneDetalles,
        Elegido,
        Restringido,
    };

    explicit ModeloCarpeta(QObject *padre = nullptr);
    ~ModeloCarpeta() override;

    int rowCount(const QModelIndex &padre = QModelIndex()) const override;
    QVariant data(const QModelIndex &indice, int rol) const override;
    QHash<int, QByteArray> roleNames() const override;

    QString ruta() const { return m_ruta; }
    bool cargando() const { return m_cargando; }
    bool listo() const { return m_listo; }
    bool lenta() const { return m_lenta; }
    bool ordenando() const { return m_ordenando; }
    bool existe() const { return m_existe; }
    int contados() const { return m_contados; }
    int total() const { return int(m_vista.size()); }
    QString orden() const { return m_orden; }
    bool ascendente() const { return m_ascendente; }
    QString filtro() const { return m_filtro; }
    int elegidos() const { return int(m_elegidos.size()); }
    void setOrden(const QString &o);
    void setAscendente(bool a);
    void setFiltro(const QString &f);

    // "equipo" = Este PC (los discos)
    Q_INVOKABLE void abrir(const QString &ruta);
    Q_INVOKABLE void recargar();
    Q_INVOKABLE void seguirEsperando();
    Q_INVOKABLE void cancelar();
    // La ventana dice qué filas se ven: sus detalles se leen primero
    Q_INVOKABLE void visibles(int primera, int ultima);
    Q_INVOKABLE QString rutaDe(int fila) const;
    Q_INVOKABLE int filaDe(const QString &nombre) const;
    // Escribir para saltar a un nombre: la primera fila que empieza así (desde "desde", y da la vuelta)
    Q_INVOKABLE int buscarPrefijo(const QString &texto, int desde) const;

    // --- Elegir (ficha § 3) ---
    // modo: 0 = solo esta · 1 = sumar o quitar ("Ctrl") · 2 = rango desde el ancla ("Shift")
    //       · 3 = sumar un rango ("Ctrl" + "Shift")
    Q_INVOKABLE void elegir(int fila, int modo);
    Q_INVOKABLE void elegirTodo();
    Q_INVOKABLE void elegirNada();
    // El recuadro: estas filas (sumadas a las que había si "base" es true)
    Q_INVOKABLE void elegirFilas(const QList<int> &filas, bool base);
    Q_INVOKABLE void guardarBase();            // al empezar el recuadro con "Ctrl"
    Q_INVOKABLE QStringList rutasElegidas() const;
    Q_INVOKABLE int primeraElegida() const;
    Q_INVOKABLE bool estaElegida(int fila) const;
    Q_INVOKABLE QVariantMap info(int fila) const;
    // Cuando aparezca este nombre (carpeta nueva, cambio de nombre): elegirlo; "nombrar" = abrir
    // el campo para escribir el nombre (señal paraNombrar)
    Q_INVOKABLE void elegirAlLlegar(const QString &nombre, bool nombrar);
    // Mirar la carpeta ya (después de crear o renombrar algo, sin esperar al vigía)
    Q_INVOKABLE void refrescar();

    // Del lector (en el hilo de la ventana)
    void recibirLote(int gen, Entradas lote);
    void recibirFin(int gen, int modo, Entradas ordenadas, qint64 marca, bool ok);
    void recibirDetalles(int gen, std::vector<Detalle> detalles, bool fin);

Q_SIGNALS:
    void rutaChanged();
    void estadoChanged();
    void contadosChanged();
    void totalChanged();
    void ordenChanged();
    void filtroChanged();
    // Terminó de leer. "tarde" = ya se veían cosas (se reordena una vez, con fundido)
    void ordenado(bool tarde);
    // Llegaron elementos nuevos mientras mirabas (en estas filas)
    void llegaron(int primera, int cantidad);
    void eleccionChanged();
    void paraNombrar(int fila);
    void irAFila(int fila);

private:
    struct InfoTipo {
        QString icono;
        QString respaldo;
        QString tipo;
        bool miniatura = false;
    };
    struct Guardada {
        QString ruta;
        Entradas entradas;
        qint64 marca = 0;
    };

    const InfoTipo &infoDe(const Entrada &e) const;
    QString iconoCarpeta(const Entrada &e) const;
    bool necesitaDetalles() const;
    void ordenarTodo();
    void rehacerVista();
    void empezarDetalles();
    void guardarEnMemoria();
    void aplicarCambios(Entradas nuevas, qint64 marca);
    void leerEquipo();
    void setEstado(bool cargando, bool listo, bool lenta);
    bool menor(const Entrada &a, const Entrada &b) const;
    void avisarEleccion();
    void limpiarEleccion();
    void revisarPorElegir();

    QString m_ruta;
    bool m_cargando = false;
    bool m_listo = true;
    bool m_lenta = false;
    bool m_ordenando = false;
    bool m_existe = true;
    bool m_agregando = false;       // pasados 300 ms: lo que llega se suma al final
    bool m_detallesListos = false;
    int m_contados = 0;
    int m_sigId = 0;
    bool m_refrescando = false;
    bool m_refrescoPendiente = false;
    qint64 m_marca = 0;
    QString m_orden = QStringLiteral("nombre");
    bool m_ascendente = true;
    QString m_filtro;

    Entradas m_todas;               // todo lo leído (en el orden actual)
    std::vector<int> m_vista;       // las filas que se ven (con el filtro de "Buscar aquí")
    QHash<int, int> m_posDe;        // id → posición en m_todas
    Entradas m_pendiente;           // lo que llegó antes de los 300 ms (se pinta una sola vez)

    std::shared_ptr<std::atomic<int>> m_generacion;
    std::shared_ptr<std::atomic<int>> m_genDetalles;
    std::shared_ptr<Prioridad> m_prioridad;
    std::vector<int> m_posPedido;   // posición en m_todas → posición en la lista de detalles pedidos
    int m_gen = 0;

    QTimer m_t300;
    QTimer m_t10s;
    QTimer m_avisoDatos;            // junta los avisos de detalles nuevos
    QTimer m_esperaCambio;          // la carpeta cambió: se vuelve a leer en silencio
    QTimer m_apagarNuevos;
    QFileSystemWatcher m_vigia;
    bool m_cambiosDatos = false;

    std::list<Guardada> m_memoria;  // las últimas carpetas (para "Atrás" instantáneo)
    mutable QHash<QString, InfoTipo> m_tipos;
    QHash<QString, QString> m_carpetasEspeciales;
    QString m_rutaPapelera;

    QSet<int> m_elegidos;           // ids
    QSet<int> m_base;               // lo elegido antes de empezar el recuadro
    int m_ancla = -1;               // id desde donde cuenta "Shift"
    QString m_porElegir;
    bool m_porNombrar = false;
};
