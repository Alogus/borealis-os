// Borealis OS · Archivos · lo que se hace con los archivos (ficha os-archivos § 3): copiar, cortar,
// pegar, mover a la Papelera, eliminar para siempre, restaurar, carpeta nueva, cambiar nombre y
// soltar lo arrastrado. Todo con KIO, sin trabar la ventana. Papelera estándar de freedesktop
// (la misma que usa el resto del sistema).
#pragma once

#include <QDBusMessage>
#include <QObject>

#include <functional>
#include <QHash>
#include <QPair>
#include <QPointer>
#include <QVariantMap>
#include <QStringList>
#include <QUrl>

class KJob;
class KJobTrackerInterface;
class Preguntador;

class Acciones : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool hayParaPegar READ hayParaPegar NOTIFY portapapelesChanged)
    Q_PROPERTY(QStringList cortados READ cortados NOTIFY portapapelesChanged)
    Q_PROPERTY(bool trabajando READ trabajando NOTIFY trabajoChanged)
    Q_PROPERTY(QString textoTrabajo READ textoTrabajo NOTIFY trabajoChanged)
    // La carpeta que se ve ahora (para saber si una copia instantánea necesita aviso en Aura)
    Q_PROPERTY(QString carpetaVista MEMBER m_carpetaVista)
    // Conflicto que espera respuesta (vacío si no hay): { nombre, carpeta, origen, existente, varios }
    Q_PROPERTY(QVariantMap conflicto READ conflicto NOTIFY conflictoChanged)
    // El disco al que se le está cambiando el nombre (tres puntos mientras tanto)
    Q_PROPERTY(QString nombrando READ nombrando NOTIFY nombrandoChanged)

public:
    explicit Acciones(const QString &papelera, QObject *padre = nullptr);

    bool hayParaPegar() const { return m_hayParaPegar; }
    QStringList cortados() const { return m_cortados; }
    bool trabajando() const { return m_trabajos > 0; }
    QString textoTrabajo() const { return m_texto; }

    Q_INVOKABLE void copiar(const QStringList &rutas);
    Q_INVOKABLE void cortar(const QStringList &rutas);
    Q_INVOKABLE void pegar(const QString &destino);
    Q_INVOKABLE void moverAPapelera(const QStringList &rutas);
    Q_INVOKABLE void eliminar(const QStringList &rutas);
    Q_INVOKABLE void vaciarPapelera();
    Q_INVOKABLE void restaurar(const QStringList &rutas);
    // Devuelve el nombre que tomó ("Carpeta nueva", "Carpeta nueva 2"…) o "" si no se pudo
    Q_INVOKABLE QString carpetaNueva(const QString &destino);
    // Devuelve "" si salió bien o el motivo en palabras simples
    Q_INVOKABLE QString cambiarNombre(const QString &ruta, const QString &nuevo);
    // Lo que se soltó en "destino": a otra carpeta del mismo disco, mueve; a otro disco, copia.
    // "copiar" = se soltó con "Ctrl" (siempre copia). A la Papelera: la manda allá.
    Q_INVOKABLE void soltar(const QStringList &urls, const QString &destino, bool copiar);
    // Igual, pero diciendo qué hacer: "copiar" (Ctrl), "mover" (Shift) o "" (según el disco)
    Q_INVOKABLE void soltarComo(const QStringList &urls, const QString &destino, const QString &modo);
    // Aura: "Retiraste «USB» sin expulsarla…" (lo avisa Lugares cuando un disco desaparece de golpe)
    void avisarRetirado(const QString &nombre);
    // Aura: aviso de permisos (el candado sobre el icono de Archivos) o uno normal
    Q_INVOKABLE void avisar(const QString &titulo, const QString &texto, bool permiso = false);
    // Clic derecho › "Usar como fondo del escritorio" (os-fondo-propio § 2): copia la imagen a tus
    // imágenes, la pone en modo Llenar y avisa en Aura con Deshacer y Ajustar
    Q_INVOKABLE void usarComoFondo(const QString &ruta);
    // Cuántos elementos visibles hay dentro de una carpeta (para Detalles; hasta 100.000)
    Q_INVOKABLE int contar(const QString &ruta) const;
    // ¿Estas rutas están en el mismo disco que "destino"?
    Q_INVOKABLE bool mismoDisco(const QString &a, const QString &b) const;
    // Para arrastrar: la lista de direcciones (text/uri-list) de estas rutas
    Q_INVOKABLE QString urisDe(const QStringList &rutas) const;
    // Dirección file:// bien escrita (nombres con #, ?, espacios…)
    Q_INVOKABLE QString urlDe(const QString &ruta) const;
    // Expulsar una memoria USB: desmontar y apagar (udisks, sin pedir contraseña).
    // Dice en la barra de estado si ya se puede sacar o si algo la está usando.
    Q_INVOKABLE void expulsar(const QString &ruta, const QString &nombre);
    QVariantMap conflicto() const;
    // Respuesta a la ventanita: "reemplazar", "ambos", "saltar" o "cancelar"; todos = "Hacer lo mismo…"
    Q_INVOKABLE void responder(const QString &que, bool todos);
    // "Ctrl" + "Z": deshace lo último (mover, cambiar nombre, Papelera, carpeta nueva o pegar)
    Q_INVOKABLE void deshacer();
    // Cambiar el nombre real de un disco (su etiqueta). "" = vuelve a "Memoria USB"
    Q_INVOKABLE void nombrarDisco(const QString &ruta, const QString &nombre);
    QString nombrando() const { return m_nombrando; }

Q_SIGNALS:
    void portapapelesChanged();
    void trabajoChanged();
    // Algo para decir en la barra de estado (errores o confirmaciones cortas)
    void aviso(const QString &texto);
    // Algo cambió en estas carpetas (para mirarlas ya, sin esperar al vigía)
    void cambio();
    void conflictoChanged();
    void nombrandoChanged();
    // El disco cambió de nombre; si hubo que montarlo de nuevo, su ruta también (Archivos la sigue)
    void discoNombrado(const QString &ruta, const QString &nuevaRuta);

private Q_SLOTS:
    void accionEnAura(uint id, const QString &accion);

private:
    struct Paso {
        enum Tipo { Mover, Copia, Papelera, Carpeta } tipo = Mover;
        // Mover: (dónde quedó, dónde estaba) · Copia: (la copia, —) · Papelera: (en la Papelera, —) · Carpeta: (la carpeta, —)
        QList<QPair<QString, QString>> pares;
        quint64 n = 0;
    };
    quint64 anotar(Paso paso);
    void deshacerSerie(quint64 n);
    void deshacerPaso(const Paso &p);
    void avisarConDeshacer(const QString &titulo, quint64 serie, const QString &carpeta);
    void pedirUDisks(const QDBusMessage &m, std::function<void(const QDBusMessage &)> listo);
    void leerPortapapeles();
    // destino + esCopia: copias y movimientos (aviso al cancelar y "Copiado en «…»" si no está a la vista)
    void seguir(KJob *trabajo, const QString &texto, const QString &listo = QString(),
                const QString &destino = QString(), bool esCopia = true);
    void ponerEnPortapapeles(const QStringList &rutas, bool cortar);
    static QString cuantos(int n);
    // Un aviso en Aura (servicio estándar de avisos; Aura los muestra)
    static void avisarEnAura(const QString &titulo, const QString &texto, bool problema = false);
    // Copiar o mover con las revisiones de antes de empezar (permiso, espacio, FAT32) y luego lanzar
    void empezar(const QList<QUrl> &urls, const QString &destino, bool esCopia);
    void lanzar(const QList<QUrl> &urls, const QString &destino, bool esCopia);

    QString m_papelera;
    bool m_hayParaPegar = false;
    QStringList m_cortados;
    int m_trabajos = 0;
    QString m_texto;
    QString m_carpetaVista;
    struct Pregunta {
        QPointer<KJob> trabajo;
        QPointer<Preguntador> quien;
        QVariantMap datos;
    };
    QList<Pregunta> m_preguntas;
    QList<Paso> m_pasos;
    quint64 m_serie = 0;
    bool m_escuchaAura = false;
    QString m_nombrando;
    QHash<uint, QPair<quint64, QString>> m_avisosAura;   // aviso de Aura → (paso, carpeta)
    QHash<uint, QPair<QString, QString>> m_avisosFondo;  // aviso de Aura → (fondo anterior, copia)
    void escucharAura();
    KJobTrackerInterface *m_rastreador = nullptr;   // lleva el avance de las copias a Aura
};
