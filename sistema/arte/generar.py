#!/usr/bin/env python3
"""Genera el arte de Borealis OS a partir del logo y los tokens del sistema de diseño.

Uso: generar.py <borealis-logo.svg> <carpeta de salida>
Corre dentro de la etapa "arte" del Containerfile (Fedora con Pillow, NumPy y rsvg-convert).
"""
import os
import subprocess
import sys

import numpy as np
from PIL import Image

LOGO_SVG, SALIDA = sys.argv[1], sys.argv[2]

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


# --- Logo ---
grande = "/tmp/logo-grande.png"
subprocess.run(["rsvg-convert", "-w", "2400", "-o", grande, LOGO_SVG], check=True)
logo = Image.open(grande).convert("RGBA")
logo = logo.crop(logo.getchannel("A").getbbox())

a_lo_ancho(logo, 600).save(ruta("usr/share/plymouth/themes/borealis/logo.png"))
a_lo_ancho(logo, 512).save(ruta("usr/share/pixmaps/borealis-logo.png"))
for n in (16, 22, 24, 32, 48, 64, 128, 256, 512):
    lienzo = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    m = a_lo_ancho(logo, round(n * 0.92))
    lienzo.alpha_composite(m, ((n - m.width) // 2, (n - m.height) // 2))
    lienzo.save(ruta(f"usr/share/icons/hicolor/{n}x{n}/apps/borealis-logo.png"))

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
