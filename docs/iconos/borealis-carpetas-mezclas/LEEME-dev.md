# Carpetas Orbit por mezcla · 5 temas (2026-12-08)

Encargo: `claude/os-encargo-carpetas-mezclas.md`. Ficha del parche: `claude/entregas/os-parche-color-enfasis.md` § 7.

## Qué trae
| Carpeta | Mezcla | Qué es |
|---|---|---|
| `Orbit/` | Borealis | El tema Orbit **completo** (35 iconos). Carpetas en opción B (símbolo grande). |
| `Orbit-Venus/` | Venus | Solo `places/` de carpetas. Lily → Peach. Línea en Lily. |
| `Orbit-Mars/` | Mars | Solo carpetas. Melon → Peach. Línea en Melon. |
| `Orbit-Neptune/` | Neptune | Solo carpetas. Neptune → Lily. Línea en #7DB8FF. |
| `Orbit-Uranus/` | Uranus | Solo carpetas. Aurora verde → Neptune, con la parte baja un poco más oscura. Línea en #7FE3B0. |

- Cada tema de mezcla tiene `Inherits=Orbit,breeze-dark,breeze,hicolor`. Papelera, Este PC, Nube, Red, discos, archivos y apps salen de `Orbit`.
- Carpetas incluidas, con sus alias: folder, borealis-folder-empty, user-home (folder-home), borealis-user-home-empty, user-desktop (folder-desktop), folder-documents, folder-download(s), folder-pictures (folder-images), folder-music (folder-sound) y folder-videos (folder-video).
- **32 a 512 px:** `scalable/places` (Size 64, MinSize 32, MaxSize 512), igual que Orbit. Cubre 32, 48, 64, 96, 128 y 256.
- **16, 22 y 24 px:** la línea de siempre, pero con color fijo (sin `ColorScheme-Text`, para que Plasma no la pinte de blanco).

## Importante: usar también el `Orbit/` de este paquete
El `Orbit` de este zip se generó con la misma fuente que las 4 mezclas. Así, al cambiar de mezcla, el símbolo no se mueve ni cambia de grosor. Si en el sistema hay un Orbit con la opción B armado a mano, **reemplazarlo por este**. Lo demás de Orbit es igual a la v1.2.

## Qué cambia en cada mezcla
- El degradado del cuerpo de la carpeta.
- Derivados del cuerpo (si no, la pestaña de atrás quedaría morada sobre una carpeta verde):
  - la tapa de atrás: el mismo degradado, 23 % más oscuro, como en Borealis;
  - el fondo de la carpeta vacía: el primer color hundido en Night.
- La forma, el símbolo blanco, su sombra (#3a2340 al 28 %, trazo 4,6) y los papeles **no cambian**.

## Lectura del símbolo (medido en QtSvg, contraste del blanco con el frente)
Borealis 2,43 · Venus 2,48 · Mars 2,40 · Neptune 2,39 · Uranus 2,63. Con su degradado original, Uranus daba 2,12. Por eso la parte baja se oscureció: #7FE3B0 → #68B2D6 → #5A92E6. El símbolo no se tocó.

## Instalar y cambiar
```
cp -r Orbit Orbit-Venus Orbit-Mars Orbit-Neptune Orbit-Uranus /usr/share/icons/
for t in Orbit Orbit-Venus Orbit-Mars Orbit-Neptune Orbit-Uranus; do gtk-update-icon-cache -f /usr/share/icons/$t; done
plasma-apply-icontheme Orbit-Neptune        # o kwriteconfig6 --file kdeglobals --group Icons --key Theme Orbit-Neptune
```
Lite (LXQt): `icon_theme=Orbit-Neptune`.

## Reglas
SVG Tiny 1.2, sin clip-path, sin mask, sin opacidad de grupo. Los 5 se dibujaron con QtSvg.

## Para validar
1. Con cada mezcla: Archivos en cuadrícula (carpeta vacía, llena y las del sistema), y el lateral a 16–24.
2. Cambiar de mezcla con Archivos abierto: las carpetas cambian sin reiniciar y el resto de iconos no cambia.
