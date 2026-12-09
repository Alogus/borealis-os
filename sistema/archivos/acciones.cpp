// Borealis OS · Archivos · lo que se hace con los archivos (ver acciones.h)
#include "acciones.h"
#include "conflictos.h"

#include <KIO/CopyJob>
#include <KIO/DeleteJob>
#include <KIO/EmptyTrashJob>

#include <KJobUiDelegate>
#include <KUiServerV2JobTracker>

#include <QClipboard>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <KFileUtils>

#include <QDir>
#include <QDirIterator>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QMimeData>
#include <QHash>
#include <QPointer>
#include <QSet>
#include <QProcess>
#include <QStorageInfo>
#include <QThreadPool>
#include <QTimer>

#include <algorithm>
#include <memory>

#include <dirent.h>
#include <sys/stat.h>

namespace {

QList<QUrl> aUrls(const QStringList &rutas)
{
    QList<QUrl> r;
    r.reserve(rutas.size());
    for (const QString &x : rutas)
        r.append(x.contains(QLatin1String("://")) ? QUrl(x) : QUrl::fromLocalFile(x));
    return r;
}

QString padreDe(const QString &ruta)
{
    return QFileInfo(ruta).absolutePath();
}

// "Foto.jpg" ya existe → "Foto (restaurado).jpg", "Foto (restaurado 2).jpg"…
QString nombreLibre(const QString &ruta, const QString &marca)
{
    if (!QFileInfo::exists(ruta))
        return ruta;
    const QFileInfo fi(ruta);
    const QString base = fi.completeBaseName().isEmpty() ? fi.fileName() : fi.completeBaseName();
    const QString ext = fi.completeBaseName().isEmpty() || fi.suffix().isEmpty() ? QString() : QLatin1Char('.') + fi.suffix();
    for (int i = 1; i < 10000; ++i) {
        const QString n = i == 1 ? QStringLiteral("%1 (%2)%3").arg(base, marca, ext)
                                 : QStringLiteral("%1 (%2 %3)%4").arg(base, marca).arg(i).arg(ext);
        const QString r = fi.absolutePath() + QLatin1Char('/') + n;
        if (!QFileInfo::exists(r))
            return r;
    }
    return ruta;
}

// El avance de las tareas va a Aura con NUESTRO texto ("Copiando 248 archivos a «USB»"), no el de KDE.
// Regla de la ficha (entrega 3 § 3): lo que dura menos de 1 s no aparece. KDE ya espera 0,5 s antes de
// mostrar una tarea; aquí se espera otro medio segundo antes de dársela.
class RastreadorAura : public KUiServerV2JobTracker
{
public:
    using KUiServerV2JobTracker::KUiServerV2JobTracker;

    void seguir(KJob *trabajo, const QString &titulo)
    {
        m_titulos.insert(trabajo, titulo);
        connect(trabajo, &KJob::finished, this, [this, trabajo] {
            m_titulos.remove(trabajo);
            m_esperando.remove(trabajo);
        });
        QPointer<KJob> vivo = trabajo;
        QTimer::singleShot(500, this, [this, vivo] {
            if (!vivo || !m_titulos.contains(vivo.data()))
                return;
            m_mostrados.insert(vivo.data());
            registerJob(vivo.data());
            description(vivo.data(), m_titulos.value(vivo.data()), {}, {});
        });
    }
    // ¿Llegó a verse en Aura? (si no, fue una tarea instantánea)
    bool mostrado(KJob *trabajo) { return m_mostrados.remove(trabajo); }
    // Mientras la ventanita de conflictos espera, Aura dice "Esperando tu respuesta"
    void esperando(KJob *trabajo, bool si)
    {
        if (si)
            m_esperando.insert(trabajo);
        else
            m_esperando.remove(trabajo);
        if (m_mostrados.contains(trabajo))
            description(trabajo, m_titulos.value(trabajo), {}, {});
    }

protected:
    void description(KJob *trabajo, const QString &titulo, const std::pair<QString, QString> &campo1,
                     const std::pair<QString, QString> &campo2) override
    {
        if (m_esperando.contains(trabajo))
            KUiServerV2JobTracker::description(trabajo, QStringLiteral("Esperando tu respuesta"), {}, {});
        else
            KUiServerV2JobTracker::description(trabajo, m_titulos.value(trabajo, titulo), campo1, campo2);
    }

private:
    QHash<KJob *, QString> m_titulos;
    QSet<KJob *> m_mostrados;
    QSet<KJob *> m_esperando;
};

// Nombre del destino como lo ve la persona: "Inicio", "Este PC", la etiqueta del disco o la carpeta
QString nombreDestino(const QString &destino)
{
    const QString d = destino.endsWith(QLatin1Char('/')) && destino.size() > 1 ? destino.chopped(1) : destino;
    if (d == QDir::homePath())
        return QStringLiteral("Inicio");
    if (d == QLatin1String("/"))
        return QStringLiteral("Este PC");
    const QStorageInfo disco(d);
    if (disco.isValid() && disco.rootPath() == d && !disco.displayName().isEmpty())
        return disco.displayName();
    return QFileInfo(d).fileName();
}

// "«foto.jpg»" con uno; "248 archivos" o "12 elementos" (si hay carpetas) con varios
QString queCosa(const QList<QUrl> &urls)
{
    if (urls.size() == 1)
        return QStringLiteral("«%1»").arg(urls.first().fileName());
    bool carpetas = false;
    for (const QUrl &u : urls)
        if (u.isLocalFile() && QFileInfo(u.toLocalFile()).isDir()) {
            carpetas = true;
            break;
        }
    return QStringLiteral("%1 %2").arg(urls.size()).arg(carpetas ? QStringLiteral("elementos") : QStringLiteral("archivos"));
}

} // namespace

Acciones::Acciones(const QString &papelera, QObject *padre)
    : QObject(padre)
    , m_papelera(papelera)
    , m_rastreador(new RastreadorAura(this))
{
    connect(QGuiApplication::clipboard(), &QClipboard::dataChanged, this, &Acciones::leerPortapapeles);
    leerPortapapeles();
}

QString Acciones::cuantos(int n)
{
    return n == 1 ? QStringLiteral("1 elemento") : QStringLiteral("%1 elementos").arg(n);
}

// --- Copiar, cortar y pegar (atajos estándar: se entiende con las demás apps) -------------------------

void Acciones::ponerEnPortapapeles(const QStringList &rutas, bool cortar)
{
    if (rutas.isEmpty())
        return;
    auto *datos = new QMimeData;
    const QList<QUrl> urls = aUrls(rutas);
    datos->setUrls(urls);
    // KDE y GNOME marcan "cortar" cada uno a su manera
    datos->setData(QStringLiteral("application/x-kde-cutselection"), cortar ? "1" : "0");
    QByteArray gnome = cortar ? "cut" : "copy";
    for (const QUrl &u : urls)
        gnome += '\n' + u.toEncoded();
    datos->setData(QStringLiteral("x-special/gnome-copied-files"), gnome);
    QGuiApplication::clipboard()->setMimeData(datos);
}

void Acciones::copiar(const QStringList &rutas)
{
    ponerEnPortapapeles(rutas, false);
}

void Acciones::cortar(const QStringList &rutas)
{
    ponerEnPortapapeles(rutas, true);
}

void Acciones::leerPortapapeles()
{
    const QMimeData *datos = QGuiApplication::clipboard()->mimeData();
    const bool hay = datos && datos->hasUrls();
    QStringList cortados;
    if (hay && datos->data(QStringLiteral("application/x-kde-cutselection")) == "1") {
        for (const QUrl &u : datos->urls()) {
            if (u.isLocalFile())
                cortados.append(u.toLocalFile());
        }
    }
    if (hay == m_hayParaPegar && cortados == m_cortados)
        return;
    m_hayParaPegar = hay;
    m_cortados = cortados;
    Q_EMIT portapapelesChanged();
}

void Acciones::pegar(const QString &destino)
{
    const QMimeData *datos = QGuiApplication::clipboard()->mimeData();
    if (!datos || !datos->hasUrls() || destino.isEmpty() || destino == m_papelera)
        return;
    const QList<QUrl> urls = datos->urls();
    const bool cortado = datos->data(QStringLiteral("application/x-kde-cutselection")) == "1";
    if (cortado) {
        // Pegar lo cortado en su misma carpeta no hace nada
        QList<QUrl> mover;
        for (const QUrl &u : urls) {
            if (!(u.isLocalFile() && padreDe(u.toLocalFile()) == destino))
                mover.append(u);
        }
        if (mover.isEmpty())
            return;
        empezar(mover, destino, false);
        QGuiApplication::clipboard()->clear();      // lo cortado se pega una sola vez
    } else {
        empezar(urls, destino, true);
    }
}

// --- Papelera ---------------------------------------------------------------------------------------

void Acciones::moverAPapelera(const QStringList &rutas)
{
    if (rutas.isEmpty())
        return;
    seguir(KIO::trash(aUrls(rutas), KIO::HideProgressInfo), QStringLiteral("Moviendo %1 a la Papelera").arg(queCosa(aUrls(rutas))),
           rutas.size() == 1 ? QStringLiteral("«%1» fue a la Papelera").arg(QFileInfo(rutas.first()).fileName())
                             : QStringLiteral("%1 fueron a la Papelera").arg(cuantos(int(rutas.size()))));
}

void Acciones::eliminar(const QStringList &rutas)
{
    if (rutas.isEmpty())
        return;
    // En la Papelera: también su ficha de "dónde estaba"
    const QString info = QFileInfo(m_papelera).absolutePath() + QStringLiteral("/info/");
    auto *t = KIO::del(aUrls(rutas), KIO::HideProgressInfo);
    const QString papelera = m_papelera;
    connect(t, &KJob::result, this, [rutas, info, papelera](KJob *j) {
        if (j->error())
            return;
        for (const QString &r : rutas) {
            if (padreDe(r) == papelera)
                QFile::remove(info + QFileInfo(r).fileName() + QStringLiteral(".trashinfo"));
        }
    });
    seguir(t, QStringLiteral("Eliminando %1").arg(queCosa(aUrls(rutas))));
}

void Acciones::vaciarPapelera()
{
    seguir(KIO::emptyTrash(), QStringLiteral("Vaciando la Papelera"), QStringLiteral("La Papelera quedó vacía"));
}

void Acciones::restaurar(const QStringList &rutas)
{
    const QString carpetaInfo = QFileInfo(m_papelera).absolutePath() + QStringLiteral("/info/");
    int sinLugar = 0;
    for (const QString &r : rutas) {
        const QString nombre = QFileInfo(r).fileName();
        const QString info = carpetaInfo + nombre + QStringLiteral(".trashinfo");
        // "Path" va con %XX: se lee crudo para no perder nada
        QString original;
        QFile f(info);
        if (f.open(QIODevice::ReadOnly)) {
            for (const QByteArray &linea : f.readAll().split('\n')) {
                if (linea.startsWith("Path="))
                    original = QUrl::fromPercentEncoding(linea.mid(5).trimmed());
            }
        }
        if (original.isEmpty() || !original.startsWith(QLatin1Char('/'))) {
            ++sinLugar;
            continue;
        }
        QDir().mkpath(padreDe(original));
        const QString destino = nombreLibre(original, QStringLiteral("restaurado"));
        auto *t = KIO::moveAs(QUrl::fromLocalFile(r), QUrl::fromLocalFile(destino), KIO::HideProgressInfo);
        connect(t, &KJob::result, this, [info](KJob *j) {
            if (!j->error())
                QFile::remove(info);
        });
        seguir(t, QStringLiteral("Restaurando «%1»").arg(QFileInfo(destino).fileName()),
               rutas.size() == 1 ? QStringLiteral("«%1» volvió a su lugar").arg(QFileInfo(destino).fileName()) : QString());
    }
    if (sinLugar > 0)
        Q_EMIT aviso(sinLugar == 1 ? QStringLiteral("No sabemos de dónde vino uno de los elementos: arrástralo a donde quieras.")
                                   : QStringLiteral("No sabemos de dónde vinieron %1: arrástralos a donde quieras.").arg(cuantos(sinLugar)));
}

// --- Crear y cambiar nombre -------------------------------------------------------------------------

QString Acciones::carpetaNueva(const QString &destino)
{
    QString nombre = QStringLiteral("Carpeta nueva");
    for (int i = 2; QFileInfo::exists(destino + QLatin1Char('/') + nombre) && i < 10000; ++i)
        nombre = QStringLiteral("Carpeta nueva %1").arg(i);
    if (!QDir(destino).mkdir(nombre)) {
        Q_EMIT aviso(QStringLiteral("No se pudo crear la carpeta aquí."));
        return {};
    }
    Q_EMIT cambio();
    return nombre;
}

QString Acciones::cambiarNombre(const QString &ruta, const QString &nuevoPedido)
{
    const QString nuevo = nuevoPedido.trimmed();
    const QString actual = QFileInfo(ruta).fileName();
    if (nuevo.isEmpty() || nuevo == actual)
        return {};
    if (nuevo.contains(QLatin1Char('/')))
        return QStringLiteral("El nombre no puede llevar «/».");
    if (nuevo == QLatin1String(".") || nuevo == QLatin1String(".."))
        return QStringLiteral("Ese nombre no se puede usar.");
    const QString destino = padreDe(ruta) + QLatin1Char('/') + nuevo;
    // Mismo nombre con otras mayúsculas: se permite (es el mismo archivo)
    if (QFileInfo::exists(destino) && nuevo.compare(actual, Qt::CaseInsensitive) != 0)
        return QStringLiteral("Ya hay algo llamado «%1» aquí.").arg(nuevo);
    if (!QFile::rename(ruta, destino))
        return QStringLiteral("No se pudo cambiar el nombre.");
    Q_EMIT cambio();
    return {};
}

// --- Soltar lo arrastrado ---------------------------------------------------------------------------

bool Acciones::mismoDisco(const QString &a, const QString &b) const
{
    struct stat sa, sb;
    if (stat(QFile::encodeName(a).constData(), &sa) != 0 || stat(QFile::encodeName(b).constData(), &sb) != 0)
        return false;
    return sa.st_dev == sb.st_dev;
}

void Acciones::soltar(const QStringList &urlsTexto, const QString &destino, bool copiar)
{
    if (destino.isEmpty() || destino == QLatin1String("equipo"))
        return;
    QStringList rutas;
    for (const QString &t : urlsTexto) {
        const QUrl u(t);
        const QString r = u.isLocalFile() ? u.toLocalFile() : t;
        if (r.isEmpty() || r == destino || destino.startsWith(r + QLatin1Char('/')))
            continue;                    // una carpeta no se suelta dentro de sí misma
        rutas.append(r);
    }
    if (rutas.isEmpty())
        return;
    if (destino == m_papelera) {
        moverAPapelera(rutas);
        return;
    }
    const bool copia = copiar || !mismoDisco(rutas.first(), destino);
    if (copia) {
        empezar(aUrls(rutas), destino, true);
        return;
    }
    QStringList mover;
    for (const QString &r : rutas) {
        if (padreDe(r) != destino)       // soltar en su misma carpeta no hace nada
            mover.append(r);
    }
    if (mover.isEmpty())
        return;
    empezar(aUrls(mover), destino, false);
}

// --- Antes de empezar (entrega 3 § 3.1): que se pueda guardar, que quepa y que la memoria lo admita ----

namespace {
struct Medida {
    qint64 total = 0;              // lo que pesa todo
    QStringList grandes;           // archivos de 4 GB o más (FAT32 no los admite)
    QList<QUrl> sinGrandes;        // lo de arriba sin los archivos grandes sueltos
    qint64 pesoGrandesSueltos = 0;
};
constexpr qint64 kLimiteFat = 4294967295LL;   // 4 GB menos 1 byte

Medida medir(const QList<QUrl> &urls)
{
    Medida m;
    for (const QUrl &u : urls) {
        if (!u.isLocalFile()) {
            m.sinGrandes << u;
            continue;
        }
        const QFileInfo fi(u.toLocalFile());
        if (fi.isDir() && !fi.isSymLink()) {
            QDirIterator it(fi.absoluteFilePath(), QDir::Files | QDir::Hidden | QDir::System | QDir::NoDotAndDotDot,
                            QDirIterator::Subdirectories);
            while (it.hasNext()) {
                it.next();
                const QFileInfo f = it.fileInfo();
                if (f.isSymLink())
                    continue;
                m.total += f.size();
                if (f.size() > kLimiteFat)
                    m.grandes << f.fileName();
            }
            m.sinGrandes << u;
        } else {
            m.total += fi.size();
            if (fi.size() > kLimiteFat) {
                m.grandes << fi.fileName();
                m.pesoGrandesSueltos += fi.size();
            } else {
                m.sinGrandes << u;
            }
        }
    }
    return m;
}

QString tamanoTexto(qint64 b)
{
    const double gb = double(b) / 1e9;
    if (gb >= 1)
        return QString::number(gb, 'f', gb >= 10 ? 0 : 1).replace(QLatin1Char('.'), QLatin1Char(',')) + QStringLiteral(" GB");
    const double mb = double(b) / 1e6;
    return QString::number(std::max(1.0, mb), 'f', 0) + QStringLiteral(" MB");
}
} // namespace

void Acciones::empezar(const QList<QUrl> &urls, const QString &destino, bool esCopia)
{
    const QString nombre = nombreDestino(destino);
    if (!QFileInfo(destino).isWritable()) {
        avisarEnAura(QStringLiteral("No puedes guardar en «%1»").arg(nombre), QString(), true);
        Q_EMIT aviso(QStringLiteral("No puedes guardar en «%1».").arg(nombre));
        return;
    }
    // Mover dentro del mismo disco no ocupa espacio nuevo: empieza ya
    const bool ocupa = esCopia || (urls.first().isLocalFile() && !mismoDisco(urls.first().toLocalFile(), destino));
    if (!ocupa) {
        lanzar(urls, destino, esCopia);
        return;
    }
    // Medir puede tardar con carpetas grandes: se hace aparte, sin trabar la ventana
    QThreadPool::globalInstance()->start([this, urls, destino, esCopia, nombre] {
        const Medida m = medir(urls);
        QMetaObject::invokeMethod(this, [this, m, urls, destino, esCopia, nombre] {
            QStorageInfo disco(destino);
            const QString fs = QString::fromLatin1(disco.fileSystemType()).toLower();
            const bool fat = fs == QLatin1String("vfat") || fs == QLatin1String("msdos") || fs == QLatin1String("fat");
            QList<QUrl> lista = urls;
            qint64 total = m.total;
            if (fat && !m.grandes.isEmpty()) {
                avisarEnAura(m.grandes.size() == 1
                                 ? QStringLiteral("«%1» pesa más de 4 GB y «%2» no admite archivos tan grandes").arg(m.grandes.first(), nombre)
                                 : QStringLiteral("%1 archivos pesan más de 4 GB y «%2» no admite archivos tan grandes").arg(m.grandes.size()).arg(nombre),
                             QString(), true);
                // El resto de la copia sigue
                lista = m.sinGrandes;
                total -= m.pesoGrandesSueltos;
                if (lista.isEmpty())
                    return;
            }
            disco.refresh();
            const qint64 libre = disco.bytesAvailable();
            if (libre >= 0 && total > libre) {
                avisarEnAura(QStringLiteral("No cabe en «%1»: faltan %2").arg(nombre, tamanoTexto(total - libre)), QString(), true);
                Q_EMIT aviso(QStringLiteral("No cabe en «%1».").arg(nombre));
                return;
            }
            lanzar(lista, destino, esCopia);
        }, Qt::QueuedConnection);
    });
}

void Acciones::lanzar(const QList<QUrl> &urls, const QString &destino, bool esCopia)
{
    const QUrl a = QUrl::fromLocalFile(destino);
    KIO::CopyJob *t = esCopia ? KIO::copy(urls, a, KIO::HideProgressInfo) : KIO::move(urls, a, KIO::HideProgressInfo);
    // Conflictos (§ 3.2): la ventanita de Archivos decide; nunca un diálogo de KDE
    auto *delegado = new KJobUiDelegate(KJobUiDelegate::Flags{});
    auto *preguntador = new Preguntador(delegado);
    t->setUiDelegate(delegado);
    connect(preguntador, &Preguntador::pregunta, this, [this, preguntador](KJob *j, const QVariantMap &datos) {
        QVariantMap d = datos;
        d.insert(QStringLiteral("carpeta"), nombreDestino(datos.value(QStringLiteral("carpetaRuta")).toString()));
        m_preguntas.append({ QPointer<KJob>(j), QPointer<Preguntador>(preguntador), d });
        // Si la tarea termina (por ejemplo, se canceló en Aura), su pregunta se va
        connect(j, &KJob::finished, this, [this, j] {
            const bool eraLaActual = !m_preguntas.isEmpty() && m_preguntas.first().trabajo == j;
            m_preguntas.removeIf([j](const Pregunta &p) { return !p.trabajo || p.trabajo == j; });
            if (eraLaActual)
                Q_EMIT conflictoChanged();
        });
        static_cast<RastreadorAura *>(m_rastreador)->esperando(j, true);
        if (m_preguntas.size() == 1)
            Q_EMIT conflictoChanged();
    });
    seguir(t, QStringLiteral("%1 %2 a «%3»").arg(esCopia ? QStringLiteral("Copiando") : QStringLiteral("Moviendo"),
                                                 queCosa(urls), nombreDestino(destino)),
           {}, destino, esCopia);
}

QString Acciones::urisDe(const QStringList &rutas) const
{
    QStringList r;
    for (const QString &x : rutas)
        r.append(QString::fromLatin1(QUrl::fromLocalFile(x).toEncoded()));
    return r.join(QStringLiteral("\r\n"));
}

QString Acciones::urlDe(const QString &ruta) const
{
    return QString::fromLatin1(QUrl::fromLocalFile(ruta).toEncoded());
}

int Acciones::contar(const QString &ruta) const
{
    int n = 0;
    if (DIR *d = opendir(QFile::encodeName(ruta).constData())) {
        while (dirent *e = readdir(d)) {
            if (e->d_name[0] != '.' && ++n >= 100000)
                break;
        }
        closedir(d);
    }
    return n;
}

// --- Seguir un trabajo: su avance va en la barra de estado (en Aura en la entrega 3) ------------------

void Acciones::seguir(KJob *trabajo, const QString &texto, const QString &listo, const QString &destino, bool esCopia)
{
    ++m_trabajos;
    // Tareas largas: el avance va en Aura (entrega 3 § 3), nunca una ventana aparte
    auto *rastreador = static_cast<RastreadorAura *>(m_rastreador);
    rastreador->seguir(trabajo, texto);
    if (!destino.isEmpty()) {
        // El archivo que se está copiando ahora: si se cancela, no queda a medias
        auto aMedias = std::make_shared<QString>();
        if (auto *copia = qobject_cast<KIO::CopyJob *>(trabajo)) {
            connect(copia, &KIO::CopyJob::copying, this, [aMedias](KIO::Job *, const QUrl &, const QUrl &a) {
                *aMedias = a.isLocalFile() ? a.toLocalFile() : QString();
            });
            connect(copia, &KIO::CopyJob::copyingDone, this, [aMedias](KIO::Job *, const QUrl &, const QUrl &a, const QDateTime &, bool, bool) {
                if (a.isLocalFile() && a.toLocalFile() == *aMedias)
                    aMedias->clear();
            });
        }
        connect(trabajo, &KJob::result, this, [this, rastreador, destino, esCopia, aMedias](KJob *j) {
            const bool seVio = rastreador->mostrado(j);
            if (j->error() == KJob::KilledJobError) {
                if (!aMedias->isEmpty() && QFileInfo(*aMedias).isFile())
                    QFile::remove(*aMedias);
                // Cancelar no deja nada a medias: lo que llegó completo se queda (respuestas de diseño § 5)
                const qulonglong hechos = j->processedAmount(KJob::Files);
                const qulonglong total = j->totalAmount(KJob::Files);
                if (total > 1)
                    avisarEnAura(QStringLiteral("Se %1 %2 de %3. Cancelaste el resto")
                                     .arg(esCopia ? QStringLiteral("copiaron") : QStringLiteral("movieron"))
                                     .arg(hechos).arg(total), QString());
                else
                    avisarEnAura(esCopia ? QStringLiteral("Cancelaste la copia") : QStringLiteral("Cancelaste el movimiento"), QString());
                return;
            }
            // Instantánea y hacia una carpeta que no está a la vista: una línea corta (respuestas § 6)
            if (!j->error() && !seVio && destino != m_carpetaVista)
                avisarEnAura(QStringLiteral("%1 en «%2»").arg(esCopia ? QStringLiteral("Copiado") : QStringLiteral("Movido"),
                                                               nombreDestino(destino)), QString());
        });
    } else {
        connect(trabajo, &KJob::result, this, [rastreador](KJob *j) { rastreador->mostrado(j); });
    }
    m_texto = texto + QStringLiteral("…");
    Q_EMIT trabajoChanged();
    connect(trabajo, &KJob::percentChanged, this, [this, texto](KJob *, unsigned long p) {
        m_texto = QStringLiteral("%1 · %2 %").arg(texto).arg(p);
        Q_EMIT trabajoChanged();
    });
    connect(trabajo, &KJob::result, this, [this, listo](KJob *j) {
        --m_trabajos;
        if (m_trabajos == 0)
            m_texto.clear();
        Q_EMIT trabajoChanged();
        Q_EMIT cambio();
        if (j->error() && j->error() != KJob::KilledJobError)
            Q_EMIT aviso(j->errorString());
        else if (!listo.isEmpty())
            Q_EMIT aviso(listo);
    });
    // Los trabajos de KIO arrancan solos
}

void Acciones::expulsar(const QString &ruta, const QString &nombre)
{
    const QString disp = QString::fromUtf8(QStorageInfo(ruta).device());
    if (!disp.startsWith(QLatin1String("/dev/"))) {
        Q_EMIT aviso(QStringLiteral("No se pudo expulsar «%1».").arg(nombre));
        return;
    }
    auto *desmontar = new QProcess(this);
    connect(desmontar, &QProcess::finished, this, [this, desmontar, disp, nombre](int codigo, QProcess::ExitStatus estado) {
        desmontar->deleteLater();
        if (estado != QProcess::NormalExit || codigo != 0) {
            Q_EMIT aviso(QStringLiteral("No se pudo expulsar «%1»: algo la está usando.").arg(nombre));
            return;
        }
        // Apagar la memoria (si no se puede, igual ya es seguro sacarla)
        QProcess::startDetached(QStringLiteral("udisksctl"),
                                {QStringLiteral("power-off"), QStringLiteral("-b"), disp, QStringLiteral("--no-user-interaction")});
        avisarEnAura(QStringLiteral("Ya puedes retirar «%1»").arg(nombre), QString());
        Q_EMIT aviso(QStringLiteral("Ya puedes retirar «%1».").arg(nombre));
        Q_EMIT cambio();
    });
    desmontar->start(QStringLiteral("udisksctl"),
                     {QStringLiteral("unmount"), QStringLiteral("-b"), disp, QStringLiteral("--no-user-interaction")});
}

QVariantMap Acciones::conflicto() const
{
    return m_preguntas.isEmpty() ? QVariantMap() : m_preguntas.first().datos;
}

void Acciones::responder(const QString &que, bool todos)
{
    if (m_preguntas.isEmpty())
        return;
    const Pregunta p = m_preguntas.takeFirst();
    if (p.trabajo && p.quien) {
        static_cast<RastreadorAura *>(m_rastreador)->esperando(p.trabajo.data(), false);
        KIO::RenameDialog_Result r = KIO::Result_Cancel;
        QUrl nuevo;
        if (que == QLatin1String("reemplazar")) {
            r = todos ? KIO::Result_OverwriteAll : KIO::Result_Overwrite;
        } else if (que == QLatin1String("saltar")) {
            r = todos ? KIO::Result_AutoSkip : KIO::Result_Skip;
        } else if (que == QLatin1String("ambos")) {
            if (todos) {
                r = KIO::Result_AutoRename;
            } else {
                // La que llega queda como "foto (1).jpg"
                const QUrl dest = p.datos.value(QStringLiteral("destUrl")).toUrl();
                const QUrl carpeta = dest.adjusted(QUrl::RemoveFilename);
                nuevo = carpeta;
                nuevo.setPath(carpeta.path() + KFileUtils::suggestName(carpeta, dest.fileName()));
                r = KIO::Result_Rename;
            }
        }
        Q_EMIT p.quien->askUserRenameResult(r, nuevo, p.trabajo.data());
    }
    Q_EMIT conflictoChanged();
}

void Acciones::avisarEnAura(const QString &titulo, const QString &texto, bool problema)
{
    QDBusMessage m = QDBusMessage::createMethodCall(QStringLiteral("org.freedesktop.Notifications"),
                                                    QStringLiteral("/org/freedesktop/Notifications"),
                                                    QStringLiteral("org.freedesktop.Notifications"), QStringLiteral("Notify"));
    QVariantMap pistas;
    pistas.insert(QStringLiteral("desktop-entry"), QStringLiteral("org.borealis.archivos"));
    // Problemas (no cabe, sin permiso…): por ahora un aviso normal. El "urgente" de Aura abre una
    // tarjeta que no se va sola, demasiado para esto; el color Nova queda anotado para diseño.
    Q_UNUSED(problema)
    m << QStringLiteral("Archivos") << uint(0) << QStringLiteral("borealis-archivos") << titulo << texto << QStringList()
      << pistas << int(-1);
    QDBusConnection::sessionBus().asyncCall(m);
}
