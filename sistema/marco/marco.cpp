/*
 * Borealis OS · El marco de las ventanas (ficha os-ventanas v1 § 2, § 3 y § 7; el prototipo manda).
 * - Radio 16, borde de 1 px (blanco 12 %; activa 20 %) y sombra (activa más honda).
 * - Barra de título de 48 (Compacto 40), la misma altura que la cabecera de nuestras apps
 *   (os-cabecera-borealis v1.1 § 0). Icono (22) + título en Montserrat 13/600, con "…".
 * - Píldora de controles: Minimizar · Maximizar (o Restaurar) · Cerrar, con su etiqueta emergente.
 *   Se dibuja con sistema/comun/pildora.h: el mismo código que la cabecera de nuestras apps.
 * - Inactiva: lo de la barra de título al 50 %. Maximizada: sin radio ni borde.
 * - Clic derecho en la barra: el menú de Borealis.
 */
#include <KDecoration3/DecoratedWindow>
#include <KDecoration3/Decoration>
#include <KDecoration3/DecorationButton>
#include <KDecoration3/DecorationSettings>
#include <KDecoration3/DecorationShadow>
#include <KPluginFactory>

#include <QAction>
#include <QCoreApplication>
#include <QCursor>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QRegion>
#include <QHoverEvent>
#include <QMenu>
#include <QMouseEvent>
#include <QPaintEvent>
#include <QPainter>
#include <QPainterPath>
#include <QPointer>
#include <QSettings>
#include <QStandardPaths>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QTimer>

#include <cmath>
#include <vector>

#include "pildora.h"

using namespace KDecoration3;

namespace Borealis
{

// Colores del sistema de diseño
static const QColor kNova(0xFF, 0x6F, 0x6F);
static const QColor kNight(0x17, 0x15, 0x19);
static const QColor kEncima(0x3C, 0x34, 0x48);
static const QColor kMenu(0x2A, 0x24, 0x30);
static const QColor kLily(0xB7, 0x9C, 0xFE);
static const qreal kRadio = 16;

using Pildora::Medidas;
using Pildora::medidas;
using Pildora::leerCompacto;

// Atajos de KWin (acomodar, mover a otro Espacio). Siempre sin esperar: KWin es quien responde.
static void atajo(const QString &nombre)
{
    QDBusMessage m = QDBusMessage::createMethodCall(QStringLiteral("org.kde.kglobalaccel"),
                                                    QStringLiteral("/component/kwin"),
                                                    QStringLiteral("org.kde.kglobalaccel.Component"),
                                                    QStringLiteral("invokeShortcut"));
    m << nombre;
    QDBusConnection::sessionBus().asyncCall(m);
}

// --- Grosor del texto (os-parche-grosor-texto; Ajustes › Accesibilidad) ----------------------------
// Lo guarda Borealis.Texto en ~/.config/borealis-textorc ([Texto] grosor). Aquí se lee y se mira el
// archivo para cambiar al instante: el título de la barra y las etiquetas van en la columna de botones
// (Ligero 500 · Regular 600 · Negrita 700); las filas del menú, en la de contenido (300 · 400 · 700).
class VigiaTexto : public QObject
{
    Q_OBJECT
public:
    static VigiaTexto *uno()
    {
        static VigiaTexto *v = new VigiaTexto(qApp);
        return v;
    }
    QFont::Weight boton() const { return m_nivel == 0 ? QFont::Medium : m_nivel == 2 ? QFont::Bold : QFont::DemiBold; }
    QFont::Weight contenido() const { return m_nivel == 0 ? QFont::Light : m_nivel == 2 ? QFont::Bold : QFont::Normal; }
Q_SIGNALS:
    void cambio();

private:
    explicit VigiaTexto(QObject *padre)
        : QObject(padre)
    {
        connect(&m_vigia, &QFileSystemWatcher::fileChanged, this, &VigiaTexto::leer);
        connect(&m_vigia, &QFileSystemWatcher::directoryChanged, this, &VigiaTexto::leer);
        leer();
    }
    static QString archivo()
    {
        return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/borealis-textorc");
    }
    void leer()
    {
        const QString carpeta = QFileInfo(archivo()).absolutePath();
        if (!m_vigia.directories().contains(carpeta))
            m_vigia.addPath(carpeta);
        if (QFileInfo::exists(archivo()) && !m_vigia.files().contains(archivo()))
            m_vigia.addPath(archivo());
        QSettings s(archivo(), QSettings::IniFormat);
        const QString n = s.value(QStringLiteral("Texto/grosor"), QStringLiteral("regular")).toString();
        const int nivel = n == QLatin1String("ligero") ? 0 : n == QLatin1String("negrita") ? 2 : 1;
        if (nivel == m_nivel)
            return;
        m_nivel = nivel;
        Q_EMIT cambio();
    }
    int m_nivel = 1;
    QFileSystemWatcher m_vigia;
};

static QFont fuente(const QString &familia, int tamano, QFont::Weight peso)
{
    QFont f(familia);
    f.setPixelSize(tamano);
    f.setWeight(peso);
    return f;
}

// --- Sombra -------------------------------------------------------------------------------
// Desenfoque gaussiano aproximado con tres pasadas de caja (solo el canal alfa).
static void cajaH(std::vector<float> &a, std::vector<float> &b, int w, int h, int r)
{
    const float k = 1.0f / (2 * r + 1);
    for (int y = 0; y < h; ++y) {
        const float *f = &a[y * w];
        float *d = &b[y * w];
        float s = 0;
        for (int x = -r; x <= r; ++x)
            s += (x >= 0 && x < w) ? f[x] : 0;
        for (int x = 0; x < w; ++x) {
            d[x] = s * k;
            const int sale = x - r, entra = x + r + 1;
            if (sale >= 0)
                s -= f[sale];
            if (entra < w)
                s += f[entra];
        }
    }
}
static void cajaV(std::vector<float> &a, std::vector<float> &b, int w, int h, int r)
{
    const float k = 1.0f / (2 * r + 1);
    for (int x = 0; x < w; ++x) {
        float s = 0;
        for (int y = -r; y <= r; ++y)
            s += (y >= 0 && y < h) ? a[y * w + x] : 0;
        for (int y = 0; y < h; ++y) {
            b[y * w + x] = s * k;
            const int sale = y - r, entra = y + r + 1;
            if (sale >= 0)
                s -= a[sale * w + x];
            if (entra < h)
                s += a[entra * w + x];
        }
    }
}
static void desenfocar(QImage &img, qreal sigma)
{
    const int w = img.width(), h = img.height();
    std::vector<float> a(w * h), b(w * h);
    for (int y = 0; y < h; ++y) {
        const QRgb *l = reinterpret_cast<const QRgb *>(img.constScanLine(y));
        for (int x = 0; x < w; ++x)
            a[y * w + x] = qAlpha(l[x]);
    }
    const int n = 3;
    const double ideal = std::sqrt(12.0 * sigma * sigma / n + 1);
    int wl = int(std::floor(ideal));
    if (wl % 2 == 0)
        --wl;
    const int wu = wl + 2;
    const int m = int(std::round((12.0 * sigma * sigma - n * wl * wl - 4.0 * n * wl - 3.0 * n) / (-4.0 * wl - 4)));
    for (int i = 0; i < n; ++i) {
        const int r = ((i < m ? wl : wu) - 1) / 2;
        cajaH(a, b, w, h, r);
        cajaV(b, a, w, h, r);
    }
    for (int y = 0; y < h; ++y) {
        QRgb *l = reinterpret_cast<QRgb *>(img.scanLine(y));
        for (int x = 0; x < w; ++x)
            l[x] = qRgba(0, 0, 0, qBound(0, int(std::lround(a[y * w + x])), 255));
    }
}

// Como el CSS "0 <desplazamiento>px <difuminado>px rgba(0,0,0,<opacidad>)"
static std::shared_ptr<DecorationShadow> crearSombra(int desplazamiento, int difuminado, qreal opacidad)
{
    const int caja = 2 * difuminado + 2 * int(kRadio) + 2;
    const int lado = difuminado;
    const int arriba = std::max(0, difuminado - desplazamiento);
    const int abajo = difuminado + desplazamiento;
    QImage img(lado + caja + lado, arriba + caja + abajo, QImage::Format_ARGB32_Premultiplied);
    img.fill(Qt::transparent);
    {
        QPainter p(&img);
        p.setRenderHint(QPainter::Antialiasing);
        p.setPen(Qt::NoPen);
        p.setBrush(QColor(0, 0, 0, int(255 * opacidad)));
        p.drawRoundedRect(QRectF(lado, arriba + desplazamiento, caja, caja), kRadio, kRadio);
    }
    desenfocar(img, difuminado / 2.0);
    {
        // Lo que queda debajo de la ventana no se pinta (para las ventanas con transparencia)
        QPainter p(&img);
        p.setRenderHint(QPainter::Antialiasing);
        p.setCompositionMode(QPainter::CompositionMode_DestinationOut);
        p.setPen(Qt::NoPen);
        p.setBrush(Qt::black);
        p.drawRoundedRect(QRectF(lado, arriba, caja, caja), kRadio, kRadio);
    }
    auto s = std::make_shared<DecorationShadow>();
    s->setPadding(QMarginsF(lado, arriba, lado, abajo));
    s->setInnerShadowRect(QRectF(lado + caja / 2.0, arriba + caja / 2.0, 1, 1));
    s->setShadow(img);
    return s;
}
static std::shared_ptr<DecorationShadow> sombra(bool activa)
{
    static std::shared_ptr<DecorationShadow> sActiva, sInactiva;
    if (activa) {
        if (!sActiva)
            sActiva = crearSombra(30, 80, 0.62);
        return sActiva;
    }
    if (!sInactiva)
        sInactiva = crearSombra(18, 44, 0.45);
    return sInactiva;
}

// --- Menú de Borealis ------------------------------------------------------------------------
// Píldoras de 38, radio 20, fondo #2A2430, borde blanco 14 %; ratón encima #3C3448;
// los atajos a la derecha en 12 px al 50 % (prototipo).
class Menu : public QMenu
{
public:
    explicit Menu(QWidget *padre = nullptr)
        : QMenu(padre)
    {
        setWindowFlags(windowFlags() | Qt::FramelessWindowHint | Qt::NoDropShadowWindowHint);
        setAttribute(Qt::WA_TranslucentBackground);
        // Sin la sombra que el estilo de Plasma (Breeze) le pone a todo menú: la sombra es la nuestra
        setProperty("_KDE_NET_WM_SKIP_SHADOW", true);
        setFont(fuente(QStringLiteral("Montserrat"), 14, VigiaTexto::uno()->contenido()));
        setStyleSheet(QStringLiteral(
            // margen alrededor para dibujar la sombra (respuestas de diseño, 2026-11-30)
            "QMenu { background: transparent; border: none; padding: 8px; margin: 22px 26px 40px 26px; }"
            "QMenu::item { padding: 10px 14px; min-width: 150px; }"
            "QMenu::separator { height: 13px; }"));
    }

protected:
    void paintEvent(QPaintEvent *) override
    {
        QPainter p(this);
        p.setRenderHint(QPainter::Antialiasing);
        // El menú va dentro del margen (calculado desde sus opciones, para que calce siempre);
        // alrededor, la sombra de las etiquetas: 0 12 32 negro 65 %, desenfocada de verdad
        QRect opciones;
        for (QAction *a : actions()) {
            if (a->isVisible())
                opciones = opciones.united(actionGeometry(a));
        }
        const QRectF caja = QRectF(opciones).adjusted(-8, -8, 8, 8).adjusted(0.5, 0.5, -0.5, -0.5);
        if (m_sombra.size() != size() || m_cajaSombra != caja) {
            m_cajaSombra = caja;
            m_sombra = QImage(size(), QImage::Format_ARGB32_Premultiplied);
            m_sombra.fill(Qt::transparent);
            QPainter ps(&m_sombra);
            ps.setRenderHint(QPainter::Antialiasing);
            ps.setPen(Qt::NoPen);
            ps.setBrush(QColor(0, 0, 0, int(255 * 0.65)));
            ps.drawRoundedRect(caja.translated(0, 12), 20, 20);
            ps.end();
            desenfocar(m_sombra, 16);
        }
        p.drawImage(0, 0, m_sombra);
        p.setPen(QPen(QColor(255, 255, 255, 36), 1));
        p.setBrush(kMenu);
        p.drawRoundedRect(caja, 20, 20);
        const QFont chica = fuente(QStringLiteral("Montserrat"), 12, VigiaTexto::uno()->contenido());
        for (QAction *a : actions()) {
            const QRect g = actionGeometry(a);
            if (!a->isVisible() || g.isEmpty())
                continue;
            if (a->isSeparator()) {
                p.setPen(Qt::NoPen);
                p.setBrush(QColor(255, 255, 255, 31));
                p.drawRect(QRectF(g.left() + 10, g.center().y(), g.width() - 20, 1));
                continue;
            }
            const QRectF f(g);
            if (a == activeAction() && a->isEnabled()) {
                p.setPen(Qt::NoPen);
                p.setBrush(kEncima);
                p.drawRoundedRect(f, f.height() / 2, f.height() / 2);
            }
            const QStringList partes = a->text().split(QLatin1Char('\t'));
            p.setFont(font());
            p.setPen(a->isEnabled() ? QColor(Qt::white) : QColor(255, 255, 255, 102));
            p.drawText(f.adjusted(14, 0, -14, 0), Qt::AlignVCenter | Qt::AlignLeft, partes.value(0));
            QString derecha = partes.value(1);
            QColor tinta(255, 255, 255, 128);
            if (a->menu()) {
                derecha = QStringLiteral("›");
            } else if (a->isCheckable() && a->isChecked()) {
                derecha = QStringLiteral("✓");
                tinta = kLily;
            }
            if (!derecha.isEmpty()) {
                p.setFont(chica);
                p.setPen(tinta);
                p.drawText(f.adjusted(14, 0, -14, 0), Qt::AlignVCenter | Qt::AlignRight, derecha);
            }
        }
    }

private:
    QImage m_sombra;
    QRectF m_cajaSombra;
};

// --- Etiqueta emergente: píldora #2A2430, borde Lily 65 %, Montserrat 13/600 (prototipo) -----------
class Etiqueta : public QWidget
{
public:
    Etiqueta()
    {
        setWindowFlags(Qt::ToolTip | Qt::FramelessWindowHint | Qt::WindowDoesNotAcceptFocus | Qt::NoDropShadowWindowHint);
        setAttribute(Qt::WA_TranslucentBackground);
        setProperty("_KDE_NET_WM_SKIP_SHADOW", true);
        setAttribute(Qt::WA_ShowWithoutActivating);
        setAttribute(Qt::WA_TransparentForMouseEvents);
        setFont(fuente(QStringLiteral("Montserrat"), 13, VigiaTexto::uno()->boton()));
    }
    void ponerTexto(const QString &t)
    {
        m_texto = t;
        const QFontMetricsF fm(font());
        resize(int(std::ceil(fm.horizontalAdvance(t))) + 30 + 2, int(std::ceil(fm.height())) + 16 + 2);
        update();
    }

protected:
    void paintEvent(QPaintEvent *) override
    {
        QPainter p(this);
        p.setRenderHint(QPainter::Antialiasing);
        const QRectF r = QRectF(rect()).adjusted(0.5, 0.5, -0.5, -0.5);
        QColor borde = kLily;
        borde.setAlphaF(0.65);
        p.setPen(QPen(borde, 1));
        p.setBrush(kMenu);
        p.drawRoundedRect(r, r.height() / 2, r.height() / 2);
        p.setPen(Qt::white);
        p.setFont(font());
        p.drawText(rect(), Qt::AlignCenter, m_texto);
    }

private:
    QString m_texto;
};

// --- Recados de la pieza de los grupos (script de KWin "borealis_acomodar") ---------------------
// El marco no sabe de grupos; la pieza de los grupos le avisa por D-Bus (dentro de KWin) qué dos
// ventanas forman el grupo, para mostrar "Mitad y mitad" en su menú (respuestas de diseño § 2.6).
static QStringList g_grupo;
class Recados : public QObject
{
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.borealis.Marco")
public:
    using QObject::QObject;
public Q_SLOTS:
    Q_SCRIPTABLE void grupo(const QString &izquierda, const QString &derecha)
    {
        g_grupo.clear();
        if (!izquierda.isEmpty() && !derecha.isEmpty())
            g_grupo = {izquierda, derecha};
    }
};
static void registrarRecados()
{
    static bool hecho = false;
    if (hecho)
        return;
    hecho = true;
    auto bus = QDBusConnection::sessionBus();
    if (!bus.objectRegisteredAt(QStringLiteral("/BorealisMarco")))
        bus.registerObject(QStringLiteral("/BorealisMarco"), new Recados(qApp), QDBusConnection::ExportScriptableSlots);
}

class Marco;

// --- Botones de la píldora ---------------------------------------------------------------------
class Boton : public DecorationButton
{
    Q_OBJECT
public:
    Boton(DecorationButtonType tipo, Decoration *marco)
        : DecorationButton(tipo, marco, marco)
    {
        // Sin la etiqueta de Plasma (en inglés y con otro estilo): Borealis pone la suya
        disconnect(this, &DecorationButton::hoveredChanged, this, nullptr);
        connect(this, &DecorationButton::hoveredChanged, this, [this] {
            update();
        });
    }
    QString etiqueta() const;
    void paint(QPainter *p, const QRectF &) override;

protected:
    void hoverEnterEvent(QHoverEvent *e) override;
    void hoverLeaveEvent(QHoverEvent *e) override;
    void mousePressEvent(QMouseEvent *e) override;
};

// --- El marco ----------------------------------------------------------------------------------
class Marco : public Decoration
{
    Q_OBJECT
public:
    explicit Marco(QObject *padre = nullptr, const QVariantList &args = QVariantList())
        : Decoration(padre, args)
    {
        m_reloj.setSingleShot(true);
        m_reloj.setInterval(350);
        connect(&m_reloj, &QTimer::timeout, this, &Marco::mostrarEtiqueta);
    }
    ~Marco() override
    {
        delete m_etiqueta;
    }

    bool init() override
    {
        registrarRecados();
        preguntarDesenfoque();
        m_compacto = leerCompacto();
        m_botones = {new Boton(DecorationButtonType::Minimize, this),
                     new Boton(DecorationButtonType::Maximize, this),
                     new Boton(DecorationButtonType::Close, this)};
        auto *w = window();
        connect(w, &DecoratedWindow::activeChanged, this, &Marco::alCambiarActiva);
        connect(w, &DecoratedWindow::captionChanged, this, [this] {
            update();
        });
        // Grosor del texto: el título cambia al instante
        connect(VigiaTexto::uno(), &VigiaTexto::cambio, this, [this] {
            update();
        });
        connect(w, &DecoratedWindow::iconChanged, this, [this] {
            update();
        });
        connect(w, &DecoratedWindow::maximizedChanged, this, &Marco::acomodar);
        connect(w, &DecoratedWindow::widthChanged, this, &Marco::acomodar);
        connect(w, &DecoratedWindow::minimizeableChanged, this, &Marco::acomodar);
        connect(w, &DecoratedWindow::maximizeableChanged, this, &Marco::acomodar);
        connect(w, &DecoratedWindow::closeableChanged, this, &Marco::acomodar);
        connect(settings().get(), &DecorationSettings::reconfigured, this, [this] {
            m_compacto = leerCompacto();
            preguntarDesenfoque();
            acomodar();
        });
        acomodar();
        alCambiarActiva();
        return true;
    }

    // Apps de Borealis con la cabecera compartida (/usr/share/borealis/comun/Cabecera.qml): el marco
    // no pone barra de título; conserva el radio, el borde, la sombra y los bordes para estirar.
    // Archivos y Ajustes (os-cabecera-borealis v1.1, 2026-12-03).
    bool sinBarra() const
    {
        const QString clase = window()->windowClass();
        return clase.contains(QLatin1String("org.borealis.archivos"), Qt::CaseInsensitive)
            || clase.contains(QLatin1String("org.borealis.ajustes"), Qt::CaseInsensitive)
            || clase.contains(QLatin1String("org.borealis.conoce"), Qt::CaseInsensitive);
    }

    // Respuestas de diseño § 1: la barra de título y el fondo son una sola pieza.
    // Nuestras apps: la barra copia su fondo translúcido (92 %; maximizada 97 %; sin desenfoque 100 %)
    // y se desenfoca igual. Terceros: opaca, en el fondo de ventana del esquema (#171519).
    bool appBorealis() const
    {
        return window()->windowClass().contains(QLatin1String("org.borealis"), Qt::CaseInsensitive);
    }
    QColor fondoBarra() const
    {
        if (!appBorealis())
            return window()->color(ColorGroup::Active, ColorRole::TitleBar);
        const qreal alfa = !m_desenfoque ? 1.0 : window()->isMaximized() ? 0.97 : 0.92;
        return QColor(23, 21, 25, int(std::round(alfa * 255)));
    }
    // ¿KWin está desenfocando? (en la máquina virtual no): se pregunta sin esperar
    void preguntarDesenfoque()
    {
        QDBusMessage m = QDBusMessage::createMethodCall(QStringLiteral("org.kde.KWin"), QStringLiteral("/Effects"),
                                                        QStringLiteral("org.kde.kwin.Effects"), QStringLiteral("isEffectLoaded"));
        m << QStringLiteral("blur");
        auto *mirar = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(m), this);
        connect(mirar, &QDBusPendingCallWatcher::finished, this, [this](QDBusPendingCallWatcher *c) {
            QDBusPendingReply<bool> r = *c;
            const bool hay = !r.isError() && r.value();
            if (r.isError())
                qWarning("borealis-marco: no se supo si hay desenfoque: %s", qPrintable(r.error().message()));
            c->deleteLater();
            if (hay != m_desenfoque) {
                m_desenfoque = hay;
                acomodar();
            }
        });
    }

    // 🆕 (2026-11-29) Todas las ventanas, nuestras y de terceros, igual: icono + título en Montserrat 13/600
    bool propia() const
    {
        return false;
    }

    void paint(QPainter *p, const QRectF &) override
    {
        if (sinBarra())
            return;
        auto *w = window();
        const bool max = w->isMaximized();
        const Medidas md = medidas(m_compacto);
        const QRectF barra(0, 0, size().width(), md.barra);

        p->save();
        p->setRenderHint(QPainter::Antialiasing);
        p->setPen(Qt::NoPen);
        p->setBrush(fondoBarra());
        if (max) {
            p->drawRect(barra);
        } else {
            QPainterPath forma;
            forma.moveTo(barra.left(), barra.bottom());
            forma.lineTo(barra.left(), barra.top() + kRadio);
            forma.arcTo(QRectF(barra.left(), barra.top(), 2 * kRadio, 2 * kRadio), 180, -90);
            forma.lineTo(barra.right() - kRadio, barra.top());
            forma.arcTo(QRectF(barra.right() - 2 * kRadio, barra.top(), 2 * kRadio, 2 * kRadio), 90, -90);
            forma.lineTo(barra.right(), barra.bottom());
            forma.closeSubpath();
            p->drawPath(forma);
        }

        // Inactiva: lo de la barra de título al 50 %
        if (!w->isActive())
            p->setOpacity(0.5);

        qreal x = 14;
        const qreal limite = m_pastilla.left() - 10;
        if (propia()) {
            p->setFont(fuente(QStringLiteral("Gloock"), 18, QFont::Normal));
        } else {
            const QPixmap icono = w->icon().pixmap(QSize(22, 22), p->device() ? p->device()->devicePixelRatioF() : 1.0);
            p->drawPixmap(QRectF(x, (md.barra - 22) / 2, 22, 22), icono, QRectF(icono.rect()));
            x += 22 + 10;
            p->setFont(fuente(QStringLiteral("Montserrat"), 13, VigiaTexto::uno()->boton()));
        }
        if (limite > x) {
            const QString texto = QFontMetricsF(p->font()).elidedText(w->caption(), Qt::ElideRight, limite - x);
            p->setPen(Qt::white);
            p->drawText(QRectF(x, 0, limite - x, md.barra), Qt::AlignVCenter | Qt::AlignLeft, texto);
        }

        // Píldora de controles
        Pildora::pintarFondo(p, m_pastilla);
        for (Boton *b : std::as_const(m_botones)) {
            if (b->isVisible())
                b->paint(p, b->geometry());
        }
        p->restore();
    }

    // Etiqueta emergente (píldora) sobre el botón
    void pedirEtiqueta(Boton *b, const QPointF &posicion)
    {
        const QRectF g = b->geometry();
        const QPointF cursor = QCursor::pos();
        m_dueno = b;
        m_texto = b->etiqueta();
        m_anclaX = cursor.x() - (posicion.x() - g.center().x());
        m_anclaArriba = cursor.y() - (posicion.y() - g.top());
        m_anclaAbajo = cursor.y() - (posicion.y() - g.bottom());
        m_reloj.start();
    }
    // Plasma avisa a los botones de izquierda a derecha: al volver hacia la izquierda, el "te fuiste"
    // del botón anterior llega después del "llegaste" del nuevo. Cada botón solo esconde su etiqueta.
    void esconderEtiqueta(Boton *quien = nullptr)
    {
        if (quien && quien != m_dueno)
            return;
        m_dueno = nullptr;
        m_reloj.stop();
        if (m_etiqueta)
            m_etiqueta->hide();
    }

protected:
    void mousePressEvent(QMouseEvent *e) override
    {
        esconderEtiqueta();
        if (e->button() == Qt::RightButton && titleBar().contains(e->position())) {
            bool sobreBoton = false;
            for (Boton *b : std::as_const(m_botones))
                sobreBoton = sobreBoton || (b->isVisible() && b->contains(e->position()));
            if (!sobreBoton) {
                const QPointF donde = e->position();
                // KWin primero activa la ventana (para que los atajos actúen sobre ella)
                QTimer::singleShot(0, this, [this, donde] {
                    abrirMenu(donde);
                });
                e->setAccepted(false);
                return;
            }
        }
        Decoration::mousePressEvent(e);
    }

private:
    void alCambiarActiva()
    {
        const bool activa = window()->isActive();
        setShadow(sombra(activa));
        // Se vuelve a preguntar si hay desenfoque: si la primera respuesta llegó mal, la barra de
        // título quedaba opaca y se veía una línea contra el fondo traslúcido de la app
        if (activa && appBorealis())
            preguntarDesenfoque();
        acomodar();
    }

    void acomodar()
    {
        auto *w = window();
        const Medidas md = medidas(m_compacto);
        const bool max = w->isMaximized();
        const bool sin = sinBarra();
        const qreal alto = sin ? 0 : md.barra;
        setBorders(QMarginsF(0, alto, 0, 0));
        setResizeOnlyBorders(max ? QMarginsF() : QMarginsF(6, 6, 6, 6));
        setTitleBar(QRectF(0, 0, w->width(), alto));
        // El desenfoque de nuestras apps cubre la ventana entera: también la barra de título
        setBlurRegion(appBorealis() && m_desenfoque && alto > 0 ? QRegion(0, 0, int(std::ceil(w->width())), int(alto)) : QRegion());
        setBorderRadius(max ? BorderRadius() : BorderRadius(kRadio));
        setBorderOutline(max ? BorderOutline()
                             : BorderOutline(1, QColor(255, 255, 255, w->isActive() ? 51 : 31), BorderRadius(kRadio)));

        m_botones[0]->setVisible(!sin && w->isMinimizeable());
        m_botones[1]->setVisible(!sin && w->isMaximizeable());
        m_botones[2]->setVisible(!sin && w->isCloseable());
        int visibles = 0;
        for (Boton *b : std::as_const(m_botones))
            visibles += b->isVisible() ? 1 : 0;
        const qreal ancho = Pildora::anchoPara(visibles, m_compacto);
        m_pastilla = QRectF(w->width() - 10 - ancho, (md.barra - md.pastilla) / 2, ancho, md.pastilla);
        qreal x = m_pastilla.left() + 3;
        for (Boton *b : std::as_const(m_botones)) {
            if (!b->isVisible())
                continue;
            b->setGeometry(QRectF(x, m_pastilla.top() + (md.pastilla - md.boton) / 2, md.ancho, md.boton));
            x += md.ancho;
        }
        update();
    }

    void mostrarEtiqueta()
    {
        if (!m_etiqueta)
            m_etiqueta = new Etiqueta;
        m_etiqueta->ponerTexto(m_texto);
        const int alto = m_etiqueta->height();
        qreal y = m_anclaArriba - alto - 8;
        if (y < 6)
            y = m_anclaAbajo + 8;
        m_etiqueta->move(QPoint(int(m_anclaX - m_etiqueta->width() / 2.0), int(y)));
        m_etiqueta->show();
    }

    void abrirMenu(const QPointF &donde)
    {
        auto *w = window();
        auto *menu = new Menu;
        connect(menu, &QMenu::aboutToHide, menu, &QObject::deleteLater);

        QAction *a = menu->addAction(QStringLiteral("Minimizar"), this, &Decoration::requestMinimize);
        a->setEnabled(w->isMinimizeable());
        a = menu->addAction(w->isMaximized() ? QStringLiteral("Restaurar") : QStringLiteral("Maximizar"), this, [this] {
            requestToggleMaximization(Qt::LeftButton);
        });
        a->setEnabled(w->isMaximizeable());
        menu->addSeparator();
        menu->addAction(QStringLiteral("Acomodar a la izquierda\tLogo ←"), this, [] {
            atajo(QStringLiteral("Window Quick Tile Left"));
        });
        menu->addAction(QStringLiteral("Acomodar a la derecha\tLogo →"), this, [] {
            atajo(QStringLiteral("Window Quick Tile Right"));
        });
        if (g_grupo.contains(w->caption())) {
            menu->addAction(QStringLiteral("Mitad y mitad"), this, [] {
                atajo(QStringLiteral("Borealis acomodar: mitad y mitad"));
            });
        }
        a = menu->addAction(QStringLiteral("Siempre encima"), this, &Decoration::requestToggleKeepAbove);
        a->setCheckable(true);
        a->setChecked(w->isKeepAbove());

        // Mover a otro Espacio: los Espacios que tenga la persona
        QSettings kwin(QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/kwinrc"),
                       QSettings::IniFormat);
        const int espacios = kwin.value(QStringLiteral("Desktops/Number"), 1).toInt();
        auto *sub = new Menu(menu);
        sub->setTitle(QStringLiteral("Mover a otro Espacio"));
        for (int i = 1; i <= espacios; ++i) {
            const QString nombre = kwin.value(QStringLiteral("Desktops/Name_%1").arg(i), QStringLiteral("Espacio %1").arg(i)).toString();
            sub->addAction(nombre, this, [i] {
                atajo(QStringLiteral("Window to Desktop %1").arg(i));
            });
        }
        QAction *mover = menu->addMenu(sub);
        mover->setEnabled(espacios > 1);

        menu->addSeparator();
        a = menu->addAction(QStringLiteral("Cerrar\tAlt F4"), this, &Decoration::requestClose);
        a->setEnabled(w->isCloseable());

        Positioner donde_;
        donde_.setAnchorRect(QRectF(donde, QSizeF(1, 1)));
        popup(donde_, menu);
    }

    bool m_compacto = false;
    bool m_desenfoque = false;
    QList<Boton *> m_botones;
    QRectF m_pastilla;
    QPointer<Etiqueta> m_etiqueta;
    QTimer m_reloj;
    QString m_texto;
    Boton *m_dueno = nullptr;
    qreal m_anclaX = 0, m_anclaArriba = 0, m_anclaAbajo = 0;
};

QString Boton::etiqueta() const
{
    switch (type()) {
    case DecorationButtonType::Minimize:
        return QStringLiteral("Minimizar");
    case DecorationButtonType::Maximize:
        return decoration()->window()->isMaximized() ? QStringLiteral("Restaurar") : QStringLiteral("Maximizar");
    default:
        return QStringLiteral("Cerrar");
    }
}

void Boton::paint(QPainter *p, const QRectF &)
{
    if (!isVisible())
        return;
    const Pildora::Boton tipo = type() == DecorationButtonType::Minimize ? Pildora::Minimizar
                              : type() == DecorationButtonType::Maximize ? Pildora::Maximizar
                                                                         : Pildora::Cerrar;
    Pildora::pintarBoton(p, geometry(), tipo, isHovered(), isPressed(), decoration()->window()->isMaximized());
}

void Boton::hoverEnterEvent(QHoverEvent *e)
{
    DecorationButton::hoverEnterEvent(e);
    // Al entrar a la barra, Plasma avisa a todos los botones: solo cuenta el que tiene el ratón encima
    if (!isHovered())
        return;
    if (auto *m = qobject_cast<Marco *>(decoration()))
        m->pedirEtiqueta(this, e->position());
}
void Boton::hoverLeaveEvent(QHoverEvent *e)
{
    DecorationButton::hoverLeaveEvent(e);
    if (auto *m = qobject_cast<Marco *>(decoration()))
        m->esconderEtiqueta(this);
}
void Boton::mousePressEvent(QMouseEvent *e)
{
    if (auto *m = qobject_cast<Marco *>(decoration()))
        m->esconderEtiqueta();
    DecorationButton::mousePressEvent(e);
}

} // namespace Borealis

K_PLUGIN_FACTORY_WITH_JSON(BorealisMarcoFabrica, "metadata.json", registerPlugin<Borealis::Marco>();)

#include "marco.moc"
