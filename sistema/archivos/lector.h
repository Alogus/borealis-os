// Borealis OS · Archivos · el lector de carpetas (ficha os-archivos-velocidad § 2).
// Lee la carpeta fuera de la ventana y por tandas; primero lo mínimo (nombre y si es carpeta) y
// después, aparte, tamaño, fechas y si una carpeta está vacía (primero lo que se ve).
// Las carpetas del propio disco se leen directo, sin KIO.
#pragma once

#include <QCollatorSortKey>
#include <QObject>
#include <QString>

#include <atomic>
#include <memory>
#include <optional>
#include <vector>

struct Entrada {
    int id = 0;
    QString nombre;
    QString extension;          // en minúsculas, sin el punto
    QString destino;            // solo en Este PC: a dónde lleva (un disco)
    QString iconoFijo;          // solo en Este PC: el icono del disco
    bool carpeta = false;
    bool nuevo = false;         // llegó mientras mirabas (tinte que se apaga)
    bool detalles = false;      // ya se leyeron tamaño y fechas
    qint8 vacia = -1;           // carpetas: -1 sin saber, 0 con cosas, 1 vacía
    bool restringido = false;   // la cuenta no puede abrirlo (sin lectura; en carpetas, sin entrar)
    qint64 tamano = -1;
    qint64 cambiado = 0;        // milisegundos desde 1970
    qint64 creado = 0;
    std::optional<QCollatorSortKey> clave;   // para ordenar por nombre como lo haría una persona
};

using Entradas = std::vector<Entrada>;

// Resultado de detalles de una entrada
struct Detalle {
    int id = 0;
    qint64 tamano = -1;
    qint64 cambiado = 0;
    qint64 creado = 0;
    qint8 vacia = -1;
    bool restringido = false;
};

// Qué pide la ventana que se lea primero (las filas que se ven)
struct Prioridad {
    std::atomic<int> desde{0};
};

class Lector : public QObject
{
    Q_OBJECT
public:
    // modo: 0 = carpeta nueva (se pinta), 1 = en silencio (para comparar y sumar lo nuevo)
    static void listar(QObject *destino, std::shared_ptr<std::atomic<int>> generacion, int gen,
                       const QString &ruta, int modo, int primerId);
    static void detallar(QObject *destino, std::shared_ptr<std::atomic<int>> generacion, int gen,
                         const QString &ruta, std::vector<std::pair<int, QString>> pedidos,
                         std::vector<bool> sonCarpetas, std::shared_ptr<Prioridad> prioridad);
    static void ordenarPorNombre(Entradas &e, bool ascendente);
    // Modo administradora (avisos y permisos § 5): "admin:/…" se lee con KIO (kio-admin pide la
    // contraseña con "Confirma que eres tú"); llega con los detalles ya puestos
    static void listarKio(QObject *destino, int gen, const QString &ruta, int modo, int primerId);
    static bool esKio(const QString &ruta) { return ruta.startsWith(QLatin1String("admin:")); }
};
