// Borealis OS · Archivos · lo que hay en la carpeta abierta (ver modelo.h)
#include "modelo.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QIcon>
#include <QMimeDatabase>
#include <QStandardPaths>
#include <QStorageInfo>

#include <algorithm>
#include <sys/stat.h>

namespace {

// Para "Buscar aquí" y "escribir para saltar": sin mayúsculas ni tildes
QString plano(const QString &s)
{
    const QString d = s.normalized(QString::NormalizationForm_D);
    QString r;
    r.reserve(d.size());
    for (const QChar c : d) {
        if (c.category() != QChar::Mark_NonSpacing)
            r.append(c.toLower());
    }
    return r;
}

qint64 marcaDe(const QString &ruta)
{
    struct stat st;
    if (stat(QFile::encodeName(ruta).constData(), &st) != 0)
        return 0;
    return qint64(st.st_mtim.tv_sec) * 1000 + st.st_mtim.tv_nsec / 1000000;
}

constexpr int kMemoriaCarpetas = 5;          // ficha de velocidad § 5
constexpr int kMemoriaElementos = 200000;

} // namespace

ModeloCarpeta::ModeloCarpeta(QObject *padre)
    : QAbstractListModel(padre)
    , m_generacion(std::make_shared<std::atomic<int>>(0))
    , m_genDetalles(std::make_shared<std::atomic<int>>(0))
    , m_prioridad(std::make_shared<Prioridad>())
{
    m_t300.setSingleShot(true);
    m_t300.setInterval(300);
    connect(&m_t300, &QTimer::timeout, this, [this] {
        if (m_listo)
            return;
        // Tarda: lo que ya llegó se muestra y lo que siga se suma al final
        m_agregando = true;
        if (!m_pendiente.empty()) {
            beginInsertRows(QModelIndex(), int(m_vista.size()), int(m_vista.size() + m_pendiente.size()) - 1);
            for (auto &e : m_pendiente) {
                m_posDe.insert(e.id, int(m_todas.size()));
                m_vista.push_back(int(m_todas.size()));
                m_todas.push_back(std::move(e));
            }
            m_pendiente.clear();
            endInsertRows();
            Q_EMIT totalChanged();
        }
        setEstado(true, false, m_lenta);
    });
    m_t10s.setSingleShot(true);
    m_t10s.setInterval(10000);
    connect(&m_t10s, &QTimer::timeout, this, [this] {
        if (!m_listo)
            setEstado(m_cargando, false, true);
    });
    m_avisoDatos.setSingleShot(true);
    m_avisoDatos.setInterval(60);
    connect(&m_avisoDatos, &QTimer::timeout, this, [this] {
        if (m_cambiosDatos && !m_vista.empty())
            Q_EMIT dataChanged(index(0), index(int(m_vista.size()) - 1),
                               {Icono, Tamano, Cambiado, Creado, Vacia, TieneDetalles, Restringido});
        m_cambiosDatos = false;
    });
    m_esperaCambio.setSingleShot(true);
    m_esperaCambio.setInterval(250);
    connect(&m_esperaCambio, &QTimer::timeout, this, [this] {
        if (m_ruta.isEmpty() || m_ruta == QLatin1String("equipo") || !m_listo)
            return;
        // Una relectura a la vez (si cambia mientras tanto, se vuelve a leer al terminar)
        if (m_refrescando) {
            m_refrescoPendiente = true;
            return;
        }
        m_refrescando = true;
        if (Lector::esKio(m_ruta))
            Lector::listarKio(this, m_gen, m_ruta, 1, m_sigId);
        else
            Lector::listar(this, m_generacion, m_gen, m_ruta, 1, m_sigId);
    });
    m_apagarNuevos.setSingleShot(true);
    m_apagarNuevos.setInterval(1200);
    connect(&m_apagarNuevos, &QTimer::timeout, this, [this] {
        for (auto &e : m_todas)
            e.nuevo = false;
        if (!m_vista.empty())
            Q_EMIT dataChanged(index(0), index(int(m_vista.size()) - 1), {Nuevo});
    });
    connect(&m_vigia, &QFileSystemWatcher::directoryChanged, this, [this](const QString &r) {
        if (r == m_ruta)
            m_esperaCambio.start();
    });

    const QString casa = QDir::homePath();
    m_carpetasEspeciales.insert(casa, QStringLiteral("user-home"));
    const auto especial = [this](QStandardPaths::StandardLocation l, const char *icono) {
        const QString r = QStandardPaths::writableLocation(l);
        if (!r.isEmpty() && r != QDir::homePath())
            m_carpetasEspeciales.insert(r, QString::fromLatin1(icono));
    };
    especial(QStandardPaths::DocumentsLocation, "folder-documents");
    especial(QStandardPaths::DownloadLocation, "folder-download");
    especial(QStandardPaths::PicturesLocation, "folder-pictures");
    especial(QStandardPaths::MusicLocation, "folder-music");
    especial(QStandardPaths::MoviesLocation, "folder-videos");
    especial(QStandardPaths::DesktopLocation, "folder-desktop");
}

ModeloCarpeta::~ModeloCarpeta()
{
    // Los lectores que sigan andando ven que la generación cambió y no avisan
    m_generacion->store(-1);
    m_genDetalles->store(-1);
}

int ModeloCarpeta::rowCount(const QModelIndex &padre) const
{
    return padre.isValid() ? 0 : int(m_vista.size());
}

QHash<int, QByteArray> ModeloCarpeta::roleNames() const
{
    return {{Nombre, "nombre"},     {Ruta, "ruta"},         {Carpeta, "carpeta"},   {Icono, "icono"},
            {IconoRespaldo, "iconoRespaldo"}, {Tipo, "tipo"}, {Tamano, "tamano"},   {Cambiado, "cambiado"},
            {Creado, "creado"},     {Vacia, "vacia"},       {Miniatura, "miniatura"}, {Nuevo, "nuevo"},
            {TieneDetalles, "tieneDetalles"}, {Elegido, "elegido"}, {Restringido, "restringido"}};
}

const ModeloCarpeta::InfoTipo &ModeloCarpeta::infoDe(const Entrada &e) const
{
    auto it = m_tipos.constFind(e.extension);
    if (it != m_tipos.constEnd())
        return *it;
    static const QMimeDatabase base;
    const QMimeType m = e.extension.isEmpty() ? base.mimeTypeForName(QStringLiteral("application/octet-stream"))
                                              : base.mimeTypeForFile(QStringLiteral("x.") + e.extension, QMimeDatabase::MatchExtension);
    InfoTipo info;
    info.respaldo = m.genericIconName().isEmpty() ? QStringLiteral("unknown") : m.genericIconName();
    info.icono = QIcon::hasThemeIcon(m.iconName()) ? m.iconName() : info.respaldo;
    info.tipo = m.comment();
    info.miniatura = m.name().startsWith(QLatin1String("image/")) || m.name().startsWith(QLatin1String("video/"));
    return *m_tipos.insert(e.extension, info);
}

QString ModeloCarpeta::iconoCarpeta(const Entrada &e) const
{
    const QString completa = m_ruta == QLatin1String("/") ? QLatin1Char('/') + e.nombre : m_ruta + QLatin1Char('/') + e.nombre;
    const auto it = m_carpetasEspeciales.constFind(completa);
    if (it != m_carpetasEspeciales.constEnd())
        return (*it == QLatin1String("user-home") && e.vacia == 1) ? QStringLiteral("borealis-user-home-empty") : *it;
    // Las carpetas nacen "llenas": solo pasan a la vacía cuando se comprobó (velocidad § 4.5)
    return e.vacia == 1 ? QStringLiteral("borealis-folder-empty") : QStringLiteral("folder");
}

QVariant ModeloCarpeta::data(const QModelIndex &indice, int rol) const
{
    if (!indice.isValid() || indice.row() >= int(m_vista.size()))
        return {};
    const Entrada &e = m_todas[m_vista[indice.row()]];
    switch (rol) {
    case Nombre:
        return e.nombre;
    case Ruta:
        return rutaDe(indice.row());
    case Carpeta:
        return e.carpeta;
    case Icono:
        if (!e.iconoFijo.isEmpty())
            return e.iconoFijo;
        return e.carpeta ? iconoCarpeta(e) : infoDe(e).icono;
    case IconoRespaldo:
        return e.carpeta ? QStringLiteral("folder") : infoDe(e).respaldo;
    case Tipo:
        return e.carpeta ? QStringLiteral("Carpeta") : infoDe(e).tipo;
    case Tamano:
        return double(e.tamano);
    case Cambiado:
        return double(e.cambiado);
    case Creado:
        return double(e.creado);
    case Vacia:
        return int(e.vacia);
    case Miniatura:
        return !e.carpeta && infoDe(e).miniatura && !Lector::esKio(m_ruta);
    case Nuevo:
        return e.nuevo;
    case TieneDetalles:
        return e.detalles;
    case Elegido:
        return m_elegidos.contains(e.id);
    case Restringido:
        return e.restringido;
    }
    return {};
}

QString ModeloCarpeta::rutaDe(int fila) const
{
    if (fila < 0 || fila >= int(m_vista.size()))
        return {};
    const Entrada &e = m_todas[m_vista[fila]];
    if (!e.destino.isEmpty())
        return e.destino;
    return m_ruta == QLatin1String("/") ? QLatin1Char('/') + e.nombre : m_ruta + QLatin1Char('/') + e.nombre;
}

int ModeloCarpeta::filaDe(const QString &nombre) const
{
    for (int i = 0; i < int(m_vista.size()); ++i) {
        if (m_todas[m_vista[i]].nombre == nombre)
            return i;
    }
    return -1;
}

int ModeloCarpeta::buscarPrefijo(const QString &texto, int desde) const
{
    const int n = int(m_vista.size());
    if (n == 0 || texto.isEmpty())
        return -1;
    const QString t = plano(texto);
    for (int k = 0; k < n; ++k) {
        const int i = (std::max(desde, 0) + k) % n;
        if (plano(m_todas[m_vista[i]].nombre).startsWith(t))
            return i;
    }
    return -1;
}

void ModeloCarpeta::setEstado(bool cargando, bool listo, bool lenta)
{
    if (cargando == m_cargando && listo == m_listo && lenta == m_lenta)
        return;
    m_cargando = cargando;
    m_listo = listo;
    m_lenta = lenta;
    Q_EMIT estadoChanged();
}

bool ModeloCarpeta::necesitaDetalles() const
{
    return m_orden == QLatin1String("tamano") || m_orden == QLatin1String("cambiado") || m_orden == QLatin1String("creado");
}

bool ModeloCarpeta::menor(const Entrada &a, const Entrada &b) const
{
    if (a.carpeta != b.carpeta)
        return a.carpeta;                     // las carpetas siempre primero
    int c = 0;
    if (m_orden == QLatin1String("tamano") && !a.carpeta)
        c = a.tamano < b.tamano ? -1 : (a.tamano > b.tamano ? 1 : 0);
    else if (m_orden == QLatin1String("cambiado"))
        c = a.cambiado < b.cambiado ? -1 : (a.cambiado > b.cambiado ? 1 : 0);
    else if (m_orden == QLatin1String("creado"))
        c = a.creado < b.creado ? -1 : (a.creado > b.creado ? 1 : 0);
    else if (m_orden == QLatin1String("tipo"))
        c = a.extension.compare(b.extension);
    if (c == 0 && a.clave && b.clave)
        c = a.clave->compare(*b.clave);
    return m_ascendente ? c < 0 : c > 0;
}

void ModeloCarpeta::ordenarTodo()
{
    if (necesitaDetalles() && !m_detallesListos) {
        // Se mantiene el orden actual y la barra de estado dice "Ordenando…" (velocidad § 4.7)
        if (!m_ordenando) {
            m_ordenando = true;
            Q_EMIT estadoChanged();
        }
        return;
    }
    std::stable_sort(m_todas.begin(), m_todas.end(), [this](const Entrada &a, const Entrada &b) { return menor(a, b); });
    m_posDe.clear();
    m_posDe.reserve(int(m_todas.size()));
    for (int i = 0; i < int(m_todas.size()); ++i)
        m_posDe.insert(m_todas[i].id, i);
}

void ModeloCarpeta::rehacerVista()
{
    m_vista.clear();
    m_vista.reserve(m_todas.size());
    if (m_filtro.isEmpty()) {
        for (int i = 0; i < int(m_todas.size()); ++i)
            m_vista.push_back(i);
    } else {
        const QString f = plano(m_filtro);
        for (int i = 0; i < int(m_todas.size()); ++i) {
            if (plano(m_todas[i].nombre).contains(f))
                m_vista.push_back(i);
        }
    }
    m_posDe.clear();
    m_posDe.reserve(int(m_todas.size()));
    for (int i = 0; i < int(m_todas.size()); ++i)
        m_posDe.insert(m_todas[i].id, i);
}

void ModeloCarpeta::setOrden(const QString &o)
{
    if (o == m_orden)
        return;
    m_orden = o;
    Q_EMIT ordenChanged();
    if (necesitaDetalles() && !m_detallesListos) {
        ordenarTodo();          // queda "Ordenando…" hasta tener los datos
        return;
    }
    beginResetModel();
    ordenarTodo();
    rehacerVista();
    endResetModel();
    Q_EMIT ordenado(true);
}

void ModeloCarpeta::setAscendente(bool a)
{
    if (a == m_ascendente)
        return;
    m_ascendente = a;
    Q_EMIT ordenChanged();
    if (necesitaDetalles() && !m_detallesListos) {
        ordenarTodo();
        return;
    }
    beginResetModel();
    ordenarTodo();
    rehacerVista();
    endResetModel();
    Q_EMIT ordenado(true);
}

void ModeloCarpeta::setFiltro(const QString &f)
{
    if (f == m_filtro)
        return;
    m_filtro = f;
    beginResetModel();
    rehacerVista();
    endResetModel();
    Q_EMIT filtroChanged();
    Q_EMIT totalChanged();
}

void ModeloCarpeta::guardarEnMemoria()
{
    if (m_ruta.isEmpty() || m_ruta == QLatin1String("equipo") || !m_listo || !m_existe)
        return;
    m_memoria.remove_if([this](const Guardada &g) { return g.ruta == m_ruta; });
    Guardada g;
    g.ruta = m_ruta;
    g.entradas = m_todas;
    for (auto &e : g.entradas)
        e.nuevo = false;
    g.marca = m_marca;
    m_memoria.push_front(std::move(g));
    size_t suma = 0;
    for (const auto &x : m_memoria)
        suma += x.entradas.size();
    while (int(m_memoria.size()) > kMemoriaCarpetas || (suma > size_t(kMemoriaElementos) && m_memoria.size() > 1)) {
        suma -= m_memoria.back().entradas.size();
        m_memoria.pop_back();
    }
}

void ModeloCarpeta::abrir(const QString &rutaPedida)
{
    guardarEnMemoria();
    ++m_gen;
    m_generacion->store(m_gen);
    m_genDetalles->store(m_gen);
    m_t300.stop();
    m_t10s.stop();
    m_esperaCambio.stop();
    if (!m_vigia.directories().isEmpty())
        m_vigia.removePaths(m_vigia.directories());

    const QString ruta = rutaPedida == QLatin1String("equipo") ? rutaPedida : QDir::cleanPath(rutaPedida);
    if (ruta != m_ruta) {
        m_ruta = ruta;
        Q_EMIT rutaChanged();
    }
    if (!m_filtro.isEmpty()) {
        m_filtro.clear();
        Q_EMIT filtroChanged();
    }
    m_ordenando = false;
    m_agregando = false;
    m_detallesListos = false;
    m_pendiente.clear();
    m_porElegir.clear();
    m_porNombrar = false;
    m_refrescando = false;
    m_refrescoPendiente = false;
    limpiarEleccion();

    if (m_ruta == QLatin1String("equipo")) {
        leerEquipo();
        return;
    }

    // ¿Está en memoria? Vuelve al instante (velocidad § 4.8)
    for (auto it = m_memoria.begin(); it != m_memoria.end(); ++it) {
        if (it->ruta != m_ruta)
            continue;
        beginResetModel();
        m_todas = std::move(it->entradas);
        m_marca = it->marca;
        m_memoria.erase(it);
        rehacerVista();
        endResetModel();
        m_existe = true;
        m_contados = int(m_todas.size());
        Q_EMIT contadosChanged();
        Q_EMIT totalChanged();
        setEstado(false, true, false);
        Q_EMIT estadoChanged();
        Q_EMIT ordenado(false);
        m_vigia.addPath(m_ruta);
        empezarDetalles();
        // Si cambió mientras no se veía, se actualiza sin mover lo visible
        if (marcaDe(m_ruta) != m_marca)
            m_esperaCambio.start(0);
        return;
    }

    beginResetModel();
    m_todas.clear();
    m_vista.clear();
    m_posDe.clear();
    endResetModel();
    m_contados = 0;
    m_existe = QFileInfo(m_ruta).isDir();
    Q_EMIT contadosChanged();
    Q_EMIT totalChanged();
    setEstado(false, false, false);
    Q_EMIT estadoChanged();
    m_t300.start();
    m_t10s.start();
    if (Lector::esKio(m_ruta)) {
        m_existe = true;
        Lector::listarKio(this, m_gen, m_ruta, 0, m_sigId);
        return;
    }
    Lector::listar(this, m_generacion, m_gen, m_ruta, 0, m_sigId);
}

void ModeloCarpeta::recargar()
{
    m_memoria.remove_if([this](const Guardada &g) { return g.ruta == m_ruta; });
    const QString r = m_ruta;
    m_listo = false;     // para que no se guarde lo viejo
    abrir(r);
}

void ModeloCarpeta::seguirEsperando()
{
    setEstado(m_cargando, false, false);
    m_t10s.start();
}

void ModeloCarpeta::cancelar()
{
    ++m_gen;
    m_generacion->store(m_gen);
    m_genDetalles->store(m_gen);
    m_t300.stop();
    m_t10s.stop();
    setEstado(false, true, false);
}

void ModeloCarpeta::visibles(int primera, int ultima)
{
    Q_UNUSED(ultima)
    if (primera < 0 || primera >= int(m_vista.size()))
        return;
    const int pos = m_vista[primera];
    if (pos < int(m_posPedido.size()))
        m_prioridad->desde.store(m_posPedido[pos]);
}

void ModeloCarpeta::recibirLote(int gen, Entradas lote)
{
    if (gen != m_gen || lote.empty())
        return;
    m_contados += int(lote.size());
    Q_EMIT contadosChanged();
    if (!m_agregando) {
        for (auto &e : lote)
            m_pendiente.push_back(std::move(e));
        return;
    }
    // Lo que llega se suma al final, en el orden en que llega (velocidad § 3.1)
    const int desde = int(m_vista.size());
    beginInsertRows(QModelIndex(), desde, desde + int(lote.size()) - 1);
    for (auto &e : lote) {
        m_posDe.insert(e.id, int(m_todas.size()));
        m_vista.push_back(int(m_todas.size()));
        m_todas.push_back(std::move(e));
    }
    endInsertRows();
    Q_EMIT totalChanged();
}

void ModeloCarpeta::recibirFin(int gen, int modo, Entradas ordenadas, qint64 marca, bool ok)
{
    if (gen != m_gen)
        return;
    // Los números de los elementos siguen desde el último usado (sin saltos que se desborden)
    for (const auto &e : ordenadas)
        m_sigId = std::max(m_sigId, e.id + 1);
    if (modo == 1) {
        m_refrescando = false;
        if (m_refrescoPendiente) {
            m_refrescoPendiente = false;
            m_esperaCambio.start();
        }
        if (ok)
            aplicarCambios(std::move(ordenadas), marca);
        return;
    }
    m_t300.stop();
    m_t10s.stop();
    const bool tarde = m_agregando;
    m_existe = ok;
    beginResetModel();
    m_todas = std::move(ordenadas);
    m_pendiente.clear();
    if (m_orden != QLatin1String("nombre") || !m_ascendente)
        ordenarTodo();
    rehacerVista();
    endResetModel();
    m_marca = marca;
    m_agregando = false;
    m_contados = int(m_todas.size());
    Q_EMIT contadosChanged();
    Q_EMIT totalChanged();
    setEstado(false, true, false);
    Q_EMIT estadoChanged();
    Q_EMIT ordenado(tarde);
    if (ok) {
        if (!Lector::esKio(m_ruta))
            m_vigia.addPath(m_ruta);
        empezarDetalles();
    }
}

void ModeloCarpeta::empezarDetalles()
{
    std::vector<std::pair<int, QString>> pedidos;
    std::vector<bool> carpetas;
    for (const auto &e : m_todas) {
        if (!e.detalles && e.destino.isEmpty()) {
            pedidos.emplace_back(e.id, e.nombre);
            carpetas.push_back(e.carpeta);
        }
    }
    if (pedidos.empty()) {
        m_detallesListos = true;
        if (m_ordenando) {
            m_ordenando = false;
            beginResetModel();
            ordenarTodo();
            rehacerVista();
            endResetModel();
            Q_EMIT estadoChanged();
            Q_EMIT ordenado(true);
        }
        return;
    }
    m_detallesListos = false;
    m_prioridad = std::make_shared<Prioridad>();
    // El lector recorre los pedidos en el orden de m_todas: la prioridad es una posición en esa lista
    // (como solo se piden los que faltan, se ajusta: se busca la posición del primer pedido visible)
    std::vector<int> posPedido(m_todas.size(), 0);
    int k = 0;
    for (int i = 0; i < int(m_todas.size()); ++i) {
        posPedido[i] = k;
        if (!m_todas[i].detalles && m_todas[i].destino.isEmpty())
            ++k;
    }
    m_posPedido = std::move(posPedido);
    m_genDetalles->store(m_gen);
    Lector::detallar(this, m_genDetalles, m_gen, m_ruta, std::move(pedidos), std::move(carpetas), m_prioridad);
}

void ModeloCarpeta::recibirDetalles(int gen, std::vector<Detalle> detalles, bool fin)
{
    if (gen != m_gen)
        return;
    for (const auto &d : detalles) {
        const int pos = m_posDe.value(d.id, -1);
        if (pos < 0)
            continue;
        Entrada &e = m_todas[pos];
        e.tamano = d.tamano;
        e.cambiado = d.cambiado;
        e.creado = d.creado;
        e.vacia = d.vacia;
        e.restringido = d.restringido;
        e.detalles = true;
    }
    m_cambiosDatos = true;
    if (!m_avisoDatos.isActive())
        m_avisoDatos.start();
    if (!fin)
        return;
    m_detallesListos = true;
    if (m_ordenando) {
        // Ya están los datos: se ordena una sola vez
        m_ordenando = false;
        m_avisoDatos.stop();
        m_cambiosDatos = false;
        beginResetModel();
        ordenarTodo();
        rehacerVista();
        endResetModel();
        Q_EMIT estadoChanged();
        Q_EMIT ordenado(true);
    }
}

void ModeloCarpeta::aplicarCambios(Entradas nuevas, qint64 marca)
{
    m_marca = marca;
    // Lo que ya teníamos conserva sus datos; lo nuevo llega marcado
    QHash<QString, int> antes;
    antes.reserve(int(m_todas.size()));
    for (int i = 0; i < int(m_todas.size()); ++i)
        antes.insert(m_todas[i].nombre, i);
    QSet<QString> ahora;
    ahora.reserve(int(nuevas.size()));
    for (const auto &e : nuevas)
        ahora.insert(e.nombre);

    std::vector<int> quitar;
    bool cambioEleccion = false;
    for (int i = 0; i < int(m_todas.size()); ++i) {
        if (!ahora.contains(m_todas[i].nombre)) {
            quitar.push_back(i);
            cambioEleccion |= m_elegidos.remove(m_todas[i].id);
        }
    }
    if (cambioEleccion)
        Q_EMIT eleccionChanged();
    Entradas llegadas;
    for (auto &e : nuevas) {
        if (!antes.contains(e.nombre)) {
            e.nuevo = true;
            llegadas.push_back(std::move(e));
        }
    }
    if (quitar.empty() && llegadas.empty()) {
        revisarPorElegir();
        return;
    }

    // Muchos cambios o "Buscar aquí" activo: se rehace todo de una vez
    if (!m_filtro.isEmpty() || quitar.size() + llegadas.size() > 200) {
        beginResetModel();
        for (auto it = quitar.rbegin(); it != quitar.rend(); ++it)
            m_todas.erase(m_todas.begin() + *it);
        for (auto &e : llegadas)
            m_todas.push_back(std::move(e));
        const bool esperar = necesitaDetalles();
        if (!esperar)
            ordenarTodo();
        rehacerVista();
        endResetModel();
        Q_EMIT totalChanged();
    } else {
        // Uno por uno, sin mover lo que estás viendo (la vista compensa lo que entra arriba)
        for (auto it = quitar.rbegin(); it != quitar.rend(); ++it) {
            beginRemoveRows(QModelIndex(), *it, *it);
            m_todas.erase(m_todas.begin() + *it);
            rehacerVista();
            endRemoveRows();
        }
        for (auto &e : llegadas) {
            const auto donde = std::upper_bound(m_todas.begin(), m_todas.end(), e,
                                                [this](const Entrada &a, const Entrada &b) { return menor(a, b); });
            const int fila = int(donde - m_todas.begin());
            beginInsertRows(QModelIndex(), fila, fila);
            m_todas.insert(donde, std::move(e));
            rehacerVista();
            endInsertRows();
            Q_EMIT llegaron(fila, 1);
        }
        Q_EMIT totalChanged();
    }
    m_contados = int(m_todas.size());
    Q_EMIT contadosChanged();
    m_apagarNuevos.start();
    empezarDetalles();
    revisarPorElegir();
}

void ModeloCarpeta::leerEquipo()
{
    beginResetModel();
    m_todas.clear();
    Entrada disco;
    disco.id = m_sigId++;
    disco.nombre = QStringLiteral("Disco del equipo");
    disco.destino = QStringLiteral("/");
    disco.iconoFijo = QStringLiteral("drive-harddisk");
    disco.carpeta = true;
    disco.detalles = true;
    const QStorageInfo casa(QDir::homePath());
    disco.tamano = casa.bytesTotal();
    m_todas.push_back(disco);
    for (const QStorageInfo &v : QStorageInfo::mountedVolumes()) {
        const QString r = v.rootPath();
        if (!v.isValid() || !v.isReady() || !(r.startsWith(QLatin1String("/run/media/")) || r.startsWith(QLatin1String("/media/"))))
            continue;
        // Las carpetas compartidas de la máquina virtual (VirtualBox) no son discos
        if (v.fileSystemType() == "vboxsf")
            continue;
        Entrada u;
        u.id = m_sigId++;
        u.nombre = v.displayName().isEmpty() ? QFileInfo(r).fileName() : v.displayName();
        u.destino = r;
        u.iconoFijo = QStringLiteral("drive-removable-media-usb");
        u.carpeta = true;
        u.detalles = true;
        u.tamano = v.bytesTotal();
        m_todas.push_back(u);
    }
    rehacerVista();
    endResetModel();
    m_existe = true;
    m_detallesListos = true;
    m_contados = int(m_todas.size());
    Q_EMIT contadosChanged();
    Q_EMIT totalChanged();
    setEstado(false, true, false);
    Q_EMIT estadoChanged();
    Q_EMIT ordenado(false);
}

// --- Elegir ---------------------------------------------------------------------------------------

void ModeloCarpeta::avisarEleccion()
{
    if (!m_vista.empty())
        Q_EMIT dataChanged(index(0), index(int(m_vista.size()) - 1), {Elegido});
    Q_EMIT eleccionChanged();
}

void ModeloCarpeta::limpiarEleccion()
{
    m_ancla = -1;
    m_base.clear();
    if (m_elegidos.isEmpty())
        return;
    m_elegidos.clear();
    Q_EMIT eleccionChanged();       // las filas se rehacen con el cambio de carpeta
}

void ModeloCarpeta::elegir(int fila, int modo)
{
    if (fila < 0 || fila >= int(m_vista.size()))
        return;
    const int id = m_todas[m_vista[fila]].id;
    if (modo == 0) {
        m_elegidos.clear();
        m_elegidos.insert(id);
        m_ancla = id;
    } else if (modo == 1) {
        if (!m_elegidos.remove(id))
            m_elegidos.insert(id);
        m_ancla = id;
    } else {
        const int pos = m_ancla >= 0 ? m_posDe.value(m_ancla, -1) : -1;
        int desde = -1;
        if (pos >= 0) {
            for (int i = 0; i < int(m_vista.size()); ++i) {
                if (m_vista[i] == pos) {
                    desde = i;
                    break;
                }
            }
        }
        if (desde < 0) {
            desde = fila;
            m_ancla = id;
        }
        if (modo == 2)
            m_elegidos.clear();
        for (int i = std::min(desde, fila); i <= std::max(desde, fila); ++i)
            m_elegidos.insert(m_todas[m_vista[i]].id);
    }
    avisarEleccion();
}

void ModeloCarpeta::elegirTodo()
{
    m_elegidos.clear();
    for (int i : m_vista)
        m_elegidos.insert(m_todas[i].id);
    avisarEleccion();
}

void ModeloCarpeta::elegirNada()
{
    if (m_elegidos.isEmpty())
        return;
    m_elegidos.clear();
    avisarEleccion();
}

void ModeloCarpeta::guardarBase()
{
    m_base = m_elegidos;
}

void ModeloCarpeta::elegirFilas(const QList<int> &filas, bool base)
{
    QSet<int> nuevos = base ? m_base : QSet<int>();
    for (int f : filas) {
        if (f >= 0 && f < int(m_vista.size()))
            nuevos.insert(m_todas[m_vista[f]].id);
    }
    if (nuevos == m_elegidos)
        return;
    m_elegidos = nuevos;
    avisarEleccion();
}

QStringList ModeloCarpeta::rutasElegidas() const
{
    QStringList r;
    for (int i = 0; i < int(m_vista.size()); ++i) {
        if (m_elegidos.contains(m_todas[m_vista[i]].id))
            r.append(rutaDe(i));
    }
    return r;
}

int ModeloCarpeta::primeraElegida() const
{
    for (int i = 0; i < int(m_vista.size()); ++i) {
        if (m_elegidos.contains(m_todas[m_vista[i]].id))
            return i;
    }
    return -1;
}

bool ModeloCarpeta::estaElegida(int fila) const
{
    return fila >= 0 && fila < int(m_vista.size()) && m_elegidos.contains(m_todas[m_vista[fila]].id);
}

QVariantMap ModeloCarpeta::info(int fila) const
{
    if (fila < 0 || fila >= int(m_vista.size()))
        return {};
    const QModelIndex i = index(fila);
    QVariantMap m;
    const auto roles = roleNames();
    for (auto it = roles.constBegin(); it != roles.constEnd(); ++it)
        m.insert(QString::fromLatin1(it.value()), data(i, it.key()));
    return m;
}

void ModeloCarpeta::elegirAlLlegar(const QString &nombre, bool nombrar)
{
    m_porElegir = nombre;
    m_porNombrar = nombrar;
    revisarPorElegir();
}

void ModeloCarpeta::revisarPorElegir()
{
    if (m_porElegir.isEmpty())
        return;
    const int fila = filaDe(m_porElegir);
    if (fila < 0)
        return;
    const bool nombrar = m_porNombrar;
    m_porElegir.clear();
    m_porNombrar = false;
    elegir(fila, 0);
    Q_EMIT irAFila(fila);
    if (nombrar)
        Q_EMIT paraNombrar(fila);
}

void ModeloCarpeta::refrescar()
{
    m_esperaCambio.start(0);
}
