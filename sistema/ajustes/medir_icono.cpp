/*
 * Borealis OS · Medir el icono de una app de terceros (ficha os-iconos-terceros § 1–§ 3).
 * Uso: borealis-medir-icono <id de la app> [más ids…]
 * Para cada app escribe una línea JSON:
 *   {"id":"…","hay":true,"max":256,"brillo":0.61,"x":0.08,"y":0.1,"w":0.84,"h":0.8,"redondo":false}
 * - hay: si la app trae icono · max: el tamaño más grande que trae (512 si es vectorial)
 * - brillo: brillo medio de los píxeles que no son transparentes (0–1)
 * - x, y, w, h: el dibujo sin el aire transparente, en fracciones del icono
 * - redondo: el dibujo es casi un círculo (va un 6 % más grande)
 * Se calcula una vez por app; la Barra y Todas las apps guardan el resultado.
 */
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QIcon>
#include <QImage>
#include <QJsonDocument>
#include <QJsonObject>
#include <QPainter>
#include <QSettings>
#include <QStandardPaths>
#include <QTextStream>

#include <cmath>

static QStringList carpetasDeDatos()
{
    QStringList l = QStandardPaths::standardLocations(QStandardPaths::GenericDataLocation);
    l << QDir::homePath() + QStringLiteral("/.local/share/flatpak/exports/share")
      << QStringLiteral("/var/lib/flatpak/exports/share");
    return l;
}

// El nombre del icono que pide el .desktop de la app
static QString iconoDe(const QString &id)
{
    QString archivo = id.endsWith(QLatin1String(".desktop")) ? id : id + QStringLiteral(".desktop");
    for (const QString &c : carpetasDeDatos()) {
        const QString ruta = c + QStringLiteral("/applications/") + archivo;
        if (!QFile::exists(ruta))
            continue;
        QFile f(ruta);
        if (!f.open(QIODevice::ReadOnly | QIODevice::Text))
            continue;
        QTextStream t(&f);
        bool enEntrada = false;
        while (!t.atEnd()) {
            const QString linea = t.readLine().trimmed();
            if (linea.startsWith(QLatin1Char('[')))
                enEntrada = linea == QLatin1String("[Desktop Entry]");
            else if (enEntrada && linea.startsWith(QLatin1String("Icon=")))
                return linea.mid(5).trimmed();
        }
    }
    return id;      // sin .desktop: se prueba el id como nombre de icono
}

static QString temaDeIconos()
{
    // (la lista en su propia variable: recorrer "lista temporal << algo" la usa ya borrada)
    QStringList carpetas = QStandardPaths::standardLocations(QStandardPaths::GenericConfigLocation);
    carpetas << QStringLiteral("/etc/xdg");
    for (const QString &c : std::as_const(carpetas)) {
        QSettings s(c + QStringLiteral("/kdeglobals"), QSettings::IniFormat);
        const QString t = s.value(QStringLiteral("Icons/Theme")).toString();
        if (!t.isEmpty())
            return t;
    }
    return QStringLiteral("breeze-dark");
}

static QJsonObject medir(const QString &id)
{
    QJsonObject r;
    r[QStringLiteral("id")] = id;
    const QString nombre = iconoDe(id);
    QIcon icono;
    bool vectorial = false;
    if (QFileInfo(nombre).isAbsolute()) {
        icono = QIcon(nombre);
        vectorial = nombre.endsWith(QLatin1String(".svg")) || nombre.endsWith(QLatin1String(".svgz"));
    } else {
        icono = QIcon::fromTheme(nombre);
    }
    if (icono.isNull()) {
        r[QStringLiteral("hay")] = false;
        return r;
    }
    r[QStringLiteral("hay")] = true;
    int max = 0;
    const auto tamanos = icono.availableSizes();
    for (const QSize &t : tamanos)
        max = std::max(max, std::max(t.width(), t.height()));
    if (vectorial || tamanos.isEmpty())
        max = 512;
    r[QStringLiteral("max")] = max;

    const int lado = 128;
    QImage img(lado, lado, QImage::Format_ARGB32_Premultiplied);
    img.fill(Qt::transparent);
    {
        QPainter p(&img);
        icono.paint(&p, QRect(0, 0, lado, lado));
    }
    int x0 = lado, y0 = lado, x1 = -1, y1 = -1;
    double suma = 0, peso = 0;
    int llenos = 0;
    for (int y = 0; y < lado; ++y) {
        const QRgb *fila = reinterpret_cast<const QRgb *>(img.constScanLine(y));
        for (int x = 0; x < lado; ++x) {
            const int a = qAlpha(fila[x]);
            if (a < 24)
                continue;
            ++llenos;
            x0 = std::min(x0, x);
            y0 = std::min(y0, y);
            x1 = std::max(x1, x);
            y1 = std::max(y1, y);
            // el color viene premultiplicado: se divide por el alfa
            const double rr = qRed(fila[x]) * 255.0 / a, gg = qGreen(fila[x]) * 255.0 / a, bb = qBlue(fila[x]) * 255.0 / a;
            suma += (0.2126 * rr + 0.7152 * gg + 0.0722 * bb) / 255.0 * a;
            peso += a;
        }
    }
    if (x1 < 0) {
        r[QStringLiteral("hay")] = false;
        return r;
    }
    const double w = x1 - x0 + 1, h = y1 - y0 + 1;
    r[QStringLiteral("brillo")] = peso > 0 ? std::round(suma / peso * 100) / 100 : 1.0;
    r[QStringLiteral("x")] = x0 / double(lado);
    r[QStringLiteral("y")] = y0 / double(lado);
    r[QStringLiteral("w")] = w / lado;
    r[QStringLiteral("h")] = h / lado;
    // Casi un círculo: ocupa ~78 % de su recuadro, casi cuadrado y con las esquinas vacías
    const double relleno = llenos / (w * h);
    const auto esquinaVacia = [&](int cx, int cy) {
        const int t = std::max(2, int(w * 0.12));
        int n = 0;
        for (int y = cy; y < cy + t; ++y) {
            const QRgb *fila = reinterpret_cast<const QRgb *>(img.constScanLine(std::clamp(y, 0, lado - 1)));
            for (int x = cx; x < cx + t; ++x)
                n += qAlpha(fila[std::clamp(x, 0, lado - 1)]) >= 24 ? 1 : 0;
        }
        return n < t * t * 0.15;
    };
    const int t = std::max(2, int(w * 0.12));
    const bool redondo = std::abs(w - h) < std::max(w, h) * 0.08 && relleno > 0.68 && relleno < 0.86
        && esquinaVacia(x0, y0) && esquinaVacia(x1 - t + 1, y0) && esquinaVacia(x0, y1 - t + 1) && esquinaVacia(x1 - t + 1, y1 - t + 1);
    r[QStringLiteral("redondo")] = redondo;
    return r;
}

int main(int argc, char *argv[])
{
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QGuiApplication app(argc, argv);
    QStringList rutas = QIcon::themeSearchPaths();
    for (const QString &c : carpetasDeDatos())
        rutas << c + QStringLiteral("/icons");
    QIcon::setThemeSearchPaths(rutas);
    QIcon::setThemeName(temaDeIconos());
    QIcon::setFallbackThemeName(QStringLiteral("hicolor"));

    QTextStream salida(stdout);
    for (int i = 1; i < argc; ++i)
        salida << QJsonDocument(medir(QString::fromLocal8Bit(argv[i]))).toJson(QJsonDocument::Compact) << "\n";
    return 0;
}
