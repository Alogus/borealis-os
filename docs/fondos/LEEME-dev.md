# Borealis OS · Fondos de pantalla (entrega 2026-12-14)

32 fondos, cada uno como **paquete de fondo de KDE Plasma** listo para instalar:
`metadata.json` + `contents/screenshot.png` (miniatura de Ajustes, 640×360) + `contents/images/` en 7 tamaños.

## Tamaños (iguales en todos)
3840×2160 · 3440×1440 · 2560×1600 · 2560×1440 · 1920×1200 · 1920×1080 · 1366×768
Plasma elige solo la imagen más cercana a la pantalla y **recorta** (no deforma). Las composiciones se calcularon en proporciones de la pantalla, así que aguantan 16:9, 16:10, 21:9 y 4:3.

## Qué hay
| Carpeta | Qué es | Formato |
|---|---|---|
| `principales/Borealis` | El key visual: las tres luces del logo como aurora sobre un planeta | PNG |
| `principales/Borealis-Aurora` | Variante: aurora real con rayos; Lily a la izquierda, Peach al centro, Melon a la derecha | PNG |
| `mezclas/` (24) | 4 bases (Aurora, Luces, Estela, Horizonte) × 6 mezclas (Borealis, Venus, Mars, Earth, Neptune, Moon) | JPG 94 |
| `con-logo/` (6) | Logo en blanco (Aurora, Degradado, Horizonte) y logo a color sobre oscuro (Noche, Horizonte cálido, Cortinas oscuro) | JPG 94 |
| `generador/` | Scripts que generan todo (Python 3 + numpy, opencv-python-headless, cairocffi) | — |

Todos llevan un ruido muy leve (±2 niveles) para que los degradados no hagan bandas en monitores de 8 bits. **No quitarlo.**

## Instalar (edición completa, Plasma)
```
cp -r principales/* mezclas/* con-logo/* /usr/share/wallpapers/
```
Cada carpeta queda como `/usr/share/wallpapers/<nombre>/`. El nombre que ve la persona sale de `KPlugin.Name` en `metadata.json` (por ejemplo «Aurora · Venus»).

## Orden en Ajustes › Apariencia › Fondos
1. Borealis · 2. Borealis · Aurora · 3. Cortinas (el actual) · 4. Las 24 de mezclas, por base (Aurora, Luces, Estela, Horizonte) y dentro de cada base en el orden de las mezclas: Borealis, Venus, Mars, Earth, Neptune, Moon · 5. Con logo.

## Fondo predeterminado
**Pendiente de diseño.** Hasta que Andrés confirme, el predeterminado sigue siendo «Cortinas» (`os-fondo-cortinas.md`). Si cambia a «Borealis» o «Borealis · Aurora», solo se cambia `[Wallpaper] Image=` en el paquete de aspecto y en la pantalla de bloqueo.

## Lite (LXQt)
Usar `1366x768.jpg` / `1366x768.png` en modo «Rellenar» de pcmanfm-qt. Si pesa demasiado, convertir a JPG 85.

## Otra resolución
`python3 generador/render.py <ancho> <alto> <carpeta>` (las 24 de mezclas) · `render2.py` (con logo) · `render3.py <ancho> <alto> <archivo>` (Borealis) · `render4.py <ancho> <alto> <archivo>` (Borealis · Aurora).

## Para validar
- Capturas del escritorio a escala 100 %, 125 % y 150 %, y con dos monitores de resoluciones distintas.
- Sin bandas en los degradados; en «Borealis» y «Borealis · Aurora», que la aurora nazca detrás del planeta.
- Cualquier diferencia: anotarla en `notas-para-diseno.md`.
