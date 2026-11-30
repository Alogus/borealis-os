# Entrega a dev (Borealis OS): Aura · v2 (2026-11-16)

**Estado:** lista para dev. **Reemplaza a la v1 del 2026-11-11** (la v1 convertía a Aura en la tarjeta del aviso; eso se descartó).
**Prototipo (manda sobre el texto):** `docs/prototipos/aura/prototipo.html` · https://claude.ai/artifact/7e1rqjHBRSRMjoj15biWeG
**Concepto aprobado:** `claude/os-aura-concepto.md` (iteraciones 1 a 4). **Tamaños:** `entregas/os-parche-proporciones.md`. **Notas de dev que responde:** `claude/os-notas-de-dev.md`.
**Medidas:** píxeles lógicos (lienzo 1280 × 720). Curvas: entrada `cubic-bezier(0.22,1,0.36,1)`, salida `cubic-bezier(0.4,0,0.2,1)`.

## ⚠️ Lenguaje
- **"Aura"**, **"Avisos"** (nunca "notificaciones"), **"No molestar"**, **"Modo Cine"**.

## 0. Empieza por aquí: el Servicio Aura (C++)
Dev ya comprobó que Plasma no deja que una pieza QML reciba los avisos. **Lo primero de esta ficha es el Servicio Aura** (programa propio en segundo plano): recibe los avisos del sistema (reemplaza las ventanitas de Plasma, que se apagan, y la campana de la Barra), la fila de espera, el filtro de pantalla completa y Modo Cine, el tiempo configurable, la música (MPRIS), las tareas en curso (rastreador de tareas de KDE + nuestras apps), los sensores (PipeWire y portales del sistema, xdg-desktop-portal), el clima (Open-Meteo, solo si hay ciudad) y el calendario local. **Nada sale del PC.**
Orden sugerido de entregas: (1) Servicio + escalones 1 y 2 (reposo y línea) · (2) perilla de canales, música y descarga · (3) tarjeta, reproductor en miniatura y ampliada · (4) privacidad, No molestar, pantalla completa, Modo Cine y borde de pantalla.

## 1. Qué es
**La voz de Borealis: un solo lugar, siempre en el mismo sitio, que cuenta lo que pasa sin interrumpir.** Nunca toma el foco del teclado ni tapa lo que la persona hace. No hay ventanas sueltas de avisos: todo pasa por Aura.

## 2. La escalera: 4 escalones
La píldora **nunca se transforma en otra cosa**: lo que crece cuelga de ella y siempre vuelve a su lugar.
| Escalón | Qué se ve | Se llega | Se va |
|---|---|---|---|
| **1 · Reposo** | Hora · clima · fecha (o el canal elegido) | Siempre | — |
| **2 · Línea** | En la misma píldora, una sola línea: icono de la app · **quién o qué** (negrita) · mensaje con "…" | Llega un aviso | Su tiempo (borde) o se descarta |
| **3 · Tarjeta** | Cuelga de la píldora (debajo; encima si Aura está en la Barra, a 12 px): mensaje completo y acciones | Clic en la línea | Clic fuera, "Esc", una acción o su tiempo |
| **4 · Ampliada** | La de la v1 (§ 8) | Clic en Aura en reposo, o tecla del logo + "N" | "Esc", clic fuera |
- **Alarma, llamada, batería crítica:** van directo al escalón 3, sin contador, hasta que la persona responde.

## 3. Medidas
| | Normal | Compacto |
|---|---|---|
| Aura en el escritorio | **470 × 52, tamaño fijo**, en (64, 28); radio total; relleno 0 24 | **400 × 40** en (12, 12); relleno 0 16 |
| Texto | hora 22/700 · resto 16 | hora 16/700 · resto 13 |
| Aura en la Barra | alto 46; **el ancho cambia según lo que muestra** | alto 38 |
- Estilo: fondo `rgba(23,21,25,0.55)` + desenfoque 14; borde 1 px blanco 14 %; sombra `0 12px 28px rgba(0,0,0,.35)`.
- En el escritorio, lo que no cabe se corta con "…": Aura **no cambia de ancho**.
- En la Barra, **ancho estable**: números tabulares y espacio reservado para el caso más largo ("999 min", "100 %"), para que no salte cada segundo.

## 4. Reposo
- **Fecha:** "Lun 16 Nov" (3 letras del día, número, 3 letras del mes). **Hora según la región** (Colombia: "9:40 a. m."; se cambia en Ajustes › Sistema › Formato de hora).
- **Clima:** "24° Soleado". **Apagado hasta que la persona elige su ciudad** (Bienvenida paso "¿Dónde estás?" o Ajustes): sin ciudad, Aura muestra hora · fecha y no consulta internet (correcto como lo hizo dev).
- **Avisos sin ver:** campana + número junto a la hora. Clic → ampliada en Avisos.
- Si la hora va en el widget Reloj (Ajustes): clima y fecha. En la Barra **nunca** desaparece la hora.

## 5. La perilla de canales
Aura es una **perilla**: reposo · música · descarga · **un canal por cada app con avisos sin ver**.
- **Rueda del ratón sobre Aura** = girar entre canales.
- **Indicador:** puntos verticales a la derecha, a 15 px del borde; el actual largo al 100 %, los vecinos al 55 %, luego 30 % y los extremos al 18 %.
- Lo que empieza (música, descarga) hace **rodar** a Aura a su canal. Un aviso nuevo rueda hasta Aura, cuenta su tiempo y **rueda de vuelta al canal donde estaba la persona**.
- **"La línea pasa":** lo de un canal sube y se va, lo nuevo entra desde abajo (260 ms, curva de entrada). Es la misma pieza que cambia lo que dice, nunca una ventana nueva.

## 6. Avisos (escalón 2)
- **El borde es el tiempo:** el aro del borde se **vacía con el degradado**; al terminar queda un brillo breve de "restablecerse". Pasar el ratón lo detiene. Tiempo: Ajustes › Accesibilidad › "Tiempo de los avisos" (Corto 4 s · **Normal 6 s** · Largo 10 s).
- **Varios:** de uno en uno; más de 3 seguidos → una línea "Llegaron 5 avisos". Varios de la misma app se juntan ("Correo · 3 mensajes nuevos").
- **Ninguno se pierde:** todo queda en la ampliada y en su canal.
- **Iconos:** las apps de terceros con **su propio icono**. Sin nombre de app → "Aviso" con icono neutro; nunca nombres técnicos (dev ya lo hace).
- **Un solo brillo, nunca parpadeo:** cuando quedan avisos sin ver, el borde hace **una** pasada aurora y se queda quieto con el número. Con "Reducir movimiento": solo el número.
- **El borde se usa para una cosa a la vez:** tiempo del aviso **o** progreso. Si hay aviso, el progreso espera.

## 7. Canales de música y descarga
- **Música:** a la izquierda **título · artista** (con "…") y a su derecha **"1:36 / 6:52"**; debajo, la **línea de reproducción** (2 px, degradado) que llega hasta donde empiezan los controles; **anterior · pausa · siguiente** al borde derecho. Igual en la Barra, más compacto.
- **Reproductor en miniatura:** clic en Aura con música → cuelga **al pie de Aura** (debajo en el escritorio; encima de la Barra a 12 px, alineado con su Aura): portada, título, artista, salida de sonido, línea con tiempo y tiempo restante, controles. **Se arrastra** por su tirador y se queda donde se suelta; **–** vuelve a Aura y Aura **se queda en el canal de música** (aunque llegue un aviso) hasta que la persona gire la perilla; **×** lo cierra. La próxima vez se abre otra vez al pie de Aura. Al pasar a ventana maximizada, Aura conserva el canal de música.
- **Descarga o tarea en curso:** nombre · **%** · **tiempo que falta**; el borde se llena con el degradado. Al terminar, aviso en línea: "Descarga terminada · tardó 4 min" (nuestras apps: "Krita se instaló · Abrir").

## 8. Aura ampliada (escalón 4) · se mantiene de la v1
Se abre con **clic en Aura** o **tecla del logo + N**. Se cierra con **"Esc"**, clic fuera o tecla del logo + N otra vez.

### Medidas (Aura arriba)
- Crece desde la píldora: de 470 × 52 a **520 × 604**, anclada en su esquina superior izquierda (64, 28). Radio 28. Fondo `scrim-panel` (`rgba(23,21,25,0.9)`) + desenfoque 14; borde 1 px `line`; sombra `shadow-panel`.
- Si Aura está en la Barra, crece **hacia arriba**, anclada a su esquina inferior derecha, 12 px por encima de la Barra.
- Detrás, el escritorio entra en **Enfoque**: velo `rgba(23,21,25,0.6)` + desenfoque 14 px.

### Contenido (de arriba abajo, márgenes laterales 22)
1. **Cabecera:** hora 44/700 en (24, 22); fecha 15/500 `ink-muted` en (160, 36); a la derecha (18 del borde, y 22) la pastilla **"Esc" · Cerrar** (alto 34, `fill-pill`, 13).
2. **Widgets** (desde y 88): dos tarjetas de 104 de alto, radio 20, separación 12.
   - **Clima:** degradado de cielo (#8F7AD6 → #D48A96 55 % → #F08A5F, 135°), sol con brillo; ciudad 12/600, temperatura 32/700 y "Máx. 26° · Mín. 14°" 12/600, todo en Night al 78 % (temperatura al 100 %).
   - **Tu día:** fondo `fill-card`; "TU DÍA" 12/700 Lily con espaciado 0.08em; evento 16/700; "11:30 · en 48 min" 13/500 `ink-muted`. Sin eventos: "Hoy no tienes nada más en el calendario."
3. **EN CURSO** (13/700 Peach, espaciado 0.08em). Una fila por cosa (alto 52, radio 16, `fill-card`, relleno 0 14, separación 12, icono en caja de 32 radio 10):
   - Tarea: "Instalando Krita · 62 %" 14/600 + `BarraProgreso` (degradado dúo).
   - Música: carátula 32, canción 14/600, artista 12/500 `ink-muted`, botones Anterior (36) · Pausar (38, círculo blanco con icono Night) · Siguiente (36).
   - Si no hay nada en curso, la sección no aparece.
4. **AVISOS · <n>** (13/700 Melon) + a la derecha **"Limpiar"** (13/600 `ink-muted`). Filas de 50: icono 32 (radio 10, `fill-tile`), app o remitente 13/700, texto 13/500 `ink-muted` en una línea con puntos suspensivos, hora relativa 12/500 `ink-faint` ("ahora", "5 min", "1 h", "ayer"). Clic en un aviso: abre la app y lo quita. Pasar el ratón: aparece una "×" para quitarlo. Sin avisos: "No tienes avisos nuevos."
   - La lista se desplaza dentro de Aura si no cabe; la cabecera, los widgets y el pie no se mueven.
5. **Pie No molestar** (abajo, 18 del borde; línea `line` arriba con 14 de aire): icono de luna Lily 18 · "No molestar" 14/600 · pastillas **30 min · 1 h · Hasta mañana** (alto 36, `fill-pill`, 13/600). Activo: "No molestar hasta las 11:27" + pastilla **"Terminar"**.

### Microinteracción (aprobada; pedido de Andrés: "muy bonita")
**Abrir:**
1. Aura crece de 470 × 52 a 520 × 604: **520 ms, curva de entrada**; el radio pasa de 26 a 28; el fondo de 55 % a 90 %.
2. La **hora sube y crece** de 22 a 44 px en el mismo tiempo. El resto de la píldora (clima y fecha) se desvanece en 160 ms.
3. Detrás, el velo y el desenfoque del escritorio entran en 380 ms (Enfoque).
4. Las secciones **suben 12 px y aparecen escalonadas** (300 ms cada una, curva de entrada): cabecera y widgets a los 160 ms → En curso 220 ms → Avisos 280 ms → No molestar 340 ms.
**Cerrar:**
1. Todas las secciones se desvanecen a la vez (120 ms).
2. A los 90 ms, Aura vuelve a la píldora: 320 ms, curva de salida; la hora baja a 22. El velo sale en 260 ms.
**Reducir movimiento:** sin crecimiento ni escalonado: el panel aparece y se va con un fundido de 160 ms.
- 🆕 Arriba queda reservado el lugar de **"Pregúntale a Aura"** (asistente, no entra en la alfa): no se dibuja todavía, pero el diseño no debe ocuparlo.

## 9. Privacidad a la vista · se mantiene de la v1
- Mientras una app usa **cámara, micrófono, pantalla compartida o ubicación**, Aura lleva al inicio una **cápsula**: alto 28, radio 14, relleno 0 10, separación 6, fondo del color elegido (**Melon #FE9565** por defecto), iconos de 16 en Night con trazo 2.4 (uno por sensor en uso).
- Se ve **siempre**: arriba, en la Barra, sobre Ajustes y sobre la pantalla completa (ahí, sola, en el lugar de Aura arriba a la izquierda, opacidad 92 %). Es la única excepción a "solo hora y fecha" en la Barra.
- **Para qué sirve (aclarado por Andrés, 2026-11-11):** es sobre todo un **aviso**, por si la persona pierde de vista la ventana donde está usando la cámara o el micrófono.
- Pasar el ratón o clic en la cápsula: sale un **desplegable "EN USO AHORA"** (340 de ancho, radio 22, `scrim-panel`) con **la app que lo está usando**: una fila por app y sensor, con el icono del sensor en círculo de 28 del color elegido y "Videollamada usa la cámara" 13/500. **Clic en la fila → lleva a esa app** (trae su ventana al frente, aunque esté minimizada o en otro Espacio).
- Apagar el sensor desde aquí **no va por ahora**. Se profundiza cuando se tome ese desarrollo.
- **Color** (Ajustes › Privacidad y seguridad › PERMISOS › "Color de los sensores en uso"): **Melon** (predeterminado) · **Lily** (#B79CFE) · **Amarillo de alto contraste** (#FFD84D). Con Alto contraste activo se usa el amarillo. No se puede apagar. Texto del subpanel: **Elige el color que mejor veas. Solo te ofrecemos colores que siempre se distinguen del resto de Borealis, y este aviso no se puede apagar: así siempre sabes cuándo una app usa tu cámara, tu micrófono o tu ubicación.**
- Para dev: cámara y micrófono en uso se leen de PipeWire; pantalla compartida y ubicación, de los portales del sistema (xdg-desktop-portal). Hay que poder saber **qué app** (y qué ventana) usa cada sensor para llevar a ella con el clic.

## 10. Dónde vive según lo que hace la persona
| Situación | Aura | Avisos |
|---|---|---|
| Escritorio a la vista | Arriba a la izquierda | Línea en la píldora; tarjeta hacia abajo |
| Ventana maximizada, ventanas acomodadas, Todas las apps | En la Barra | Línea en la Aura de la Barra (crece hacia la izquierda, máx. 420); tarjeta hacia arriba |
| Pantalla completa (video, juego) | Oculta | **La seguridad siempre se ve** en una **Aura mínima** solo con iconos (se ajusta a ellos), arriba a la izquierda. Pasan **personas, alarmas y lo terminado** (descarga, Portal) en una línea que se va. Lo que está en curso no interrumpe |
| **Modo Cine** | Oculta | No interrumpe nada hasta salir, salvo la seguridad en la Aura mínima. La persona elige qué deja pasar: Alarmas · Personas · Terminados (por defecto, **solo alarmas**). Se activa desde la ampliada. Todo queda contado en Aura |
| Ajustes | Oculta | Seguridad y urgentes por encima |
| No molestar | Ver § 11 | No sale ninguna línea; solo crece el número |

## 11. No molestar
- Se activa desde el pie de la ampliada (30 min · 1 h · Hasta mañana).
- Aura muestra **hora → luna → tiempo que queda (en Lily)**, sin la palabra "No molestar". **El borde Lily se vacía** con el tiempo restante.
- Al terminar: línea "Llegaron <n> avisos mientras no molestabas".

## 12. Saludo
- Aparece **cada vez que se desbloquea** el equipo e inicia sesión, donde esté Aura, según la hora: **Buenos días / Buenas tardes / Buenas noches, <primer nombre>**. Al desbloquear (no al iniciar sesión): **"Hola de nuevo, <nombre>"**.
- 🆕 Respuesta a dev (el saludo pasaba muy rápido): **sale cuando el escritorio terminó de cargar** y dura **4,5 s**; luego rueda a reposo. Texto en **Montserrat 700, 18 (Compacto 14)** 🆕 (tipografía, 2026-11-29).

## 13. Borde de toda la pantalla
- Solo para lo que pide atención: **personas, alarmas y lo crítico**. **Una sola pasada** del degradado por el borde de la pantalla, **1,2 s**. Con "Reducir movimiento": un brillo quieto.
- Ajustes › Accesibilidad: "Borde de la pantalla en avisos" (encendido) · "También sobre videos y juegos" (apagado). No va en Lite.

## 14. Teclado, ratón y lector
- Aura **nunca toma el foco**. Tecla del logo + "N" abre la ampliada con el foco en el primer aviso; "Esc" cierra.
- En la línea o la tarjeta con teclado: tecla del logo + "N" lleva el foco ahí; "Enter" abre, "Supr" descarta.
- Ratón: clic abre; rueda gira canales; pasar el ratón detiene el tiempo.
- Lector de pantalla: lee cada aviso una vez al llegar ("Aviso de Correo: Laura, ¿Almorzamos hoy?") sin mover el foco; los de personas y alarmas, con prioridad.

## 15. Lite (LXQt)
- Misma escalera y canales. Sin rueda animada (fundido de 120 ms), sin brillo, sin borde de pantalla, sin desenfoque (fondo 94 %).

## 16. Cómo se construye (para dev)
- **Servicio Aura** (C++, § 0) + **dos piezas QML**: Aura arriba (capa propia) y Aura en la Barra (dentro de "Barra Borealis"). Tarjetas, reproductor, Aura mínima y ampliada: capa encima de todo, también sobre pantalla completa.
- **Apagar** las ventanitas de avisos de Plasma y la campana cuando el servicio esté listo; no deben salir duplicados.
- Lo que dev ya construyó de la v1 (Aura arriba, viaje a la Barra, ampliada, No molestar, música y aro) **se reutiliza**: se ajusta a esta ficha.
- **Puntos a probar y traer a diseño:** capa sobre pantalla completa; saber qué app y ventana usa cada sensor; fluidez de la rueda y la ampliada en la máquina virtual; arrastrar el reproductor sin que robe el foco.

## Para validar en la máquina virtual
- Un aviso en el escritorio, con ventana maximizada y sobre un video a pantalla completa.
- Girar la perilla con la rueda entre reposo, música, descarga y apps.
- No molestar y Modo Cine: nada interrumpe; todo queda contado.
- Con y sin ciudad elegida (clima apagado sin ciudad).
- Normal y Compacto.
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
