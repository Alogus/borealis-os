# Entrega a dev (Borealis OS): parche · Color de énfasis = mezclas en todo el sistema (2026-12-08 · actualizada 2026-12-13: Venus, Earth, Moon y orden)

**Aprobado por Andrés (2026-12-08).** Prototipo: https://claude.ai/artifact/3GoWcmrLx6ms3jupERFmBK (mezclas) y https://claude.ai/artifact/F51UufArqxaFyDaTJp8L3U (selector en Ajustes).
**Reemplaza:** la lista de 5 colores sueltos (Lily · Peach · Melon · Neptune · Aurora verde) de Ajustes › Apariencia y de `os-archivos.md` § 4.
**Decisiones:** `os-decisiones-diseno.md` › "Color de énfasis = mezclas".

## 1. La idea
El color de énfasis deja de ser un color suelto que solo pintaba carpetas y checks. Ahora es una **mezcla de colores de la paleta** que se ve en todo el sistema. Cada mezcla tiene:
- un **degradado**, que va en lo que tiene relleno;
- un **color base**, que va en lo fino (texto, iconos, tintes), porque un texto o una línea de 2 px en degradado se ve sucio.

## 2. Las 6 mezclas (en este orden)

| Mezcla | Degradado (de izquierda a derecha, 90°) | Color base | Nota |
|---|---|---|---|
| **Borealis** (predeterminada) | Melon #FE9565 → Peach #E99794 → Lily #B79CFE | **Multicolor** (§ 4) | Es como el sistema se ve hoy |
| **Venus** 🆕 (2026-12-13) | Mango #FFDE8A → Peach #E99794 (50 / 50) | Mango #FFDE8A | Amarillo pálido y cálido. Reemplaza a Lily → Peach. **En la interfaz** va Mango → Peach; **las carpetas** usan su propia versión más oscura (Mango → oro → rojo) para que se lea el símbolo blanco |
| **Mars** | Melon #FE9565 → Peach #E99794 | Melon #FE9565 | Une Peach y Melon, que se parecían demasiado |
| **Earth** (antes Uranus) | Aurora verde #7FE3B0 → Neptune #7DB8FF | Aurora verde #7FE3B0 | Mismos colores; solo cambia el nombre |
| **Neptune** | Neptune #7DB8FF → Lily #B79CFE | Neptune #7DB8FF | |
| **Moon** 🆕 | #D1DCF3 → #A0A8C8 | Plata azulada #B2C4E8 | El neutro: plateado lunar con un viso de Neptune. Para quien quiere un sistema sobrio |

**Orden (Andrés, 2026-12-13):** Borealis primero (la predeterminada); después de cálido a frío, como un arcoíris (Venus amarillo → Mars coral → Earth verde → Neptune azul); y Moon al final, porque es el neutro. Es el orden del selector, de `borealisrc` y de cualquier lista.

Los nombres van siempre en inglés, como los colores de la marca.

**Mango #FFDE8A** es un color nuevo, **solo para las mezclas**. No es un color principal de la marca (Night, Lily, Peach, Melon siguen igual). Se llama así por la familia de flores y frutas de la paleta.

## 3. Qué toma cada parte

| Lleva el **degradado** | Lleva el **color base** | **No cambia** |
|---|---|---|
| Interruptores encendidos | Títulos de sección (Ajustes y lateral de Archivos) | Logo y animación del logo |
| Relleno de deslizadores y barras de avance | Icono de buscar en todos los campos | Aurora de los discos (Horizonte) |
| Botón principal (Intro, Abrir, Aplicar…) | Enlaces | Nova (errores, casi lleno) |
| **Aro de foco** | Tinte de lo elegido (20 %) | Color de los sensores (salvo § 5) |
| Check redondo y casillas marcadas | Tarjeta elegida en la columna de Ajustes (icono, título y tinte) | Iconos de apps, nuestras y de terceros |
| Marca de la app activa en la Barra | Punto de app abierta en la Barra | Iconos de línea (blancos; el color es para estados) |
| **Carpetas grandes (32 px y más)** | Carpetas pequeñas (16, 22, 24), carpeta abierta del lateral, aro de disco del lateral | Colores de estado (Aurora verde, Neptune, Nova en sus usos de estado) |
| Teclas presionadas del teclado en pantalla (al 38 %) | Borde de la etiqueta emergente (al 65 %), recuadro de selección | |

- **El aro de foco toma el degradado de la mezcla.** Con Borealis es el degradado de la marca de siempre. Se probó con las mezclas: como cada degradado lleva un segundo color, el aro nunca se confunde con el tinte plano de lo elegido.
- **El texto sobre degradado** (botón principal) va en Night #171519 y 700 en las 6 mezclas. El contraste se revisó.

## 4. Borealis es multicolor
Con la mezcla predeterminada, el sistema se ve **exactamente como hoy**:
- Cada título de sección conserva el color que tiene en su ficha (por ejemplo, en Apariencia: Color en Melon, Efectos en Lily, Sonidos en Peach).
- La tarjeta elegida de la columna de Ajustes lleva **el color de su propia sección** (opción 3 del 2026-11-13).
- Las carpetas, los checks, el tinte de lo elegido, el icono de buscar y los títulos del lateral de Archivos van en **Lily**.
- Los degradados (interruptores, aro, botón principal) usan el de la marca.

Con cualquier otra mezcla, **todo eso pasa a su color base**: los títulos de sección y la tarjeta elegida dejan de ser multicolor.

## 5. Choques que el sistema resuelve solo
- **Mars y los sensores:** el color por defecto de los sensores en uso es Melon, el mismo de Mars. Con Mars, los sensores **pasan solos a Lily**. En Privacidad y seguridad › "Color de los sensores en uso", Melon aparece apagado con la etiqueta emergente "No disponible con Mars, para que no se confunda con el resto del sistema". Al cambiar a otra mezcla, vuelve lo que la persona tenía.
- **Disco casi lleno:** con Mars, el aro del lateral en Nova se parecería al aro normal. **En todas las mezclas**, el aro de un disco con más del 90 % ocupado lleva además un **"!"** pequeño en Nova (círculo de 10 abajo a la derecha del icono). En Horizonte no hace falta, porque ya lleva la etiqueta "Casi llena".
- **Venus y el amarillo de los sensores:** el "Amarillo de alto contraste" de los sensores (#FFD84D) se parece a Mango. Con Venus, si los sensores estaban en amarillo, **pasan solos a Lily**, y el amarillo aparece apagado en el selector con la etiqueta emergente "No disponible con Venus, para que no se confunda con el resto del sistema". Si está activo Alto contraste en Accesibilidad, los sensores también van en Lily mientras Venus esté elegida. Al cambiar de mezcla, vuelve lo que la persona tenía.
- **Moon y los interruptores apagados:** Moon es clara y gris, y un interruptor encendido podría parecerse a uno apagado (blanco al 18 %). En Moon, el interruptor encendido lleva **la bolita en Night** (en vez de blanca) y su relleno al 100 %. Así se distingue por el contraste, no solo por el color.
- **Earth y Neptune frente a los colores de estado** (verde = bien, Neptune = en curso): los estados siempre llevan icono o texto, así que no depende solo del color.

## 6. El selector (Ajustes › Apariencia › COLOR › "Color de énfasis")
- **La fila** muestra un **punto con el degradado de la mezcla** y su nombre ("● Neptune") y una flecha hacia abajo. Subtítulo: "Todo el sistema".
- **Clic:** se abre un **menú flotante** (no un subpanel) con **6 círculos** de 36 px, en el orden de § 2, cada uno con su degradado a 135°. La mezcla elegida lleva el check en Night. Al pasar el ratón o con el foco aparece la **etiqueta emergente con el nombre**, con el borde del color base de esa mezcla. El aro de hover y foco rodea el círculo.
- **Un clic elige la mezcla:** se aplica al instante en todo el sistema y el menú se cierra. Las flechas recorren las mezclas, "Enter" elige y "Esc" cierra.
- **Misma regla para "Color de los sensores en uso"**: menú flotante con sus 3 colores (ahí son colores planos, no mezclas).
- La Bienvenida no pregunta la mezcla: arranca en Borealis.

## 7. Carpetas por mezcla (lo hace el chat de iconos)
- Las carpetas Orbit (opción B, con símbolo grande) mantienen su forma, su símbolo y su sombra. **Lo único que cambia es su degradado**, que pasa a ser el de la mezcla. Borealis = la carpeta de hoy, sin cambios.
- Se generan **6 juegos de carpetas** (Borealis, Venus, Mars, Earth, Neptune, Moon), cada uno como un tema de iconos que hereda de Orbit y solo reemplaza `places/` (folder, folder-documents, folder-download, etc.) en 32 px y más. Nombres de tema: `Orbit` (Borealis), `Orbit-Venus`, `Orbit-Mars`, `Orbit-Earth`, `Orbit-Neptune`, `Orbit-Moon`.
- Al cambiar de mezcla, el sistema cambia el tema de iconos activo (`plasma-apply-icontheme` o `kwriteconfig6` + aviso a KIconLoader). Las apps abiertas se actualizan sin reiniciar.
- Las carpetas de 16, 22 y 24 (línea) van en el color base, con el mismo método.
- **Paquete (2026-12-13):** `borealis-carpetas-kit-completo.zip` (reemplaza a `borealis-carpetas-mezclas.zip`) → `docs/iconos/borealis-carpetas-kit-completo/` (instrucciones en su `LEEME-dev.md` y en `claude/entregas/os-carpetas-mezclas.md`). **Su `Orbit/` reemplaza al Orbit instalado**, porque se generó con la misma fuente que las 4 mezclas: así, al cambiar de mezcla, el símbolo no se mueve.

## 8. Cómo se construye (para dev)
- **Una sola fuente:** `~/.config/borealisrc` › `[Apariencia]` › `Mezcla=Borealis|Venus|Mars|Earth|Neptune|Moon`. Ajustes la escribe y emite una señal D-Bus (`org.borealis.Apariencia.MezclaCambiada`). Archivos, la Barra, Aura, el Centro rápido, Todas las apps, el teclado en pantalla y la pieza común de la cabecera la escuchan y cambian **en vivo**, en menos de 200 ms y sin parpadeo.
- **Una pieza común de tema** (QML singleton, por ejemplo `BorealisTheme`) expone `base`, `degradado` (lista de colores), `multicolor` (true solo en Borealis) y `colorDeSeccion(id)`. **Ningún componente escribe el color a mano.** Se quitan todos los `#B79CFE` sueltos que hoy hacen de énfasis (dev tiene esa lista desde el parche de grosor).
- **Plasma:** el color base se escribe como `AccentColor` en `kdeglobals` (sin "color desde el fondo"). Con Borealis se escribe Lily. Así, las apps de KDE y de terceros que respetan el énfasis toman **el color base** (no el degradado, porque Plasma solo maneja un color). Es esperado.
- **Lite (LXQt):** solo el color base, sin degradados en el tema de Qt; nuestras apps sí los llevan.
- **Migración:** quien tenía Lily pasa a Borealis, Peach o Melon a Mars, Neptune a Neptune, y Aurora verde a Earth. **Quien tenga `Mezcla=Uranus` guardado pasa a `Earth`.**

## Para validar
1. Con Borealis, nada cambia respecto de hoy (comparar con capturas de antes del parche).
2. Con Venus, todos los títulos de sección y la tarjeta elegida de Ajustes pasan a Mango #FFDE8A, y los interruptores van de Mango a Peach. Con los sensores en amarillo, pasan a Lily.
3. Cambiar entre las 6 mezclas con Ajustes, Archivos y el teclado en pantalla abiertos: todo cambia en vivo y sin parpadeo.
4. El aro de foco en una carpeta elegida se distingue del tinte en las 6 mezclas.
9. Con Moon, un interruptor encendido y uno apagado se distinguen de un vistazo (bolita en Night).
10. Un `borealisrc` con `Mezcla=Uranus` abre como Earth, sin errores.
5. Con Mars, la cápsula de la cámara pasa a Lily, y Melon aparece apagado en el color de los sensores. Al volver a Neptune, vuelve Melon.
6. Un disco con más del 90 % ocupado muestra el "!" en el lateral con cualquier mezcla.
7. Dolphin o una app de KDE toma el color base de la mezcla.
8. Con teclado: llegar a "Color de énfasis", "Enter" abre el menú, las flechas recorren las mezclas mostrando el nombre, "Enter" elige y el foco vuelve a la fila.
