# Entrega a dev (Borealis OS): Todas las apps y búsqueda · v2 (2026-11-18)

**Estado:** lista para dev. **Reemplaza a la v1 del 2026-11-11.** Cambios marcados con 🆕.
**Prototipo (manda sobre el texto):** `docs/prototipos/todas/prototipo.html` · https://claude.ai/artifact/TYiAyFS9NNbBqZJZSN5f4U (cuadrícula, búsqueda, "Tus apps a la mano", apps ocultas, editor de iconos y distribución).
**Decisiones:** `claude/os-decisiones-diseno.md` (D1, Parte 4). Relacionada: `os-barra.md` v2 § 7 (fijar).
**Medidas:** píxeles lógicos (lienzo 1280 × 720). Curvas: entrada `cubic-bezier(0.22,1,0.36,1)`, salida `cubic-bezier(0.4,0,0.2,1)`.

## 🆕 Resumen de cambios frente a la v1
1. **Ya no hay fila de "Apps fijadas"** en Todas las apps: solo la A a la Z. Las fijadas viven en la Barra.
2. **Fijar se maneja desde la Barra:** el "+" de la Barra abre el modo "Tus apps a la mano"; clic derecho › "Fijar en la Barra / Quitar de la Barra"; arrastrar a la Barra. **Sin límite de 8.**
3. En el modo fijar, **la búsqueda solo busca apps**. En Todas las apps normal busca apps y contenido.
4. Al fijar, la app **aparece en su lugar en la Barra, sin vuelo**.
5. Resultados de búsqueda en **forma de píldora**; foco igual con ratón y teclado.

## ⚠️ Lenguaje
- Se llama **"Todas las apps"**. Nunca "Inicio", "menú de inicio" ni "lanzador".
- **"Apps fijadas"** / **"fijar"**. Nunca "anclar".
- Placeholder de la búsqueda: **"Busca apps, archivos y ajustes"**.

## 1. Qué es
La pantalla con todas las apps del PC y, a la vez, **la búsqueda del sistema**: escribir en cualquier momento ya busca apps, ajustes y archivos (D1). No hay otra ventana de búsqueda.

## 2. Cómo se abre y se cierra
- **Abrir:** clic en el logo de la Barra, tecla del logo o deslizar desde el borde de la Barra (táctil). Si la persona empieza a escribir con el escritorio a la vista, también se abre con lo que escribió en la búsqueda.
- **Transición Enfoque:** el escritorio se desenfoca (14 px), escala a 1.04 y se oscurece con el velo `scrim-sheet` (`rgba(23,21,25,0.66)`) en 380 ms, curva de entrada. El contenido aparece subiendo 12 px (247 ms, con 133 ms de retraso).
- **Cerrar:** clic en el logo otra vez, tecla del logo, "Esc" (con la búsqueda vacía), clic en un espacio vacío. 260 ms, curva de salida. Al abrir una app, se cierra sola.
- **La Barra sigue visible.** Aura baja a la Barra (ver `os-aura.md`). El logo queda marcado con el aro degradado y fondo `#26212B`.

## 3. Cabecera (y 28)
De izquierda a derecha, desde x 64 hasta x 1216, centrados en el alto:
- Título **"Todas las apps"**: **Montserrat 700, 28**, blanco 🆕 (tipografía, 2026-11-29).
- **Campo de búsqueda:** alto 52, ancho flexible hasta 560, radio total; fondo `fill-field` (blanco 12 %), borde 1 px `line`, relleno 0 20, lupa de 20 en Lily; texto 16/500; placeholder en `ink-faint`. Con foco: borde de 2 px con el degradado.
- Espacio flexible.
- **"Apps ocultas"**: enlace 15/600 en `ink-muted` → abre la vista de apps ocultas (como el launcher).
- Pastilla **"Esc" · Cerrar**: alto 38, `fill-pill`, 14; "Esc" en blanco 700. Solo se ve cuando la persona usa el teclado.

## 4. La cuadrícula
- Empieza en y 104, de x 64 a 1216 (1152 de ancho).
- 🆕 **Una sola sección: TODAS · DE LA A A LA Z** (13/700, Peach). Todas las apps instaladas, en orden alfabético (español, sin distinguir tildes). Al final, el lugar reservado **Modo TV** (borde punteado blanco 34 %, icono y texto tenues).
- Se desplaza con la rueda, el panel táctil o "Re Pág" / "Av Pág". Sin barra de desplazamiento visible.

### Celdas (distribución 8 columnas, la predeterminada)
- Celda de 144 × 100. Ficha **64 × 64**, radio 18, fondo `fill-tile`. Nombre debajo a 8 px: 14/600 `ink-muted`, una línea con puntos suspensivos.
- **Iconos:** solo las apps de Borealis (Archivos, Tienda, Ajustes, Puente, Bienvenida, Centro de gráficos, Modo TV) usan iconos Borealis. **Las apps de terceros (Firefox y cualquier otra) muestran siempre su propio icono, tal como viene, a 36 px dentro de la ficha. Nunca se reemplaza ni se recolorea.** Esto vale también en la Barra, en los resultados de búsqueda y en los avisos de Aura.
- **Mismas opciones que el launcher para tamaño y forma, sin la forma Rectangular** (decidido por Andrés, 2026-11-11). Ajustes › Escritorio y Barra › TODAS LAS APPS › "Iconos y distribución de las apps" abre el editor del launcher (dos miniaturas en vivo arriba: la Barra y Todas las apps; dos grupos de opciones abajo):
  - **Distribución** (cuántas caben): **Amplia** (6 columnas: celda 192, ficha 72) · **Equilibrada** (8 columnas: celda 144, ficha 64, predeterminada) · **Compacta** (10 columnas: celda 115, ficha 56). 
  - **Forma** (cómo se ven): **Cuadrada** (radio = ficha × 0.28; 18 con la ficha de 64; predeterminada) · **Circular**. **No hay Rectangular en el OS.** La forma nunca cambia cuántas caben.
  - Valor que muestra la fila en Ajustes: "Equilibrada · Cuadrada".
  - La forma también se aplica a las fichas de la Barra (46 × 46: radio 14 en Cuadrada, círculo en Circular).

### Estados de una ficha
| Estado | Cómo se ve |
|---|---|
| Normal | Como arriba |
| 🆕 Ratón encima o foco de teclado | **Mismo aro** para los dos: 3 px con el degradado, dibujado como borde real, con 3 px de aire, radio de la ficha + 6; ficha `#3C3448`; nombre 14/700 en blanco |
| Presionada | Escala 0.96, 100 ms |
| Oculta (solo en la vista de apps ocultas) | Al 55 % |

## 5. Qué hace cada cosa
| Pieza | Clic | Clic derecho / mantener presionado |
|---|---|---|
| App | Abre la app y cierra Todas las apps | 🆕 **Fijar en la Barra** (o **Quitar de la Barra**) · **Ocultar** · **Ver permisos** (Ajustes › Apps) · **Desinstalar** (abre su ficha en la Tienda) |
- 🆕 **Arrastrar** una app a la Barra la fija en ese lugar.
- 🆕 **Fijar desde aquí:** la app **aparece en su lugar en la Barra, sin vuelo**. Si la Barra está llena, sale el aviso de la Barra (ver `os-barra.md` v2 § 7).
- **Ocultar:** la app sale de la A a la Z y solo se ve en "Apps ocultas" (al 55 %; clic derecho › "Mostrar"). Si estaba fijada, sigue en la Barra. En la búsqueda normal sí aparece, con la etiqueta "oculta".

## 6. Búsqueda
### Cómo funciona
- Escribir con Todas las apps abierta **va directo al campo**, aunque el foco esté en la cuadrícula.
- Los resultados reemplazan la cuadrícula al instante (sin esperar a "Enter"), con un fundido de 150 ms.
- **"Enter"** abre el primer resultado (que tiene el foco). Flechas para moverse. **"Esc"** borra la búsqueda; un segundo "Esc" cierra.

### Secciones de resultados (en este orden; solo aparecen las que tienen algo)
1. **APPS** (Lily): fila de fichas como la cuadrícula (máx. 8). Incluye las ocultas, con la etiqueta "oculta".
2. **AJUSTES** (Peach): filas de 48 con icono del grupo y la ruta: **"Escritorio y Barra › Posición de las apps"**. Clic → abre Ajustes en esa fila, con la fila enfocada.
3. **ARCHIVOS** (Melon): filas de 48: icono del tipo, nombre 15/600 y carpeta 13/500 `ink-muted` ("Documentos › Borealis"). Clic → abre el archivo; clic derecho → "Abrir la carpeta". Máx. 5 + "Ver todos en Archivos".
4. **RESPUESTA RÁPIDA**: cuentas y conversiones calculadas en el PC ("12 × 8 = 96", "5 km = 3,1 mi"). Clic → copia el resultado.
- 🆕 **Filas en forma de píldora:** alto 52, radio completo, relleno 0 24, 4 px entre filas. Ratón encima o foco: fondo `#26212B` + aro del sistema (inset −6, radio 32).

### Sin resultados
- **"No encontramos «xyz». Prueba con otra palabra."** (16/500 `ink-muted`, centrado) + botón secundario **"Buscar en el navegador"**.

### Privacidad (regla)
- **Todo se busca en el PC.** Lo que la persona escribe nunca sale a internet ni hay sugerencias de la web mientras escribe.
- "Buscar en el navegador" solo existe como acción explícita: abre el navegador con el buscador que la persona eligió.
- Buscar dentro de los archivos usa un índice local. Ajustes › Privacidad y seguridad › **"Buscar en tus archivos"** (encendido; se eligen las carpetas). En Lite solo se busca por nombre de archivo (el índice de contenido pesa demasiado).

## 7. 🆕 Modo fijar ("Tus apps a la mano")
- **Se entra solo desde el "+" de la Barra.** Todas las apps se abre con la cabecera cambiada: título **"Tus apps a la mano"** (Montserrat 700, 28) e instrucción **"Elige las apps que quieres tener en la Barra."** (15/500, blanco 74 %).
- **Búsqueda solo de apps:** placeholder **"Busca apps"**; trae todas las coincidencias, **sin las ocultas**. No busca ajustes ni archivos.
- Las apps ya fijadas llevan **insignia de check** (color de énfasis).
- **Clic en una app sin check** → se fija: **aparece en su lugar en la Barra, sin vuelo** (fundido de 200 ms) y gana su check.
- **Clic en una con check** → se quita de la Barra.
- **Barra llena:** el "+" de la Barra desaparece y, al intentar fijar otra, sale en Melon sobre la Barra: **"La Barra está llena. Quita una app de la Barra para hacerle espacio a otra."** (1,8 s).
- **Última app:** no se puede quitar: **"Deja al menos una app a la mano."**
- Salir: botón **"Listo"** (arriba a la derecha) o "Esc". Todo se guarda al instante.

## 8. Teclado, ratón, táctil y lector de pantalla
| Acción | Ratón | Teclado | Táctil |
|---|---|---|---|
| Abrir / cerrar | Logo de la Barra | Tecla del logo | Tocar el logo o deslizar desde el borde |
| Buscar | Clic en el campo | Escribir (en cualquier momento) | Tocar el campo |
| Moverse | — | Flechas en la cuadrícula; Tab entre cabecera y la A a la Z | Deslizar |
| Abrir | Clic | "Enter" | Tocar |
| Menú de la app | Clic derecho | Tecla de menú o "Shift" + "F10" | Mantener presionado |
- Al abrir, el foco de teclado queda en la primera app de la A a la Z y todo lo que se escribe va a la búsqueda.
- Lector de pantalla: "Todas las apps. Escribe para buscar." Cada ficha: "<app>", más "en la Barra" u "oculta". En el modo fijar: "Tus apps a la mano. Elige las apps que quieres tener en la Barra." Resultados: "<n> resultados" al dejar de escribir 500 ms; cada sección se anuncia por su nombre.

## 9. Lite (LXQt)
- Sin desenfoque: velo de `rgba(23,21,25,0.94)` sobre el fondo de pantalla.
- Aparece y se va con fundido de 120 ms. Al fijar, la app aparece en su lugar con fundido (igual que en el completo).
- Búsqueda de archivos solo por nombre.

## 10. Cómo se construye (para dev)
- **Pieza propia a pantalla completa en QML**, encima del escritorio y debajo de la Barra, que se abre desde el logo.
- Lista de apps: los archivos `.desktop` del sistema y de Flatpak. Los iconos de terceros, del tema de iconos.
- **Búsqueda con KRunner** (el motor de búsqueda de KDE) por debajo: apps, archivos (índice local Baloo; en Lite, solo nombres), calculadora y conversiones. **Ajustes de Borealis necesita su propio módulo de búsqueda** para que sus filas aparezcan con su ruta.
- **Apagar** todo módulo de KRunner que consulte internet.
- Una sola fuente de datos para las apps fijadas: **la Barra** (Todas las apps solo la lee para los checks).
- 🆕 Reemplaza el lanzador provisional de Plasma: el logo y el "+" de la Barra pasan a abrir esta pieza.
- **Puntos a probar y traer a diseño:** velocidad de los resultados en la máquina virtual (deben salir mientras se escribe); que escribir con la cuadrícula enfocada vaya al campo sin perder la primera letra.

## Para validar en la máquina virtual
- Abrir, buscar "posición" (debe salir la fila de Ajustes), abrir un resultado.
- Fijar y quitar desde el modo fijar, viendo que la Barra cambia al mismo tiempo; llenar la Barra y ver el aviso.
- Ocultar una app y encontrarla en "Apps ocultas" y en la búsqueda normal (no en la del modo fijar).
- Las tres distribuciones.
Cualquier diferencia: anotarla y traerla al chat de diseño.

## Regla de iconos
Solo nuestras apps (Archivos, Tienda, Ajustes, Puente, Bienvenida, Centro de gráficos, Modo TV) usan iconos Borealis, **y solo cuando ya sean nuestras** (mientras sean las de KDE, llevan su propio icono). Las apps de terceros, siempre su propio icono, sin recolorear.
