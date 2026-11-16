#!/usr/bin/env python3
"""Genera los marcos de 9 piezas del estilo de Plasma "borealis".

Cada esquina lleva su relleno y su borde de 1 px DENTRO de la pieza (sin trazos que se salgan),
para que Plasma no la escale y no aparezcan rendijas entre piezas.
Uso: python3 herramientas/generar-marcos.py
"""
import os

TEMA = "sistema/raiz/usr/share/plasma/desktoptheme/borealis"


def marco(radio, opacidad, margenes, nota):
    r, e = radio, 2
    W = 2 * r + e
    i = r - 1  # radio interior del borde
    f = f'fill="#171519" fill-opacity="{opacidad}"'
    b = 'fill="#ffffff" fill-opacity="0.14"'
    piezas = {
        # esquinas: relleno (cuarto de círculo) + borde (anillo de 1 px), todo dentro de r × r
        "topleft": (f'<path d="M0 {r} A{r} {r} 0 0 1 {r} 0 V{r} Z" {f}/>'
                    f'<path d="M0 {r} A{r} {r} 0 0 1 {r} 0 V1 A{i} {i} 0 0 0 1 {r} Z" {b}/>'),
        "topright": (f'<path d="M{r+e} 0 A{r} {r} 0 0 1 {W} {r} H{r+e} Z" {f}/>'
                     f'<path d="M{r+e} 0 A{r} {r} 0 0 1 {W} {r} H{W-1} A{i} {i} 0 0 0 {r+e} 1 Z" {b}/>'),
        "bottomleft": (f'<path d="M0 {r+e} H{r} V{W} A{r} {r} 0 0 1 0 {r+e} Z" {f}/>'
                       f'<path d="M0 {r+e} H1 A{i} {i} 0 0 0 {r} {W-1} V{W} A{r} {r} 0 0 1 0 {r+e} Z" {b}/>'),
        "bottomright": (f'<path d="M{r+e} {r+e} H{W} A{r} {r} 0 0 1 {r+e} {W} Z" {f}/>'
                        f'<path d="M{W-1} {r+e} H{W} A{r} {r} 0 0 1 {r+e} {W} V{W-1} A{i} {i} 0 0 0 {W-1} {r+e} Z" {b}/>'),
        # bordes rectos
        "top": f'<rect x="{r}" y="0" width="{e}" height="{r}" {f}/><rect x="{r}" y="0" width="{e}" height="1" {b}/>',
        "bottom": f'<rect x="{r}" y="{r+e}" width="{e}" height="{r}" {f}/><rect x="{r}" y="{W-1}" width="{e}" height="1" {b}/>',
        "left": f'<rect x="0" y="{r}" width="{r}" height="{e}" {f}/><rect x="0" y="{r}" width="1" height="{e}" {b}/>',
        "right": f'<rect x="{r+e}" y="{r}" width="{r}" height="{e}" {f}/><rect x="{W-1}" y="{r}" width="1" height="{e}" {b}/>',
        "center": f'<rect x="{r}" y="{r}" width="{e}" height="{e}" {f}/>',
    }
    lineas = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W + 80}" height="{W}" viewBox="0 0 {W + 80} {W}">',
              f'  <!-- {nota} -->']
    for nombre, dibujo in piezas.items():
        lineas.append(f'  <g id="{nombre}">{dibujo}</g>')
    x = W + 4
    for lado in ("top", "bottom", "left", "right"):
        m = margenes[lado]
        if lado in ("top", "bottom"):
            lineas.append(f'  <rect id="hint-{lado}-margin" x="{x}" y="0" width="1" height="{m}" fill="none"/>')
        else:
            lineas.append(f'  <rect id="hint-{lado}-margin" x="{x}" y="0" width="{m}" height="1" fill="none"/>')
        x += m + 4
    lineas.append("</svg>\n")
    return "\n".join(lineas)


def guardar(ruta, texto, tema=TEMA):
    for base in ("", "translucent/"):
        archivo = os.path.join(tema, base + ruta)
        os.makedirs(os.path.dirname(archivo), exist_ok=True)
        with open(archivo, "w") as f:
            f.write(texto)


# La Barra: pastilla de 64 (Normal) o 52 (Compacto), fondo 72 %. Relleno de 7 arriba y abajo:
# deja 50 para las fichas de 46 y 38 para las de 38 (la pieza las centra). 10 y 12 a los lados.
guardar("widgets/panel-background.svg",
        marco(32, 0.72, {"top": 7, "bottom": 7, "left": 10, "right": 12},
              "La Barra: rgba(23,21,25,0.72), borde 1 px blanco 14 %, radio total"))
# Paneles y avisos de Plasma: night opaco, radio 24
guardar("dialogs/background.svg",
        marco(24, 1, {"top": 14, "bottom": 14, "left": 14, "right": 14},
              "Paneles y avisos de Plasma: night opaco, borde line, radio 24"))
# Nombre encima de una app: pastilla scrim-light
guardar("widgets/tooltip.svg",
        marco(12, 0.62, {"top": 8, "bottom": 8, "left": 8, "right": 8},
              "Nombre encima de una app: scrim-light 62 %"))
# Estilo "borealis-compacto": igual, pero el fondo de la Barra para 52 de alto. Con esquinas de 26
# (pastilla exacta) las mitades de arriba y de abajo se pisaban en el centro y salía una franja
# oscura; con 20 queda un tramo central y no se montan.
# Plasma no deja que la Barra sea más baja que sus esquinas (2 × 32 = 64), por eso Compacto
# necesita su propio fondo.
COMPACTO = TEMA + "-compacto"
guardar("widgets/panel-background.svg",
        marco(20, 0.72, {"top": 7, "bottom": 7, "left": 10, "right": 12},
              "La Barra en Compacto: 52 de alto; esquinas de 20 para dejar un tramo central"), COMPACTO)
guardar("dialogs/background.svg",
        marco(24, 1, {"top": 14, "bottom": 14, "left": 14, "right": 14},
              "Paneles y avisos de Plasma: night opaco, borde line, radio 24"), COMPACTO)
guardar("widgets/tooltip.svg",
        marco(12, 0.62, {"top": 8, "bottom": 8, "left": 8, "right": 8},
              "Nombre encima de una app: scrim-light 62 %"), COMPACTO)
print("marcos listos")
