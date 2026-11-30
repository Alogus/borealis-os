# Entrega a dev (Borealis OS): Poner nuestros iconos · v1 (2026-11-24)

**Estado:** lista para dev. Pedido de Andrés: los iconos que diseñamos (aprobados el 2026-11-12) todavía no están en el OS. Esta ficha los pone.
**Iconos:** `docs/iconos/` en el repo (130 SVG, sacados de `claude/os-iconos-svg.md`). Lista y reglas: `claude/os-iconos.md`.
**Después de esta ficha:** Andrés revisa en la máquina virtual cómo se ven en la Barra y en Todas las apps, y con eso diseño decide la caja de los iconos (ver § 6). **No cambies la caja todavía.**

## 1. Qué hay en `docs/iconos/`
| Carpeta | Qué es | Cuántos |
|---|---|---|
| `sistema/a` | Barra y Centro rápido: wifi, batería, sonido, Bluetooth, modo avión, luz cálida, ahorro, fila de apagado | 30 |
| `sistema/b` | Aura: clima, sensores (cámara, micrófono, pantalla compartida, ubicación), música, temporizador, llamada, No molestar, alarma | 25 |
| `sistema/c` | Tarjetas de Ajustes | 12 |
| `sistema/d` | Acciones comunes: buscar, cerrar, volver, fijar, ocultar, copiar, pegar, deshacer… | 28 |
| `sistema/e` | Archivos y búsqueda: carpeta, documento, imagen, audio, video, USB, disco, papelera… | 13 |
| `sistema/f` | Bienvenida y seguridad | 8 |
| `apps` | Nuestras apps a color, cuadradas y `-circular` | 14 |

## 2. Iconos del sistema (familia 1)
- Son **de una tinta**: cuadrícula 24, trazo 1.7, color `currentColor`. **El color lo pone la pieza:** blanco en la Barra y en Aura; Lily, Peach o Melon en Ajustes; color de estado donde aplique (`os-iconos.md` › Colores de estado, con los nombres nuevos **neptune** y **nova**).
- En QML: `Kirigami.Icon { source: "qrc:/iconos/sistema/a/wifi-4.svg"; isMask: true; color: ... }` (o el equivalente que ya uses). Empaquetarlos dentro de nuestras piezas (qrc), **no** como tema global por ahora.
- Reemplazan a los iconos de Breeze y a los provisionales en: **Barra, Centro rápido, Aura, Todas las apps (búsqueda), Ajustes y Archivos.**
- Apagado = 45 % con raya (las variantes `-apagado` ya la traen). Nunca blanco pleno para algo apagado.

## 3. Iconos de nuestras apps (familia 2)
- Instalar en `/usr/share/icons/hicolor/scalable/apps/` como **`borealis-<app>.svg`** (`borealis-archivos.svg`, `borealis-ajustes.svg`, `borealis-bienvenida.svg`, `borealis-tienda.svg`, `borealis-portal.svg`, `borealis-centro-de-graficos.svg`, `borealis-modo-tv.svg`) y la versión `-circular`.
- El `.desktop` de cada app **nuestra** apunta a su icono (`Icon=borealis-archivos`).
- **Solo cuando la app ya es nuestra.** Hoy: **Archivos, Ajustes y Bienvenida** (alfa 1). Tienda y Portal siguen con el icono de la herramienta del sistema que se use mientras tanto (Discover, etc.), hasta que sean nuestras.
- **Forma:** si la persona elige fichas **Circular** (Ajustes › Iconos y distribución), la Barra y Todas las apps usan la versión `-circular`.
- El dibujo del icono **es** la ficha: lleva su propio fondo de color.

## 4. Apps de terceros
**No se tocan.** Siempre su propio icono, tal como viene. Las reglas nuevas para ellas están en § 5 como propuesta: **no las construyas todavía.**

## 5. Para revisar con Andrés (todavía no se construye)
Decidido el 2026-11-29: ver `os-iconos-terceros.md` (caja solo cuando hace falta, inicial sobre color si no hay icono, temas de iconos después de la alfa).

## 6. Para validar y traer a diseño
- Capturas de la **Barra** (Normal y Compacto) y de **Todas las apps**, con Archivos, Ajustes y Bienvenida junto a Firefox y otras dos apps de terceros. Con estas capturas se decide la caja.
- El Centro rápido con wifi, Bluetooth y batería en sus estados (encendido, apagado, 20 %, 10 %, cargando).
- Iconos nítidos a escala 100 %, 125 % y 150 %.
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
