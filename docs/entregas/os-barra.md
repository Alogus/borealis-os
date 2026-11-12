# Entrega a dev (Borealis OS): La Barra (decidido 2026-11-11)

**Estado:** lista para dev. Es la ficha 1 de 5 del escritorio de Borealis OS (Barra · Aura · Todas las apps · Ajustes · Bienvenida).
**Diseño de referencia:** lienzo "Borealis OS · Pantallas clave" (https://claude.ai/artifact/WG5R1eLFXLxQhptQZn5wWr), página **"Alta fidelidad"**:
- Frame **1 · Escritorio con Aura y la Barra** (estado normal).
- Frame **2 · Todas las apps** (logo activo y Aura dentro de la Barra).
- Frame **6 · La Barra: comportamiento y posición** (prototipo con Play: Siempre visible / Se esconde sola, Abajo / Arriba / Izquierda / Derecha).
**Decisiones:** `os-decisiones-diseno.md` (D3, D4, D10, D11) y `os-arquitectura-informacion.md` § 2.3.
**Medidas:** lienzo de 1280 × 720 en píxeles lógicos (escala 1 del escritorio). Con la escala de pantalla del sistema (125 %, 150 %…) todo se multiplica igual.
**Base técnica:** Borealis OS completo = KDE Plasma 6 (Fedora Atomic). Lite = LXQt (ver § 9).

## ⚠️ Lenguaje
- Se dice **"Barra"**, nunca "barra de tareas" ni "dock".
- Las apps de la Barra son **"apps fijadas"** y el verbo es **"fijar"**. Nunca "anclar".
- Se dice **"Ajustes"**, nunca "Configuración".
- Con ratón y teclado los botones se nombran por la acción ("Aplicar", "Cerrar"); el atajo va aparte, entre comillas: "Esc", "Enter".

## 1. Qué es
La Barra es la fila de apps fijadas del launcher hecha escritorio. Flota sobre el escritorio, en un borde de la pantalla. De ella sale todo: Todas las apps, las apps fijadas, las abiertas, Aura (cuando baja) y el Centro rápido.

## 2. Anatomía (posición Abajo, apps a la Izquierda)
De izquierda a derecha:
1. **Logo de Borealis** → abre o cierra Todas las apps.
2. Separador.
3. **Apps fijadas**, en el orden guardado. Caben tantas como columnas tenga la distribución elegida (6, 8 o 10). Es la misma lista que la primera fila de Todas las apps.
4. **"+"** punteado → abre Todas las apps en modo fijar ("Tus apps a la mano"), igual que en el launcher.
5. Separador (solo si hay apps abiertas sin fijar).
6. **Apps abiertas sin fijar**: aparecen al abrirse y se van al cerrarse.
7. Espacio flexible.
8. **Aura en la Barra** (solo cuando Aura baja: ventana maximizada o Todas las apps abierta). Detalle en la ficha de Aura.
9. **Centro rápido**: wifi, sonido y batería. Abre el panel de controles.

## 3. Medidas y estilos
| Pieza | Medidas | Estilo |
|---|---|---|
| Barra | alto 64; a 16 de los bordes laterales y 14 del borde inferior; radio total (pastilla) | fondo `rgba(23,21,25,0.72)` + desenfoque 14 px; borde 1 px `line` (blanco 14 %); sombra `0 20px 50px rgba(0,0,0,0.45)`; relleno 0 12 0 10; separación entre piezas 10 |
| Logo | botón 46 × 46, círculo | fondo `fill-pill` (blanco 8 %); logo de 28 × 28 (tres ondas con el degradado Borealis + estrella Melon) |
| Separador | 1 × 30 | `line` |
| App fijada | ficha 46 × 46, radio 14 | fondo `fill-tile` (blanco 9 %); icono de trazo 24 × 24, trazo 1.7, en el color de su grupo (lily, peach o melon); si la app trae su propio icono a color, se muestra tal cual a 28 × 28 |
| Punto de app abierta | 4 × 4, círculo | blanco; centrado, 7 px por debajo de la ficha |
| "+" | 46 × 46, radio 14 | borde punteado 1.5 px `line-dashed` (blanco 34 %); "+" de 20 en blanco 74 % |
| App abierta sin fijar | 46 × 46, radio 14 | fondo blanco 6 % (un poco más tenue que las fijadas) + punto |
| Centro rápido | alto 46, radio total, relleno 0 18, separación 14 | fondo `fill-pill`; iconos de 20 en blanco (wifi, sonido, batería con su nivel) |

## 4. Estados de cada pieza
| Estado | Cómo se ve |
|---|---|
| Normal | Como la tabla de arriba |
| Ratón encima | Fondo `night-raised` (#26212B), sin aro (regla del sistema de diseño para ratón). Tras 500 ms aparece el nombre encima: pastilla `scrim-light`, texto 13/600 blanco, a 10 px de la Barra |
| Foco de teclado | Aro con el degradado Borealis, 3 px, con 4 px de aire y radio de la pieza + 7. Fondo `tile-focus` (#3C3448); el icono pasa a blanco |
| Presionado | Escala 0.96, 100 ms |
| Logo con Todas las apps abierta | Aro de 2 px con el degradado y fondo `night-raised` (marca que de ahí salió; un clic la cierra) |

## 5. Lo que hace cada pieza
| Pieza | Clic | Clic derecho / mantener presionado |
|---|---|---|
| Logo | Abre o cierra Todas las apps (transición Enfoque) | — |
| App fijada cerrada | Abre la app | **Mover · Dejar de fijar · Ocultar** |
| App fijada abierta | Trae su ventana al frente; si ya está al frente, la minimiza | Mover · Dejar de fijar · Ocultar · **Cerrar ventana** |
| App abierta sin fijar | Igual que arriba | **Fijar · Cerrar ventana** |
| "+" | Abre Todas las apps en modo fijar | — |
| Centro rápido | Abre el panel de controles (crece desde la esquina) | — |
- Una app con varias ventanas: el clic muestra la lista de sus ventanas. **Su diseño queda pendiente** (ficha futura); por ahora, el comportamiento estándar de Plasma.
- "Mover": la app se puede arrastrar con el ratón; con teclado, "Izquierda"/"Derecha" y "Enter" para soltar. La app que se mueve **viaja**; las demás se corren con 200 ms, curva de entrada.

## 6. Comportamiento (Ajustes › Escritorio y Barra › BARRA › "Comportamiento")
### Siempre visible (predeterminado)
- La Barra flota siempre.
- Una ventana maximizada llega **hasta el borde de la Barra**, nunca debajo. Espacio reservado: 64 + 14 + 12 = **90 px** desde el borde de la pantalla.

### Se esconde sola
- Se va cuando una ventana la toca (mismo criterio que "esquivar ventanas" de Plasma). Con el escritorio a la vista se queda.
- Salida: baja 100 px y se desvanece; 260 ms, curva de salida.
- En el borde queda una **línea aurora**: 2 px de grosor, 400 px de largo, centrada, con el degradado Borealis al 90 %. Le dice a la persona dónde está la Barra.
- **Vuelve** al llevar el ratón al borde y dejarlo ahí **250 ms**. Sube desde 100 px a su lugar, 320 ms, curva de entrada; opacidad 0 → 1 en 260 ms. Aparece **encima de la app**, en el mismo lugar y del mismo tamaño que siempre.
- Se vuelve a esconder 600 ms después de que el ratón sale de la Barra (si no hay un menú abierto).
- También aparece con la **tecla del logo** (abre Todas las apps) y, en pantallas táctiles, **deslizando desde el borde**.
- No hay modo "siempre encima tapando la app".

## 7. Borde de la pantalla (Ajustes › Escritorio y Barra › BARRA › "Borde de la pantalla")
| Borde | Medidas | Qué cambia |
|---|---|---|
| **Abajo** (predeterminado) | 64 de alto; a 16 de los lados y 14 de abajo | Como arriba |
| **Arriba** | 64 de alto; a 16 de los lados y 14 de arriba | **Aura vive siempre dentro de la Barra** |
| **Izquierda** | 64 de ancho; a 16 de arriba y abajo y 14 del borde | Las piezas se apilan en columna. Separadores de 30 × 1. Aura se queda arriba en el escritorio; en la Barra se muestra apilada |
| **Derecha** | Igual que Izquierda, en el borde derecho | Igual que Izquierda |
- Aura apilada (bordes laterales): ancho 46, radio 23, borde 1 px `line`, relleno 10 arriba y abajo; hora en dos líneas ("10" / "42") 15/700; fecha corta 11/500 en `ink-muted`.
- Centro rápido en bordes laterales: 46 de ancho, iconos en columna, separación 12, relleno 14 arriba y abajo.
- Al cambiar de borde, la Barra se va del borde viejo (260 ms, curva de salida) y entra en el nuevo (320 ms, curva de entrada). Las ventanas maximizadas se reacomodan con 320 ms.

## 8. Posición de las apps (Ajustes › Escritorio y Barra › BARRA › "Posición de las apps")
- **Izquierda** (predeterminada): logo + apps al inicio de la Barra.
- **Centrada**: el grupo logo + apps queda centrado en la Barra; Aura y el Centro rápido siguen al final.
- Con la Barra a la izquierda o a la derecha, las opciones se llaman **Arriba · Centrada**.
- Al cambiar, el grupo **viaja** a su nuevo lugar: 420 ms, curva de entrada. Si la Barra está centrada, la Aura del escritorio también se centra arriba.

## 9. Lite (LXQt)
- Mismas piezas, mismo orden, mismas medidas.
- Sin desenfoque: fondo `rgba(23,21,25,0.94)`. Sin sombra.
- Sin animaciones: fundido de 120 ms; "Se esconde sola" funciona igual, sin el recorrido.
- La línea aurora sí va.

## 10. Ajustes que tocan la Barra
Ajustes › Escritorio y Barra › BARRA (sección Lily):
- **Comportamiento** · Siempre visible / Se esconde sola.
- **Borde de la pantalla** · Abajo / Arriba / Izquierda / Derecha.
- **Posición de las apps** · Izquierda / Centrada (Arriba / Centrada en bordes laterales).
- **Apps fijadas** · "<n> de <cupo> lugares" › abre "Tus apps a la mano".
Todos son selectores del patrón "enfocar = ver".

## 11. Teclado, ratón y táctil
| Acción | Ratón | Teclado | Táctil |
|---|---|---|---|
| Abrir Todas las apps | Clic en el logo | Tecla del logo | Tocar el logo o deslizar desde el borde |
| Llegar a la Barra con el teclado | — | Tecla del logo + "T" pone el foco en la primera app fijada | — |
| Moverse por la Barra | — | Flechas "Izquierda"/"Derecha" (en bordes laterales, "Arriba"/"Abajo"), Tab | — |
| Abrir / traer al frente | Clic | "Enter" o "Espacio" | Tocar |
| Menú de la app | Clic derecho | Tecla de menú o "Shift" + "F10" | Mantener presionado |
| Salir de la Barra | Clic fuera | "Esc" | Tocar fuera |
- Nada que se toque mide menos de 44 px.

## 12. Lector de pantalla
- La Barra: "Barra". Logo: "Todas las apps" (y "abierta"). App: "<app>", más "abierta", más "fijada" o "sin fijar". "+": "Fijar apps". Centro rápido: "Centro rápido. Wifi <red>, sonido <n> %, batería <n> %".
- Al fijar o dejar de fijar: "<app> fijada" / "<app> ya no está fijada".

## 13. Cómo se construye en KDE Plasma (para dev)
- **Panel de Plasma 6** en modo flotante, ocupando todo el ancho del borde. Plasma ya trae: los cuatro bordes, flotante, "siempre visible", "ocultar automáticamente" y "esquivar ventanas". Usar esos ajustes por debajo; la interfaz de Ajustes es la de Borealis.
- **Una sola pieza propia en QML** ("Barra Borealis") para todo el contenido, que usa por debajo la librería de tareas de Plasma (la misma del gestor de tareas de solo iconos) para apps fijadas y abiertas.
- El logo abre la pieza propia de Todas las apps (ficha 3).
- La lista de apps fijadas es la misma que la primera fila de Todas las apps: **una sola fuente de datos**.
- **Puntos a probar y traer a diseño si no se puede igual:**
  1. La pausa de 250 ms antes de mostrar la Barra escondida.
  2. La **línea aurora** con la Barra escondida (probablemente capa propia de 2 px).
  3. Reservar 90 px (Siempre visible) con la Barra flotante.
  4. El desenfoque detrás de la Barra (efecto de desenfoque de KWin; en Lite no va).

## Para validar en la máquina virtual
- Que ninguna ventana maximizada quede tapada en "Siempre visible".
- Que "Se esconde sola" no salte al usar botones de la app pegados al borde.
- Los cuatro bordes con Aura en el lugar correcto.
- Con escala de pantalla 125 % y 150 %.
Cualquier diferencia: anotarla en `docs/notas-para-diseno.md`.
