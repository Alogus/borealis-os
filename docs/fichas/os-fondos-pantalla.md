# Entrega a dev (Borealis OS): Fondos de pantalla · v2 (2026-12-14)

**Estado:** lista para dev.
**Paquete:** 3 zips que se descomprimen en la **misma carpeta** `borealis-fondos/` (por el límite de subida):
- `borealis-fondos-parte1.zip`: `LEEME-dev.md`, `generador/`, `principales/`, `con-logo/`
- `borealis-fondos-parte2.zip`: `mezclas/` Estela y Horizonte
- `borealis-fondos-parte3.zip`: `mezclas/` Aurora y Luces

**Lienzo de diseño:** https://claude.ai/artifact/NeqdgiEZ2seMEqdu6pof9t (las vistas previas del lienzo son de la v1; **mandan los PNG del paquete**).
**Exploración y decisiones:** `claude/os-fondos-exploracion.md`. **Relacionadas:** `os-fondo-cortinas.md` (fondo actual), `os-bienvenida.md` v2.1 (paso 7 usa 7 de estos fondos).

## 1. Qué es
32 fondos nuevos para Borealis OS, cada uno como **paquete de fondo de KDE Plasma** listo para instalar. «Cortinas» se queda y convive con ellos.

| Carpeta | Fondos | Qué son |
|---|---|---|
| `principales/` | **Borealis** · **Borealis · Aurora** | Los key visuals. *Borealis*: las tres luces del logo convertidas en aurora sobre el horizonte de un planeta. *Borealis · Aurora*: aurora real de rayos; Lily a la izquierda, Peach al centro, Melon a la derecha |
| `mezclas/` | 24 | 4 bases × las 6 mezclas del color de énfasis. Bases: **Aurora** (difuminados), **Luces** (píldoras verticales), **Estela** (píldoras en diagonal), **Horizonte** (planeta). Mezclas: Borealis, Venus, Mars, Earth, Neptune, Moon |
| `con-logo/` | 6 | Logo en blanco: Blanco · Aurora, Blanco · Degradado, Blanco · Horizonte. Logo a color sobre oscuro: Noche, Horizonte cálido, Cortinas oscuro |
| `generador/` | — | Scripts que generan todo (Python 3 + numpy, opencv-python-headless, cairocffi) |

## 2. Cada paquete trae
- `metadata.json`: `KPlugin.Id` (`Borealis-<Base>-<Mezcla>`, `Borealis`, `Borealis-Aurora`…) y `KPlugin.Name`, que es el nombre que ve la persona (por ejemplo «Aurora · Venus», «Borealis · Aurora», «Horizonte cálido»).
- `contents/screenshot.png`: miniatura de Ajustes, 640 × 360.
- `contents/images/`, **en PNG**: 3840×2160 · 3440×1440 · 2560×1600 · 2560×1440 · 1920×1200 · 1920×1080 · 1366×768.

## 3. Calidad (no tocar)
- **Sin bandas:** todo se pintó en coma flotante y se tramó al final. El **grano fino es intencional** (Andrés lo aprobó) y además evita las bandas en monitores de 8 bits. **No quitarlo, no suavizar, no recomprimir a JPG.**
- **El mismo dibujo en todos los tamaños:** un maestro por formato (16:9 en 3840×2160, 16:10 en 2560×1600, 21:9 en 3440×1440). Los tamaños menores de cada formato son ese maestro reducido. Estrellas, rayos y detalles están fijos en el cielo: un formato más ancho muestra más cielo, pero las mismas estrellas.
- Plasma elige la imagen más cercana a la pantalla y **recorta** (no deforma). Las composiciones aguantan 16:9, 16:10, 21:9 y 4:3.

## 4. Instalar (edición completa, Plasma)
1. Descomprimir los 3 zips en la misma carpeta.
2. `cp -r principales/* mezclas/* con-logo/* /usr/share/wallpapers/`
3. «Cortinas» sigue instalado como hoy (`os-fondo-cortinas.md`).

## 5. Ajustes › Apariencia › Fondos
**Orden de la lista:**
1. Borealis
2. Borealis · Aurora
3. Cortinas
4. Las 24 de mezclas, **por base** (Aurora, Luces, Estela, Horizonte) y dentro de cada base **en el orden de las mezclas**: Borealis, Venus, Mars, Earth, Neptune, Moon
5. Con logo: Blanco · Aurora, Blanco · Degradado, Blanco · Horizonte, Noche, Horizonte cálido, Cortinas oscuro
- El comportamiento del selector no cambia: pasar el ratón muestra el fondo detrás de Ajustes, como los demás.

## 6. Fondo predeterminado
**Pendiente de Andrés** (entre Borealis y Borealis · Aurora). **Mientras tanto sigue «Cortinas».** Cuando se decida, solo cambia `[Wallpaper] Image=` en el paquete de aspecto (`contents/defaults`) y el fondo de la pantalla de bloqueo, y el elegido pasa a ir primero en la lista.

## 7. Lite (LXQt)
- Mismos paquetes; pcmanfm-qt usa `contents/images/1366x768.png` en modo **«Rellenar»** (recorta, no deforma).
- Si la memoria de esos equipos no da para PNG, avisar a diseño antes de convertir: se puede sacar un JPG liviano desde el generador.

## 8. Otra resolución
`python3 generador/export_final.py all <carpeta>` regenera todo con la misma estructura y el mismo dibujo. No generar fondos sueltos a otros tamaños con otro método (se perdería que las estrellas coincidan).

## 9. Para validar y traer a diseño
- Capturas del escritorio a escala 100 %, 125 % y 150 %, y con dos monitores de resoluciones distintas.
- Que no haya **líneas ni escalones** en los degradados (revisar sobre todo Horizonte, Noche y Cortinas oscuro).
- Que un mismo fondo se vea **igual** en dos resoluciones del mismo formato (mismas estrellas, mismos rayos).
- En Borealis y Borealis · Aurora, que la aurora nazca detrás del planeta.
- Cualquier diferencia: anotarla en `notas-para-diseno.md`.
