#!/usr/bin/env python3
"""Genera el arte de Borealis OS a partir de la marca (docs/marca/) y los tokens del sistema de diseño.

Uso: generar.py <carpeta docs/marca> <carpeta de salida>
Corre dentro de la etapa "arte" del Containerfile (Fedora con Pillow, NumPy y rsvg-convert).
"""
import os
import re
import subprocess
import sys

import numpy as np
from PIL import Image

MARCA, SALIDA = sys.argv[1], sys.argv[2]
ISOTIPO = os.path.join(MARCA, "borealis-isotipo.svg")
FAVICON = os.path.join(MARCA, "borealis-isotipo-favicon.svg")

# Tokens (docs/sistema-de-diseno/tokens.json)
NIGHT_GROUND = (0x1B, 0x17, 0x20)
# Fondo aurora, de abajo hacia arriba (en CSS el primero de la lista queda encima):
# (centro x, centro y), parada, color, opacidad
AURORA = [
    ((0.70, 0.95), 0.42, (0xFE, 0x95, 0x65), 0.30),  # aurora-melon
    ((0.88, 0.22), 0.42, (0xE9, 0x97, 0x94), 0.50),  # aurora-peach
    ((0.18, 0.12), 0.46, (0xB7, 0x9C, 0xFE), 0.40),  # aurora-lily
]
TAMANOS_FONDO = [(1280, 800), (1366, 768), (1920, 1080), (1920, 1200),
                 (2560, 1440), (2560, 1600), (3440, 1440), (3840, 2160)]


def ruta(*partes):
    f = os.path.join(SALIDA, *partes)
    os.makedirs(os.path.dirname(f), exist_ok=True)
    return f


def a_lo_ancho(img, ancho):
    alto = round(img.height * ancho / img.width)
    return img.resize((ancho, alto), Image.LANCZOS)


def aurora(ancho, alto, semilla=7):
    """Igual que el CSS del sistema de diseño: radial-gradient(circle at X Y, color, transparent N%)."""
    y, x = np.mgrid[0:alto, 0:ancho].astype(np.float32) + 0.5
    img = np.empty((alto, ancho, 3), np.float32)
    img[:] = np.array(NIGHT_GROUND, np.float32)
    for (fx, fy), parada, color, opacidad in AURORA:
        cx, cy = fx * ancho, fy * alto
        # "circle" sin tamaño = hasta la esquina más lejana
        radio = max(np.hypot(cx - px, cy - py) for px in (0, ancho) for py in (0, alto))
        a = opacidad * np.clip(1 - np.hypot(x - cx, y - cy) / (parada * radio), 0, 1)
        a = a[..., None]
        img = img * (1 - a) + np.array(color, np.float32) * a
    # Un poco de ruido para que el degradado no se vea en escalones
    rng = np.random.default_rng(semilla)
    ruido = rng.random((alto, ancho, 3), dtype=np.float32) - rng.random((alto, ancho, 3), dtype=np.float32)
    return Image.fromarray(np.clip(np.round(img + ruido), 0, 255).astype(np.uint8), "RGB")


# --- Isotipo Fusión (docs/fichas/os-parche-marca.md) ---
def render(svg, ancho, destino):
    subprocess.run(["rsvg-convert", "-w", str(ancho), "-h", str(ancho), "-o", destino, svg], check=True)
    return Image.open(destino).convert("RGBA")


logo = render(ISOTIPO, 2400, "/tmp/isotipo-grande.png")
logo = logo.crop(logo.getchannel("A").getbbox())
a_lo_ancho(logo, 512).save(ruta("usr/share/pixmaps/borealis-logo.png"))

# Iconos del sistema: de 24 en adelante el isotipo; 16 y 22 la versión favicon (sin Polaris).
# También como distributor-logo y start-here, y el SVG para que se vea nítido a cualquier escala.
for n in (16, 22, 24, 32, 48, 64, 128, 256, 512):
    fuente = render(FAVICON if n < 24 else ISOTIPO, n * 8, "/tmp/icono.png")
    fuente = fuente.resize((n, n), Image.LANCZOS)
    for nombre in ("borealis-logo", "distributor-logo", "start-here"):
        fuente.save(ruta(f"usr/share/icons/hicolor/{n}x{n}/apps/{nombre}.png"))
for nombre in ("borealis-logo", "distributor-logo", "start-here"):
    with open(ISOTIPO) as f, open(ruta(f"usr/share/icons/hicolor/scalable/apps/{nombre}.svg"), "w") as g:
        g.write(f.read())


# --- Arranque (Plymouth): la animación de espera, cuadro a cuadro (manual § 13) ---------
# Las tres luces suben desde el horizonte (cada una se descubre de abajo hacia arriba en 480 ms,
# curva de entrada; Lily 0 ms, Peach 120 ms, Melon 240 ms). Polaris aparece a los 500 ms con un
# solo brillo (0.4 → 1.35 → 1 en 700 ms). Quieto, y se desvanece al final para empezar otra vez.
# Bucle de 2,8 s a 30 cuadros por segundo.
def curva(x1, y1, x2, y2):
    def bezier(t, a, b):
        return 3 * a * t * (1 - t) ** 2 + 3 * b * t * t * (1 - t) + t ** 3

    def f(x):
        if x <= 0:
            return 0.0
        if x >= 1:
            return 1.0
        lo, hi = 0.0, 1.0
        for _ in range(40):
            t = (lo + hi) / 2
            if bezier(t, x1, x2) < x:
                lo = t
            else:
                hi = t
        return bezier((lo + hi) / 2, y1, y2)
    return f


entrada = curva(0.22, 1, 0.36, 1)
LADO = 400                     # cuadros nítidos hasta pantallas de 2560 de ancho
with open(ISOTIPO) as f:
    svg = f.read()
cabeza = svg[:svg.index(">") + 1]
luces = re.findall(r"<path [^>]*/>", svg)
polaris = re.findall(r"<circle [^>]*/>", svg)[0]
capas = []
for i, trazo in enumerate(luces):
    archivo = f"/tmp/luz-{i}.svg"
    with open(archivo, "w") as g:
        g.write(cabeza + trazo + "</svg>")
    capa = render(archivo, LADO, f"/tmp/luz-{i}.png")
    capas.append((capa, capa.getchannel("A").getbbox()))
with open("/tmp/polaris.svg", "w") as g:
    g.write(cabeza + polaris + "</svg>")
estrella = render("/tmp/polaris.svg", LADO, "/tmp/polaris.png")
ex, ey, ex2, ey2 = estrella.getchannel("A").getbbox()
estrella = estrella.crop((ex, ey, ex2, ey2))
centro = ((ex + ex2) / 2, (ey + ey2) / 2)
completo = render(ISOTIPO, LADO, "/tmp/completo.png")
x0, y0, x1, y1 = completo.getchannel("A").getbbox()
margen = round(LADO * 0.02)
recorte = (x0 - margen, y0 - margen, x1 + margen, y1 + margen)
completo.crop(recorte).save(ruta("usr/share/plymouth/themes/borealis/logo.png"))

CUADROS = 84                   # 2,8 s × 30
for k in range(CUADROS):
    t = k / 30
    lienzo = Image.new("RGBA", (LADO, LADO), (0, 0, 0, 0))
    for i, (capa, (cx0, cy0, cx1, cy1)) in enumerate(capas):
        p = entrada((t - i * 0.12) / 0.48)
        if p <= 0:
            continue
        corte = round(cy1 - p * (cy1 - cy0))         # se descubre de abajo hacia arriba
        lienzo.alpha_composite(capa.crop((0, corte, LADO, LADO)), (0, corte))
    q = (t - 0.5) / 0.7
    if q > 0:
        q = min(q, 1.0)
        escala = 0.4 + 0.95 * entrada(q / 0.5) if q < 0.5 else 1.35 - 0.35 * entrada((q - 0.5) / 0.5)
        brillo = min(1.0, q / 0.35)
        w = max(1, round(estrella.width * escala))
        e = estrella.resize((w, w), Image.LANCZOS)
        if brillo < 1:
            e.putalpha(e.getchannel("A").point(lambda v, b=brillo: round(v * b)))
        lienzo.alpha_composite(e, (round(centro[0] - w / 2), round(centro[1] - w / 2)))
    if t > 2.4:                                     # se desvanece para volver a empezar
        lienzo.putalpha(lienzo.getchannel("A").point(lambda v, f=(2.8 - t) / 0.4: round(v * f)))
    lienzo.crop(recorte).save(ruta(f"usr/share/plymouth/themes/borealis/cuadro-{k}.png"))

# --- Fondo Aurora ---
for ancho, alto in TAMANOS_FONDO:
    aurora(ancho, alto).save(ruta(f"usr/share/wallpapers/Aurora/contents/images/{ancho}x{alto}.jpg"),
                             quality=92, subsampling=0)
aurora(400, 250).save(ruta("usr/share/wallpapers/Aurora/contents/screenshot.png"))

# --- Vistas previas del aspecto "Borealis" ---
lnf = "usr/share/plasma/look-and-feel/org.borealis.desktop/contents/previews"
aurora(400, 225).save(ruta(lnf, "preview.png"))
aurora(1920, 1080).save(ruta(lnf, "fullscreenpreview.jpg"), quality=90)

print("Arte listo en", SALIDA)
