# Entrega a dev (Borealis OS): Aura (decidido 2026-11-11)

**Estado:** lista para dev. Ficha 2 de 5 del escritorio de Borealis OS.
**Diseño de referencia:** lienzo "Borealis OS · Pantallas clave" (https://claude.ai/artifact/WG5R1eLFXLxQhptQZn5wWr):
- Página **"Alta fidelidad"**: frame **1** (Aura arriba, en reposo), frame **2** (Aura dentro de la Barra), frame **5 · Aura ampliada** (prototipo con Play), frame **6** (Aura con la Barra a los lados).
- Página **"Baja fidelidad"**: frame **6 · Aura: casos complejos** (prototipo con Play): B ampliada · C cámara y micrófono + instalación · D aviso en pantalla completa con contador · E No molestar · F tarea terminada.
**Decisiones:** `os-decisiones-diseno.md` (D2, D10) y `os-arquitectura-informacion.md` § 2.4.
**Medidas:** lienzo 1280 × 720 en píxeles lógicos (escala 1). Curvas: entrada `cubic-bezier(0.22, 1, 0.36, 1)`, salida `cubic-bezier(0.4, 0, 0.2, 1)`.
**Relacionada:** `os-barra.md` (dónde vive Aura según el borde de la Barra).

## ⚠️ Lenguaje
- Se llama **Aura**. Nunca "píldora", "isla" ni "centro de notificaciones" en la interfaz.
- Las notificaciones son **"avisos"**. "No molestar".
- Tutear, frases cortas, sin signos de exclamación.

## 1. Qué es
Aura es la píldora de Borealis: cuenta **lo que pasa** en el PC. El Centro rápido es **lo que controlas** y ya no lleva avisos ni hora.

| Tipo | Contenido | Cuándo se ve |
|---|---|---|
| **Base** | Hora, fecha, clima, Tu día, temporizador, No molestar, saludo | Siempre disponible |
| **Espacio de estado** | Lo que está en curso (llamada, temporizador, cronómetro, música) reemplaza al clima mientras dura | Ver § 9 |
| **Temporal** | Avisos, privacidad (cámara, micrófono, pantalla compartida, ubicación), lo que suena, tareas en curso, Tu TV cerca (reservado) | Solo mientras la app lo usa |

Regla de oro: **todo lo interactivo, los avisos y las operaciones salen de Aura** (crecen desde ella) y vuelven a ella.

## 2. Dónde vive
| Situación | Aura |
|---|---|
| Escritorio a la vista | **Arriba**, completa. En (64, 28). Centrada arriba si las apps de la Barra están centradas |
| Ventana maximizada, o una ventana que tapa su lugar | **Baja a la Barra**, con solo hora y fecha |
| Todas las apps abierta | En la Barra |
| Ajustes (pantalla completa, sin Barra) | Oculta. La privacidad y lo urgente salen igual por encima |
| Video o juego a pantalla completa | Oculta. La privacidad y lo urgente salen por encima (ver § 6) |
| Barra arriba | **Siempre dentro de la Barra** |
| Barra a la izquierda o derecha | Arriba como siempre; cuando baja, se apila en la Barra |

### Viaje entre arriba y la Barra
- **Baja:** la Aura de arriba sube 12 px, escala a 0.96 y se desvanece (200 ms, curva de salida); 80 ms después la Aura de la Barra crece desde su ancho mínimo y aparece (320 ms, curva de entrada).
- **Sube:** al revés.
- En KDE son dos piezas distintas; el viaje continuo no es obligatorio. Lo importante: que se entienda que es la misma pieza.

## 3. Medidas y estilos
### Aura arriba (reposo)
- Alto 52, radio total, relleno 0 24, separación 12.
- Fondo `rgba(23,21,25,0.55)` + desenfoque 14 px; borde 1 px `line`; sombra `0 12px 28px rgba(0,0,0,0.35)`.
- Contenido: **hora** 22/700 blanco · punto 4 px blanco 40 % · icono del clima 20 (trazo 1.7, Peach) · **"24° Soleado"** 16/600 · punto · **"miércoles 11 de noviembre"** 16/500 `ink-muted`.
- Si en Ajustes la hora va en el widget Reloj: Aura arriba muestra solo clima y fecha.
- Si "Mostrar el clima" está apagado: hora · fecha.

### Aura en la Barra
- Alto 46, radio 23, relleno 0 18, separación 10; borde 1 px `line`; fondo blanco 6 %.
- Contenido: **hora** 17/700 · punto · **"mié 11"** 15/500 `ink-muted`. **Nunca más que hora y fecha.**
- Única excepción: la cápsula de privacidad (§ 7) y los estados de borde (aro de progreso, No molestar).

## 4. Aura ampliada
Se abre con **clic en Aura** o **tecla del logo + N**. Se cierra con **"Esc"**, clic fuera o tecla del logo + N otra vez.

### Medidas (Aura arriba)
- Crece desde la píldora: de 384 × 52 a **520 × 604**, anclada en su esquina superior izquierda (64, 28). Radio 28. Fondo `scrim-panel` (`rgba(23,21,25,0.9)`) + desenfoque 14; borde 1 px `line`; sombra `shadow-panel`.
- Si Aura está en la Barra, crece **hacia arriba**, anclada a su esquina inferior derecha, 12 px por encima de la Barra.
- Detrás, el escritorio entra en **Enfoque**: velo `rgba(23,21,25,0.6)` + desenfoque 14 px.

### Contenido (de arriba abajo, márgenes laterales 22)
1. **Cabecera:** hora 44/700 en (24, 22); fecha 15/500 `ink-muted` en (160, 36); a la derecha la pastilla **"Esc" · Cerrar** (alto 34, `fill-pill`, 13).
2. **Widgets** (desde y 88): dos tarjetas de 104 de alto, radio 20, separación 12.
   - **Clima:** degradado de cielo (#8F7AD6 → #D48A96 55 % → #F08A5F, 135°), sol con brillo; ciudad 12/600, temperatura 32/700 y "Máx. 26° · Mín. 14°" 12/600, todo en Night al 78 % (temperatura al 100 %).
   - **Tu día:** fondo `fill-card`; "TU DÍA" 12/700 Lily con espaciado 0.08em; evento 16/700; "11:30 · en 48 min" 13/500 `ink-muted`. Sin eventos: "Hoy no tienes nada más en el calendario."
3. **EN CURSO** (13/700 Peach, espaciado 0.08em). Filas de 52, radio 16, `fill-card`, relleno 0 14, separación 12, icono en caja de 32 radio 10:
   - Tarea: "Instalando Krita · 62 %" 14/600 + `BarraProgreso` (degradado dúo).
   - Música: carátula 32, canción 14/600, artista 12/500 `ink-muted`, botones Anterior (36) · Pausar (38, círculo blanco con icono Night) · Siguiente (36).
   - Si no hay nada en curso, la sección no aparece.
4. **AVISOS · <n>** (13/700 Melon) + a la derecha **"Limpiar"** (13/600 `ink-muted`). Filas de 50: icono 32 (radio 10, `fill-tile`), app o remitente 13/700, texto 13/500 `ink-muted` en una línea, hora relativa 12/500 `ink-faint` ("ahora", "5 min", "1 h", "ayer"). Clic: abre la app y lo quita. Ratón encima: "×" para quitarlo. Sin avisos: "No tienes avisos nuevos."
   - La lista se desplaza dentro de Aura si no cabe; la cabecera, los widgets y el pie no se mueven.
5. **Pie No molestar** (abajo, 18 del borde; línea `line` arriba con 14 de aire): luna Lily 18 · "No molestar" 14/600 · pastillas **30 min · 1 h · Hasta mañana** (alto 36, `fill-pill`, 13/600). Activo: "No molestar hasta las 11:27" + pastilla **"Terminar"**.

### Microinteracción (aprobada)
**Abrir:**
1. Aura crece de 384 × 52 a 520 × 604: **520 ms, curva de entrada**; el radio pasa de 26 a 28; el fondo de 55 % a 90 %.
2. La **hora sube y crece** de 22 a 44 px en el mismo tiempo. El resto de la píldora se desvanece en 160 ms.
3. Detrás, el velo y el desenfoque del escritorio entran en 380 ms (Enfoque).
4. Las secciones **suben 12 px y aparecen escalonadas** (300 ms cada una, curva de entrada): cabecera y widgets a los 160 ms → En curso 220 ms → Avisos 280 ms → No molestar 340 ms.
**Cerrar:**
1. Todas las secciones se desvanecen a la vez (120 ms).
2. A los 90 ms, Aura vuelve a la píldora: 320 ms, curva de salida; la hora baja a 22. El velo sale en 260 ms.
**Reducir movimiento:** el panel aparece y se va con un fundido de 160 ms.

## 5. Avisos temporales
- Un aviso **sale de Aura**: la píldora se estira a una tarjeta de **440 px** de ancho (alto según el contenido, mínimo 120): 420 ms, curva de entrada. Radio 26.
- Contenido: icono de la app 28 (radio 8) · "Correo · Ana" 13/600 · "ahora" 12/500 `ink-faint` / mensaje 15/500 (máx. 2 líneas) / botones a la derecha, alto 36, radio total: acción secundaria (`fill-pill`, 13/600) y principal (degradado Borealis, texto Night, 13/700). Máximo 2 acciones, las define la app.
- **Contador en el borde:**
  - El borde de 3 px es un **aro que se vacía en blanco** en el sentido del reloj; el riel vacío va en `line-strong` (blanco 22 %).
  - Duración por defecto **6 s**. Ajustes › Accesibilidad › "Tiempo de los avisos": Corto 4 s · Normal 6 s · Largo 10 s.
  - **Pasar el ratón o el foco del teclado detiene el contador**; al salir sigue desde donde iba.
  - Al vaciarse, el aviso **viaja de vuelta a Aura** (320 ms, curva de salida) y queda en la lista de Aura ampliada.
  - **Sin contador:** alarmas, batería crítica y llamadas.
  - Reducir movimiento: el aro no se anima; el aviso se va igual al terminar el tiempo.
- **Dónde sale:** desde la Aura de arriba hacia abajo; si Aura está en la Barra, hacia arriba, 12 px sobre la Barra, alineado a la derecha de Aura; en pantalla completa, desde el lugar de Aura arriba a la izquierda.
- **Varios avisos:** de uno en uno; el siguiente sale 400 ms después de que el anterior vuelve. Más de 3 en espera: uno solo, **"Llegaron <n> avisos · Ver"**.
- **En pantalla completa** solo salen: avisos de personas, alarmas, batería crítica y privacidad.

## 6. Prioridad
privacidad → aviso → tarea en curso → lo que suena → base. La privacidad y el aro de progreso **conviven** con todo.

## 7. Privacidad a la vista
- Mientras una app usa **cámara, micrófono, pantalla compartida o ubicación**, Aura lleva al inicio una **cápsula**: alto 28, radio 14, relleno 0 10, separación 6, fondo del color elegido (**Melon #FE9565** por defecto), iconos de 16 en Night con trazo 2.4.
- Se ve **siempre**: arriba, en la Barra, sobre Ajustes y sobre la pantalla completa (sola, en el lugar de Aura arriba a la izquierda, opacidad 92 %).
- Es sobre todo un **aviso**, por si la persona pierde de vista la ventana.
- Ratón encima o clic: **desplegable "EN USO AHORA"** (340 de ancho, radio 22, `scrim-panel`): una fila por app y sensor ("Videollamada usa la cámara" 13/500, icono en círculo de 28 del color elegido). **Clic en la fila → lleva a esa app** (trae su ventana al frente).
- Apagar el sensor desde aquí **no va por ahora**.
- **Color** (Ajustes › Privacidad y seguridad › PERMISOS › "Color de los sensores en uso"): Melon · Lily (#B79CFE) · Amarillo de alto contraste (#FFD84D). Con Alto contraste se usa el amarillo. No se puede apagar.
- Para dev: cámara y micrófono en uso se leen de PipeWire; pantalla compartida y ubicación, de los portales (xdg-desktop-portal). Hay que saber **qué app** (y qué ventana) usa cada sensor.

## 8. Tareas en curso: aro de progreso
- El borde de Aura (2 px) se **llena con el degradado Borealis**; riel en `line`. Varias tareas: promedio.
- Al terminar: Aura **crece** a una tarjeta de 384 × 104 con borde de 3 px del degradado: icono 44 (radio 12) · "Tienda" 12/500 `ink-muted` · **"Krita se instaló"** 16/700 · botón **"Abrir"** (alto 40, blanco, texto Night 14/700). Vuelve a la píldora a los 5 s.
- Fuentes: nuestras apps siempre; de terceros solo si informan su progreso (rastreador de tareas de KDE).

## 9. Espacio de estado
En la Aura de arriba, el lugar del **clima** es un **espacio de estado**: lo que está en curso se muestra **en lugar del clima** mientras dura (máximo 200 px; puntos suspensivos). En la Barra no cambia.

| Prioridad | Estado | Qué se ve |
|---|---|---|
| 1 | Llamada o videollamada | Teléfono (Melon) + "03:12" |
| 2 | Temporizador | Reloj de arena (Peach) + "04:32" |
| 3 | Cronómetro | Cronómetro (Peach) + "12:08" |
| 4 | Música o video | Tres barras que se mueven (Lily; quietas con Reducir movimiento) + "Canción · Artista" |
| 5 | Nada | Clima: icono + "24° Soleado" |

- Al entrar o salir un estado: fundido 200 ms y el ancho se acomoda en 420 ms, curva de entrada.
- **Lo que suena:** al cambiar de canción, Aura crece 4 s con carátula 32 · canción 14/600 · artista 12/500 · Pausar/Reproducir. Fuente: MPRIS.

## 10. Tu día y temporizador
- **Evento próximo:** 10 min antes, tarjeta "Reunión de diseño · en 10 min" con contador de 6 s.
- **Temporizador:** ocupa el espacio de estado; al terminar suena como **alarma** (sin contador).
- Calendario local de Borealis: **por definir** con dev (evitar piezas pesadas que no sirvan en Lite).

## 11. No molestar
- Desde el pie de Aura ampliada: **30 min · 1 h · Hasta mañana** (hasta las 7:00).
- Activo: Aura arriba con fondo `#2A2633`, borde 1.5 px Lily, luna Lily 18 + **"No molestar · quedan 45 min"** 15/500 + punto + hora. En la Barra: solo el borde Lily.
- No sale ningún aviso, salvo los urgentes y las apps permitidas en Ajustes › Apps › AVISOS.
- Al terminar: **"Llegaron <n> avisos mientras tanto · Ver"** con contador de 6 s. Si no llegó nada, nada.

## 12. Saludo al entrar
- Primer inicio de sesión del día: **"Buenos días, <nombre>"** (5:00–11:59), **"Buenas tardes, <nombre>"** (12:00–18:59), **"Buenas noches, <nombre>"** (19:00–4:59), 2,5 s; luego la hora (fundido 200 ms, ancho 420 ms).
- Se apaga en Ajustes › Escritorio y Barra › AURA › "Saludo al entrar".

## 13. Tu TV cerca (reservado)
No se construye ahora.

## 14. Ajustes que tocan Aura
- Escritorio y Barra › AURA: La hora se muestra en (Aura · Widget Reloj) · Mostrar el clima · Saludo al entrar · Mostrar segundos.
- Escritorio y Barra › WIDGETS: Reloj (apagado por defecto) · Clima · Ubicación del clima.
- Accesibilidad: Tiempo de los avisos · Reducir movimiento.
- Privacidad y seguridad › PERMISOS: Color de los sensores en uso.
- Apps › AVISOS: por app, "Permitir avisos" y "Puede avisarte en No molestar".

## 15. Teclado, ratón, táctil y lector de pantalla
| Acción | Ratón | Teclado | Táctil |
|---|---|---|---|
| Abrir Aura ampliada | Clic en Aura | Tecla del logo + N | Tocar Aura |
| Cerrar | Clic fuera | "Esc" | Tocar fuera |
| Moverse dentro | — | Tab / flechas | Deslizar la lista |
| Aviso temporal | Clic = abrir; encima = pausa | Tecla del logo + N lo enfoca (pausa); "Enter" abre; "Esc" lo devuelve a Aura | Tocar = abrir; deslizar arriba = devolverlo |
- Lector de pantalla: "Aura, 10:42, 24 grados soleado, miércoles 11 de noviembre". Alarmas, batería crítica y privacidad con prioridad alta ("Cámara en uso por Videollamada"). El contador no corre mientras el lector lee el aviso.

## 16. Lite (LXQt)
- Misma lógica y textos. Sin desenfoque (fondos al 94 %), sin sombra. Fundidos de 120 ms. El aro de progreso y el contador sí van.

## 17. Cómo se construye (para dev)
- **Servicio "Aura"** en segundo plano que junta: avisos (Aura reemplaza las ventanitas de avisos de Plasma; apagar las de Plasma), MPRIS, rastreador de tareas de KDE + nuestras apps, PipeWire y portales para los sensores, clima (Open-Meteo: sin cuenta ni clave; la ciudad se guarda solo en el PC) y el calendario local.
- **Dos piezas visuales en QML:** Aura arriba (capa propia) y Aura en la Barra (parte de "Barra Borealis"). Tarjetas temporales y Aura ampliada como capa encima de todo.
- **Privacidad primero:** nada de lo que pasa por Aura sale del PC.
- **Puntos a probar:** capa encima de pantalla completa; saber qué app usa cada sensor; que los avisos de Plasma no salgan duplicados; fluidez de la microinteracción en la máquina virtual.

## Para validar en la máquina virtual
- Los seis casos del prototipo de baja fidelidad y la ampliada de alta.
- Aura en los cuatro bordes de la Barra.
- Un aviso mientras hay un video a pantalla completa.
Cualquier diferencia: anotarla en `docs/notas-para-diseno.md`.
