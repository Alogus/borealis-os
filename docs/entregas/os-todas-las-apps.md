# Entrega a dev (Borealis OS): Todas las apps y búsqueda (decidido 2026-11-11)

**Estado:** lista para dev. Ficha 3 de 5 del escritorio de Borealis OS.
**Diseño de referencia:** lienzo "Borealis OS · Pantallas clave" (https://claude.ai/artifact/WG5R1eLFXLxQhptQZn5wWr), página **"Alta fidelidad"**, frame **2 · Todas las apps**. Estructura en "Baja fidelidad", frame 2.
**Decisiones:** `os-decisiones-diseno.md` (D1, D3) y `os-arquitectura-informacion.md` § 2.2.
**Hereda del launcher:** modo fijar "Tus apps a la mano" y distribuciones/formas de iconos.
**Medidas:** lienzo 1280 × 720 en píxeles lógicos (escala 1). Curvas: entrada `cubic-bezier(0.22, 1, 0.36, 1)`, salida `cubic-bezier(0.4, 0, 0.2, 1)`.

## ⚠️ Lenguaje
- Se llama **"Todas las apps"**. Nunca "Inicio", "menú de inicio" ni "lanzador".
- **"Apps fijadas"** / **"fijar"**. Nunca "anclar".
- Placeholder de la búsqueda: **"Busca apps, archivos y ajustes"**.

## 1. Qué es
La pantalla con todas las apps del PC y, a la vez, **la búsqueda del sistema**: escribir en cualquier momento ya busca apps, ajustes y archivos (D1).

## 2. Cómo se abre y se cierra
- **Abrir:** clic en el logo de la Barra, tecla del logo o deslizar desde el borde de la Barra (táctil). Si la persona empieza a escribir con el escritorio a la vista, también se abre con lo que escribió en la búsqueda.
- **Transición Enfoque:** el escritorio se desenfoca (14 px), escala a 1.04 y se oscurece con `scrim-sheet` (`rgba(23,21,25,0.66)`) en 380 ms, curva de entrada. El contenido aparece subiendo 12 px (247 ms, con 133 ms de retraso).
- **Cerrar:** clic en el logo otra vez, tecla del logo, "Esc" (con la búsqueda vacía), clic en un espacio vacío. 260 ms, curva de salida. Al abrir una app, se cierra sola.
- **La Barra sigue visible.** Aura baja a la Barra con hora y fecha. El logo queda marcado: aro de 2 px con el degradado y fondo `night-raised`.

## 3. Cabecera (y 28)
De izquierda a derecha, desde x 64 hasta x 1216:
- Título **"Todas las apps"**: Gloock 34, blanco.
- **Campo de búsqueda:** alto 52, ancho flexible hasta 560, radio total; fondo `fill-field` (blanco 12 %), borde 1 px `line`, relleno 0 20, lupa de 20 en Lily; texto 16/500; placeholder en `ink-faint`. Con foco: borde de 2 px con el degradado.
- Espacio flexible.
- **"Apps ocultas"**: enlace 15/600 en `ink-muted` → vista de apps ocultas.
- Pastilla **"Esc" · Cerrar**: alto 38, `fill-pill`, 14; "Esc" en blanco 700. Solo con teclado.

## 4. La cuadrícula
- Empieza en y 104, de x 64 a 1216 (1152 de ancho).
- **APPS FIJADAS** (13/700, espaciado 0.08em, Lily) + contador **"5 de 8 lugares"** (alto 24, fondo `lily-soft`, 12/600; lleno: `melon-soft` y texto Melon). Una fila: las apps fijadas, el **"+"** punteado en el siguiente lugar libre (debajo: "Fijar apps" en `ink-faint`) y los lugares libres con borde punteado `line-slot`. **La misma lista** que la Barra.
- Línea fina `line` (2 arriba, 14 abajo).
- **TODAS · DE LA A A LA Z** (13/700, Peach). Orden alfabético (español, sin distinguir tildes). Al final, el lugar reservado **Modo TV** (borde punteado `line-dashed`, en `ink-faint`).
- **La fila de apps fijadas se queda quieta arriba**; la A a la Z se desplaza por debajo (rueda, panel táctil, "Re Pág"/"Av Pág"). Barra de desplazamiento fina (4 px, blanco 22 %) solo al desplazarse.

### Celdas (8 columnas, predeterminada)
- Celda 144 × 100. Ficha **64 × 64**, radio 18, `fill-tile`. Nombre debajo a 8 px: 14/600 `ink-muted`, una línea.
- **Iconos:** apps de Borealis con iconos de trazo (28 px, trazo 1.7, lily/peach/melon). Apps de terceros con **su propio icono** a 36 px.
- **Opciones de tamaño y forma (sin Rectangular).** Ajustes › Escritorio y Barra › TODAS LAS APPS › "Iconos y distribución de las apps" abre el editor del launcher (miniaturas en vivo de la Barra y Todas las apps):
  - **Distribución:** **Amplia** (6 columnas: celda 192, ficha 72) · **Equilibrada** (8: celda 144, ficha 64, predeterminada) · **Compacta** (10: celda 115, ficha 56). Caben tantas apps fijadas como columnas.
  - **Forma:** **Cuadrada** (radio = ficha × 0.28; predeterminada) · **Circular**. La forma nunca cambia cuántas caben.
  - Valor en Ajustes: "Equilibrada · Cuadrada". La forma también se aplica a la Barra (46 × 46: radio 14 o círculo).

### Estados de una ficha
| Estado | Cómo se ve |
|---|---|
| Normal | Como arriba |
| Ratón encima | Fondo `night-raised`; nombre en blanco |
| Foco de teclado | Aro degradado 3 px, 4 px de aire, radio 25; ficha `tile-focus` con `shadow-lift`; icono y nombre (14/700) en blanco |
| Presionada | Escala 0.96, 100 ms |
| Oculta (vista de ocultas) | Al 55 % |

## 5. Qué hace cada cosa
| Pieza | Clic | Clic derecho / mantener |
|---|---|---|
| App | Abre la app y cierra Todas las apps | **Fijar** (o **Dejar de fijar**) · **Ocultar** · **Ver permisos** · **Desinstalar** (ficha en la Tienda) |
| "+" | Entra al modo fijar (§ 7) | — |
| App fijada (fila de arriba) | Abre la app | Mover · Dejar de fijar · Ocultar |
- **Arrastrar** una app a la Barra (o a la fila de arriba) la fija ahí; las demás se corren (200 ms, curva de entrada).

## 6. Búsqueda
- Escribir con Todas las apps abierta **va directo al campo**, aunque el foco esté en la cuadrícula.
- Los resultados reemplazan la cuadrícula al instante, fundido 150 ms. La fila de apps fijadas se esconde mientras hay texto.
- **"Enter"** abre el primer resultado. Flechas para moverse. **"Esc"** borra; un segundo "Esc" cierra.

### Secciones de resultados (solo las que tienen algo)
1. **APPS** (Lily): fichas (máx. 8). Incluye ocultas, con la etiqueta "oculta".
2. **AJUSTES** (Peach): filas de 48 con icono del grupo y la ruta **"Escritorio y Barra › Posición de las apps"**. Clic → abre Ajustes en esa fila, enfocada.
3. **ARCHIVOS** (Melon): filas de 48: icono del tipo, nombre 15/600, carpeta 13/500 `ink-muted`. Clic → abre; clic derecho → "Abrir la carpeta". Máx. 5 + "Ver todos en Archivos".
4. **RESPUESTA RÁPIDA**: cuentas y conversiones locales ("12 × 8 = 96"). Clic → copia.
- Filas: radio 16; foco o ratón como las filas de Ajustes.

### Sin resultados
**"No encontramos «xyz». Prueba con otra palabra."** (16/500 `ink-muted`, centrado) + botón secundario **"Buscar en el navegador"**.

### Privacidad (regla)
- **Todo se busca en el PC.** Nada de lo que se escribe sale a internet; sin sugerencias de la web.
- "Buscar en el navegador" solo como acción explícita.
- Contenido de archivos con índice local. Ajustes › Privacidad y seguridad › "Buscar en tus archivos" (encendido; se eligen carpetas). En Lite solo por nombre.

## 7. Modo fijar ("Tus apps a la mano")
- Se entra con el "+" de la Barra o de la fila de arriba.
- Cabecera: **"Tus apps a la mano"** (Gloock 34), contador **"<n> de <cupo> lugares"** e instrucción **Elige la app que quieres fijar y haz clic para confirmar.** (15/500 `ink-muted`). La búsqueda sigue disponible.
- Apps ya fijadas: al 55 % con insignia de check Lily.
- **Clic en una app** → el lugar se reserva al instante y una copia **vuela** al siguiente lugar libre (420 ms, curva de entrada, escala 1.06 → 1); la Barra muestra la app nueva con fundido de 200 ms. **Nada en la fila se desplaza.**
- **Clic en una fijada** → deja de estar fijada.
- Sin lugares: Melon 15/600, centrado sobre la Barra, 1,8 s: **Ya no quedan lugares libres. Quita una app de arriba para hacerle espacio a otra.**
- Última app: **Deja al menos una app a la mano.**
- Salir: **"Listo"** (botón principal arriba a la derecha) o "Esc". Todo se guarda al instante.

## 8. Teclado, ratón, táctil y lector de pantalla
| Acción | Ratón | Teclado | Táctil |
|---|---|---|---|
| Abrir / cerrar | Logo de la Barra | Tecla del logo | Tocar el logo o deslizar |
| Buscar | Clic en el campo | Escribir | Tocar el campo |
| Moverse | — | Flechas; Tab entre cabecera, fijadas y A-Z | Deslizar |
| Abrir | Clic | "Enter" | Tocar |
| Menú de la app | Clic derecho | Tecla de menú o "Shift" + "F10" | Mantener |
- Al abrir, el foco queda en la primera app de la A a la Z y lo que se escribe va a la búsqueda.
- Lector: "Todas las apps. Escribe para buscar." Fichas: "<app>", más "fijada" u "oculta". "<n> resultados" tras 500 ms sin escribir.

## 9. Lite (LXQt)
- Sin desenfoque: velo `rgba(23,21,25,0.94)`. Fundido de 120 ms. Sin vuelo al fijar. Archivos solo por nombre.

## 10. Cómo se construye (para dev)
- **Pieza propia a pantalla completa en QML**, encima del escritorio y debajo de la Barra.
- Lista de apps: `.desktop` del sistema y de Flatpak; iconos del tema de iconos.
- **Búsqueda con KRunner** por debajo: apps, archivos (Baloo; en Lite, nombres), calculadora y conversiones. **Ajustes de Borealis necesita su propio módulo de búsqueda** con la ruta de cada fila.
- **Apagar** todo módulo de KRunner que consulte internet.
- Una sola fuente de datos para las apps fijadas (Barra + fila de arriba).
- **Puntos a probar:** velocidad de los resultados en la máquina virtual; que la primera letra no se pierda al escribir con la cuadrícula enfocada.

## Para validar en la máquina virtual
- Abrir, buscar "posición" (debe salir la fila de Ajustes), abrir un resultado.
- Fijar y dejar de fijar desde el modo fijar, viendo que la Barra cambia al mismo tiempo.
- Las tres distribuciones.
Cualquier diferencia: anotarla en `docs/notas-para-diseno.md`.
