# UPDATE · Kit de carpetas por mezcla, 6 mezclas (2026-12-13)

Referencia de colores: `claude/os-kit-carpetas-mezclas.md`. **Este paquete reemplaza** a `borealis-carpetas-mezclas.zip` y a los dibujos de estado de `borealis-glifos-permisos.zip`. Los glifos de 16 a 24 de ese zip siguen valiendo.

## Qué cambia frente a la entrega anterior
1. **Venus tiene colores nuevos** (aprobados por Andrés): ahora es amarilla y ya no se confunde con Mars.
2. **Uranus pasa a llamarse Earth** (decisión de Andrés, 13-12): mismos colores (Aurora verde → azul), nuevo nombre. El tema es `Orbit-Earth`, la carpeta de estados es `earth` y en `borealisrc` va `Mezcla=Earth`. Quien tenga `Uranus` guardado pasa a `Earth`.
3. **Nueva mezcla Moon** (`Orbit-Moon`), aprobada por Andrés: plateado lunar con un viso de Neptune.
4. **Los dibujos de estado** (candado y carpeta punteada) usan el degradado del cuerpo de la carpeta de cada mezcla. Vienen en las 6 mezclas.

Borealis (`Orbit`), Mars y Neptune no cambian. Earth solo cambia de nombre.

## Qué trae
- `Orbit/`: el tema completo (Borealis).
- `Orbit-Venus/`, `Orbit-Mars/`, `Orbit-Neptune/`, `Orbit-Earth/` y `Orbit-Moon/`: solo las carpetas (`places/`). Cada uno hereda de `Orbit` (`Inherits=Orbit,breeze-dark,breeze,hicolor`).
- `estados/<mezcla>/borealis-estado-candado.svg` y `borealis-estado-ya-no-esta.svg`, para `borealis`, `venus`, `mars`, `neptune`, `earth` y `moon`.
- `estados/borealis-estado-prohibido.svg`: uno solo, en blanco al 45 %.
- `comprobacion-kit-carpetas.png`: imagen para revisar.

## Colores (cuerpo de la carpeta, en diagonal)
| Tema | Cuerpo | Tapa de atrás | Fondo de la carpeta vacía | Línea 16–24 | Contraste del símbolo |
|---|---|---|---|---|---|
| `Orbit` (Borealis) | Lily #B79CFE → Peach #E99794 → Melon #FE9565 | #8D77D6 → #B47F8D | #5A4890 → #3A2D55 | Blanco (`ColorScheme-Text`) | 2,43 |
| `Orbit-Venus` 🆕 | Mango #FFDE8A → oro #E0A848 → rojo #C9686E | #C4AB6A → #9B5055 | #86754F → #584D39 | Mango #FFDE8A | 2,49 |
| `Orbit-Mars` | Melon #FE9565 → Peach #E99794 | #C4734E → #B37472 | #86523D → #58392E | Melon #FE9565 | 2,40 |
| `Orbit-Neptune` | Neptune #7DB8FF → Lily #B79CFE | #608EC4 → #8D78C4 | #486387 → #344359 | Neptune #7DB8FF | 2,39 |
| `Orbit-Earth` | Aurora verde #7FE3B0 → #68B2D6 → #5A92E6 | #62AF88 → #4570B1 | #497861 → #344F43 | Aurora verde #7FE3B0 | 2,63 |
| `Orbit-Moon` 🆕 | #D1DCF3 → #A0A8C8 → #7D84A8 | #A1A9BB → #606681 | #707582 → #4B4D56 | Plata azulada #B2C4E8 | 2,67 |

- **La tapa de atrás** es el cuerpo 23 % más oscuro.
- **El fondo de la carpeta vacía** es el primer color hundido en Night: al 52 % arriba y al 72 % abajo.
- **El contraste del símbolo blanco** se midió en QtSvg. El mínimo es 2,4.

## Moon en el resto del sistema (parche de color de énfasis)
Moon es la **sexta mezcla**. Además de las carpetas, hay que tocar:
- **El selector de Ajustes › Apariencia › Color de énfasis:** pasa de 5 a 6 círculos. Moon va al final.
- **Degradado para lo que tiene relleno** (interruptores, deslizadores, botón principal, aro de foco): #D1DCF3 → #A0A8C8, de izquierda a derecha. El texto sobre el degradado sigue en Night.
- **Color base para lo fino** (títulos, enlaces, tinte de lo elegido, punto de app abierta): **#B2C4E8**. También va en `AccentColor` de `kdeglobals`.
- **Línea de 16 a 24:** #B2C4E8, el mismo color base.
- **Migración:** nadie pasa a Moon automáticamente; solo quien la elija.
- `borealisrc`: `Mezcla=Borealis|Venus|Mars|Neptune|Earth|Moon` (con la migración `Uranus` → `Earth`).

Si algo de esto choca con algo ya construido, avisar a diseño antes de improvisar.

## Instalar
```
cp -r Orbit Orbit-Venus Orbit-Mars Orbit-Neptune Orbit-Earth Orbit-Moon /usr/share/icons/
for t in Orbit Orbit-Venus Orbit-Mars Orbit-Neptune Orbit-Earth Orbit-Moon; do gtk-update-icon-cache -f /usr/share/icons/$t; done
plasma-apply-icontheme Orbit-Moon      # según la mezcla elegida
```
- Lite (LXQt): `icon_theme=Orbit-Moon`.
- Los dibujos de estado van en los recursos de Archivos, que elige la carpeta según la mezcla.

## Reglas
SVG Tiny 1.2, sin clip-path, sin mask y sin opacidad de grupo. Todo se dibujó con QtSvg.

## Para validar
1. Cambiar entre las 6 mezclas con Archivos abierto: las carpetas cambian sin reiniciar y el resto de los iconos no.
2. Con Venus y con Mars lado a lado (capturas): deben verse claramente distintas.
3. Con Moon, la línea pequeña del lateral se ve azul plateada, no blanca.
4. Candado y carpeta punteada en dos mezclas distintas.
