/*
 * Borealis OS · Archivos (fichas os-archivos v1 y os-archivos-velocidad). Arranque de la app.
 * La interfaz vive en /usr/share/borealis/archivos/main.qml; aquí está lo que QML no puede hacer
 * rápido: leer carpetas (modelo.cpp + lector.cpp), los discos (lugares.cpp) y las miniaturas.
 * Uso: borealis-archivos [carpeta | file:///… | trash:/ | equipo] [--medir]
 * --medir: abre la carpeta, escribe cuánto tardó en pintarse completa y se cierra
 *          (lo usa herramientas/medir-archivos.sh).
 */
#include "acciones.h"
#include "lugares.h"
#include "miniaturas.h"
#include "modelo.h"
#include "pildora_qml.h"
#include "prueba.h"
#include "ventana_qml.h"

#include <KConfig>
#include <KConfigGroup>
#include <KIO/OpenUrlJob>
#include <KWindowEffects>

#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QDateTime>
#include <QDir>
#include <QFileInfo>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QThread>
#include <QThreadPool>
#include <QTimer>
#include <QUrl>

#include <cstdio>
#include <time.h>

namespace {
qint64 ahoraNs()
{
    timespec t;
    clock_gettime(CLOCK_REALTIME, &t);
    return qint64(t.tv_sec) * 1000000000 + t.tv_nsec;
}
} // namespace

class Sistema : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString rutaInicial READ rutaInicial CONSTANT)
    Q_PROPERTY(bool medir READ medir CONSTANT)
    Q_PROPERTY(bool hayDesenfoque READ hayDesenfoque NOTIFY hayDesenfoqueChanged)

public:
    Sistema(const QString &ruta, bool medir, QObject *padre = nullptr)
        : QObject(padre)
        , m_ruta(ruta)
        , m_medir(medir)
        , m_desenfoque(KWindowEffects::isEffectAvailable(KWindowEffects::BlurBehind))
    {
        preguntarDesenfoque();
        QTimer::singleShot(2000, this, &Sistema::preguntarDesenfoque);
    }

    QString rutaInicial() const { return m_ruta; }
    bool medir() const { return m_medir; }
    bool hayDesenfoque() const { return m_desenfoque; }

    // Igual que Ajustes: se le pregunta a KWin si el desenfoque está cargado
    void preguntarDesenfoque()
    {
        QDBusMessage m = QDBusMessage::createMethodCall(QStringLiteral("org.kde.KWin"), QStringLiteral("/Effects"),
                                                        QStringLiteral("org.kde.kwin.Effects"), QStringLiteral("isEffectLoaded"));
        m << QStringLiteral("blur");
        auto *mirar = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(m), this);
        connect(mirar, &QDBusPendingCallWatcher::finished, this, [this](QDBusPendingCallWatcher *c) {
            QDBusPendingReply<bool> r = *c;
            c->deleteLater();
            if (!r.isError() && r.value() != m_desenfoque) {
                m_desenfoque = r.value();
                Q_EMIT hayDesenfoqueChanged();
            }
        });
    }

    Q_INVOKABLE QString leer(const QString &grupo, const QString &clave, const QString &porDefecto = QString()) const
    {
        KConfig c(QStringLiteral("borealis-archivosrc"));
        return c.group(grupo).readEntry(clave, porDefecto);
    }
    Q_INVOKABLE void escribir(const QString &grupo, const QString &clave, const QString &valor)
    {
        KConfig c(QStringLiteral("borealis-archivosrc"));
        c.group(grupo).writeEntry(clave, valor);
        c.sync();
    }

    // Abrir un archivo con su app predeterminada (ficha § 3)
    Q_INVOKABLE void abrir(const QString &ruta)
    {
        auto *trabajo = new KIO::OpenUrlJob(QUrl::fromLocalFile(ruta));
        trabajo->setRunExecutables(false);     // un programa no se corre con doble clic
        trabajo->start();
    }

    Q_INVOKABLE bool esCarpeta(const QString &ruta) const
    {
        return QFileInfo(ruta).isDir();
    }

    // --- Medición (herramientas/medir-archivos.sh) ---------------------------------------------
    Q_INVOKABLE void primerCuadro()
    {
        if (!m_medir || m_primerCuadro)
            return;
        m_primerCuadro = true;
        std::printf("{\"primer_cuadro_ns\": %lld}\n", static_cast<long long>(ahoraNs()));
        std::fflush(stdout);
    }
    Q_INVOKABLE void empiezaCarpeta()
    {
        m_reloj = ahoraNs();
    }
    Q_INVOKABLE void carpetaPintada(int elementos)
    {
        if (!m_medir)
            return;
        const double ms = double(ahoraNs() - m_reloj) / 1e6;
        std::printf("{\"carpeta_pintada_ms\": %.1f, \"elementos\": %d}\n", ms, elementos);
        std::fflush(stdout);
        QTimer::singleShot(200, qApp, &QCoreApplication::quit);
    }

Q_SIGNALS:
    void hayDesenfoqueChanged();

private:
    QString m_ruta;
    bool m_medir = false;
    bool m_desenfoque = false;
    bool m_primerCuadro = false;
    qint64 m_reloj = 0;
};

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("borealis-archivos"));
    app.setApplicationDisplayName(QStringLiteral("Archivos"));
    app.setDesktopFileName(QStringLiteral("org.borealis.archivos"));
    // Lecturas lentas (una USB que no contesta) no deben dejar sin hilos a las demás
    QThreadPool::globalInstance()->setMaxThreadCount(std::max(8, QThread::idealThreadCount()));

    Lugares lugares;
    bool medir = false;
    QString ruta;
    const QStringList args = app.arguments().mid(1);
    for (const QString &a : args) {
        if (a == QLatin1String("--medir")) {
            medir = true;
            continue;
        }
        if (a.startsWith(QLatin1String("trash:")))
            ruta = lugares.papelera();
        else if (a == QLatin1String("equipo"))
            ruta = a;
        else if (a.contains(QLatin1String("://")))
            ruta = QUrl(a).toLocalFile();
        else
            ruta = QFileInfo(a).absoluteFilePath();
    }
    // Si piden un archivo, se abre su carpeta
    if (!ruta.isEmpty() && ruta != QLatin1String("equipo") && !QFileInfo(ruta).isDir())
        ruta = QFileInfo(ruta).absolutePath();
    if (ruta.isEmpty())
        ruta = QDir::homePath();

    Sistema sistema(ruta, medir);
    Acciones acciones(lugares.papelera());      // antes del motor: QML la usa hasta el final
    qmlRegisterType<ModeloCarpeta>("Borealis.Archivos", 1, 0, "ModeloCarpeta");
    qmlRegisterType<Borealis::PildoraQml>("Borealis.Comun", 1, 0, "Pildora");
    Borealis::VentanaSistema ventanaSistema;     // antes del motor: QML la usa hasta el final

    QQmlApplicationEngine motor;
    motor.rootContext()->setContextProperty(QStringLiteral("ventanaSistema"), &ventanaSistema);
    motor.addImageProvider(QStringLiteral("miniatura"), new ProveedorMiniaturas);
    motor.rootContext()->setContextProperty(QStringLiteral("sistema"), &sistema);
    motor.rootContext()->setContextProperty(QStringLiteral("lugares"), &lugares);
    motor.rootContext()->setContextProperty(QStringLiteral("acciones"), &acciones);
    motor.load(QUrl::fromLocalFile(Borealis::carpetaInterfaz(QStringLiteral("archivos")) + QStringLiteral("/archivos/main.qml")));
    if (motor.rootObjects().isEmpty())
        return 1;
    if (auto *ventana = qobject_cast<QQuickWindow *>(motor.rootObjects().constFirst())) {
        // Fondo al 92 % con desenfoque detrás (igual que Ajustes: se pide varias veces)
        const auto desenfocar = [ventana] { KWindowEffects::enableBlurBehind(ventana, true); };
        const auto pedirVarias = [desenfocar] {
            QTimer::singleShot(0, desenfocar);
            QTimer::singleShot(400, desenfocar);
            QTimer::singleShot(1500, desenfocar);
        };
        QObject::connect(ventana, &QWindow::visibleChanged, ventana, [pedirVarias](bool v) {
            if (v)
                pedirVarias();
        });
        QObject::connect(ventana, &QWindow::activeChanged, ventana, [ventana, desenfocar] {
            if (ventana->isActive())
                desenfocar();
        });
        QObject::connect(&sistema, &Sistema::hayDesenfoqueChanged, ventana, desenfocar);
        QObject::connect(ventana, &QQuickWindow::frameSwapped, &sistema, &Sistema::primerCuadro);
        pedirVarias();
    }
    return app.exec();
}

#include "main.moc"
