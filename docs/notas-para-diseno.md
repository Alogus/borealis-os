# Notas para el chat de diseño

Aquí dev anota lo que no se pudo hacer como dice una ficha, o lo que se ve distinto al probar. Andrés lo lleva al chat de diseño. Una entrada por tema, con fecha y ficha.


## 2026-11-12 · Alfa 0.1 "Hola, Borealis"
1. **Aviso de actualizaciones apagado.** El aviso de Plasma (Discover) consultaba internet solo. Lo apagamos por la regla de cero telemetría. Hoy el sistema **no busca actualizaciones por su cuenta**. Falta decidir el valor por defecto de "Actualizar solo" (Ajustes › Sistema), porque las correcciones de seguridad importan.
2. **Prueba de conexión apagada.** Fedora llamaba a fedoraproject.org cada pocos minutos para saber si hay internet. Al apagarla, el sistema **ya no detecta solo** las redes wifi que piden iniciar sesión (hotel, aeropuerto). Hay que decidir si se activa con un servidor propio o desde Ajustes.
3. **La hora sí se sigue sincronizando por internet** (servidores públicos de hora). Sin eso fallan las páginas seguras. Hay que decidir si se avisa en "Lo que Borealis no hace" o en Privacidad.
4. **Por dentro el sistema todavía dice "fedora"** (el identificador técnico). Lo usan herramientas como toolbox y Discover. En pantalla se ve "Borealis OS".
5. **Algunos paquetes de Fedora siguen instalados** (fondos y aspectos) porque Plasma depende de ellos. Se borraron sus imágenes, así que no se ven.
6. **Fondo Aurora:** se genera con la misma fórmula del sistema de diseño (tres resplandores sobre `night-ground`). Lleva un ruido muy leve para que el degradado no se vea en escalones.
7. **Arranque:** el logo respira con la medida de "Preparando tu PC" (opacidad 0,75 ↔ 1, escala 1 ↔ 1,04, 2,6 s), centrado sobre `night`, a un 14 % del ancho de la pantalla. "Iniciar la versión anterior" todavía no aparece en el arranque; hoy se hace desde el menú de GRUB.
8. **Apps:** se apagó el repositorio de apps de Fedora y queda Flathub (lo que usará la Tienda).
9. **Firefox** viene con Fedora; le apagamos la telemetría, los estudios, Pocket y los patrocinados, y la página de inicio de Fedora.

## 2026-11-12 · Alfa 0.2 · La Barra (`entregas/os-barra.md`)
Hecho como dice la ficha: pastilla con desenfoque y borde fino, separador, apps fijadas, "+" punteado, apps abiertas sin fijar tras un separador, punto de app abierta, estados (ratón encima, foco de teclado con aro degradado, presionado), menús, mover con ratón y con teclado, tecla del logo + "T", nombres para el lector de pantalla.

Provisional en esta alfa (llega con su propia ficha):
1. **Logo:** abre el panel de apps de Plasma hasta la Alfa 0.4 (Todas las apps). El botón todavía no tiene el círculo `fill-pill` de 46 × 46 ni el aro de "Todas las apps abierta".
2. **"+":** abre ese mismo panel. Para fijar, se arrastra una app hasta la Barra o se usa su menú. El modo "Tus apps a la mano" llega con Todas las apps.
3. **Aura en la Barra:** por ahora está el reloj de Plasma (Aura llega en la 0.3).
4. **Centro rápido:** por ahora es la bandeja de Plasma (wifi, sonido y batería visibles; el resto en su flecha). No tiene ficha propia todavía.
5. **Comportamiento y borde:** queda "Siempre visible" y "Abajo". Se cambian desde Ajustes en la 0.5 (hoy, desde la edición de paneles de Plasma).
6. **Apps fijadas por defecto:** Archivos, Navegador (Firefox) y Tienda, con los iconos de trazo del lienzo. **Diseño debe confirmar esta lista.** Cupo: 8 (distribución Equilibrada); al llenarse, "Fijar" dice "Ya no quedan lugares libres".
7. **"Ocultar"** no está en el menú todavía: falta definir en qué se diferencia de "Dejar de fijar" (¿sigue en la primera fila de Todas las apps?).

Por probar en la máquina virtual (puntos de la § 13):
- El nombre encima de la app usa el globo de Plasma (su propio estilo y demora), no la pastilla `scrim-light` a 500 ms.
- Separación de la Barra a los bordes: Plasma usa su propio margen al flotar; hay que medir si da 16/14.
- Ventana maximizada: Plasma "despega" la Barra flotante y la pega al borde. Hay que ver si se puede reservar 90 px como pide la ficha.
- Sin sombra debajo de la Barra en esta alfa.

**Prueba en la máquina virtual (2026-11-12, primera versión de la 0.2):**
- ✅ Pastilla, apps fijadas con iconos de trazo, "+", separadores, app abierta sin fijar con su punto, ratón encima, menú y "Fijar".
- ⚠️ **Tecla del logo + "T"** ya era un atajo de Plasma: abre el editor de mosaicos (acomodar ventanas en zonas). Se lo quitamos a ese editor, que queda sin atajo. **Diseño debe confirmar** si la tecla del logo + "T" se queda para la Barra.
- ⚠️ El botón del logo se ve más pequeño que en el lienzo y sin su círculo: es el lanzador de Plasma, provisional hasta la 0.4.
- ⚠️ La Barra queda muy cerca de los lados de la pantalla. Plasma usa su propio margen al flotar; los 16/14 de la ficha no se pueden fijar desde fuera. Se revisa cuando la Barra tenga su propia ventana.
- ⚠️ **Teclado en la Barra:** el aro aparecía con tecla del logo + "T", pero las flechas y "Enter" no llegaban a la Barra. Plasma solo le da el teclado si lo pide la barra completa. Corregido en la siguiente versión; pendiente de probar.
- ⚠️ **Bandeja:** sus ajustes vienen fijos dentro de Plasma. En lugar de la bandeja, la Barra lleva sueltas las piezas de wifi, sonido, batería y la campana de avisos. Lo que se pierde por ahora: **los iconos que algunas apps ponen en la bandeja** (por ejemplo, apps de chat). Se resuelve con el Centro rápido.
- El reloj provisional muestra la fecha antes de la hora ("jue 12 14:42"); Aura (0.3) lo reemplaza con "10:42 · mié 11".

**Prueba final de la 0.2 (2026-11-12):**
- ✅ Teclado: tecla del logo + "T", flechas y "Enter" funcionan (Plasma tarda un poco en responder dentro de la máquina virtual; se mide de verdad en hardware real, Alfa 0.8).
- ✅ Tecla del logo abre el panel de apps. Derecha: red, sonido, batería y avisos.
- ✅ Ventana maximizada: llega hasta el borde de la Barra y no queda tapada.
- ⚠️ **Con una ventana maximizada la Barra deja de flotar**: Plasma la pega al borde de la pantalla y pierde la forma de pastilla. La ficha pide que siga flotando y reserve 90 px. Para eso la Barra necesita su propia ventana en vez del panel de Plasma. **Decidir si vale la pena** (es trabajo grande) o si se acepta el comportamiento de Plasma.
- ⚠️ En ese modo pegado, el **punto de app abierta queda fuera de la pantalla**. Si se acepta el modo pegado, propongo poner el punto dentro de la ficha, abajo.
- Una rayita lila aparece arriba del logo (probablemente del panel de apps provisional de Plasma). Se va con Todas las apps (0.4).
- Sin probar todavía: escala de pantalla 125 % y 150 %, y los bordes Arriba/Izquierda/Derecha (llegan con Ajustes, 0.5).

## 2026-11-12 · Alfa 0.3 · Aura (`entregas/os-aura.md`), parte 1 de 4
La ficha se construye en cuatro partes para que cada prueba sea corta: (1) Aura arriba, viaje a la Barra, saludo, Aura ampliada, lista de avisos y No molestar · (2) avisos que salen de Aura con contador · (3) música y tareas con aro de progreso · (4) privacidad.

Decisiones de dev que diseño debe confirmar:
1. **Clima apagado hasta que la persona elija su ciudad.** Consultar el clima es ir a internet (Open-Meteo); por la regla de cero telemetría no se hace sin que la persona lo pida. Mientras tanto Aura muestra "hora · fecha" (lo que la ficha pide con el clima apagado) y en Aura ampliada **no sale la tarjeta de Clima**: Tu día ocupa todo el ancho. La ciudad se elige en la Bienvenida o en Ajustes.
2. **Tu día:** el calendario local está "por definir" en la ficha. Por ahora siempre dice "Hoy no tienes nada más en el calendario."
3. **Hora en 24 horas** ("14:42"). Si diseño prefiere seguir el formato del país (p. ej. "2:42 p. m."), se cambia en una línea.
4. **Saludo:** usa el primer nombre de la cuenta. Tamaño no definido en la ficha; va en 18/600.

Lo que en esta parte queda distinto:
- Los avisos todavía salen en las ventanitas de Plasma (y sigue la campana en la Barra). Aura ampliada ya los lista. La parte 2 los reemplaza.
- Sin sombra debajo de la Aura de arriba.
- "Todas las apps abierta" todavía no baja Aura a la Barra (el panel de apps es de Plasma; llega con la 0.4).

**Prueba de la parte 1 (2026-11-12):** ✅ Aura arriba con hora · fecha · ✅ baja a la Barra al tapar su lugar (Andrés: "la microinteracción es buena") · ✅ Aura ampliada desde el escritorio y desde la Barra · ✅ aviso en la lista, "×" al pasar el ratón · ✅ No molestar con luna, "quedan 30 min" y borde Lily. Pendiente: ver el saludo al primer inicio del día siguiente (el primer saludo quedó detrás de Konsole).

### Aura, parte 2: avisos temporales (provisional)
- ⚠️ **Plasma no deja que una pieza como Aura reciba los avisos del sistema.** Esa tarea solo la puede hacer un programa propio en segundo plano (el "Servicio Aura" de la § 17 de la ficha), escrito en C++. **Diseño debe decidir cuándo priorizarlo**: es más trabajo que una alfa normal, pero también abre la privacidad (cámara y micrófono) y el aviso que crece desde Aura.
- Mientras tanto: los avisos de Plasma **salen arriba a la izquierda** (desde el lugar de Aura), duran **6 s** y llevan el **aspecto de Borealis** (tarjeta oscura 90 %, borde fino, esquinas redondas). Plasma ya trae: barra de tiempo que se detiene con el ratón, historial y No molestar.
- No se logra todavía: que el aviso **crezca desde la píldora**, el **aro blanco que se vacía** en el borde, el ancho de 440, "Llegaron <n> avisos · Ver", ni el aviso de fin de No molestar.
- El mismo aspecto lo toman los demás paneles de Plasma (wifi, sonido) y el **nombre encima de cada app de la Barra** (ahora es una pastilla `scrim-light`, como pide la ficha de la Barra).
- La campana de la Barra sigue: Plasma la necesita para recibir los avisos.
- Prueba (2026-11-12): el aviso sale arriba a la izquierda con la tarjeta Borealis ✅, pero **queda encima de Aura** y, al ser 90 % opaca, se leía Aura debajo y se veían costuras finas en las esquinas. Se cambió el fondo de avisos y paneles de Plasma a **`night` opaco**. Plasma no deja moverlos más abajo para que salgan "desde" Aura.
- Prueba (2026-11-12, noche): ✅ sin costuras en avisos, paneles y Barra. La píldora de Aura se asomaba sobre el borde de arriba del aviso; ahora **Aura se esconde mientras hay un aviso en pantalla** y vuelve cuando se va (más cerca de "el aviso sale de Aura").

**Prueba de la parte 2 (2026-11-13):** ✅ aviso arriba a la izquierda, limpio, sin costuras y sin Aura asomándose.
- ⚠️ **Saludo:** se ve, pero Andrés lo encuentra **casi imperceptible: pasa muy rápido**. Dura 2,5 s como dice la ficha, pero sale mientras el escritorio todavía está cargando. **Para diseño:** ¿más tiempo (p. ej. 4–5 s), o que espere a que el escritorio termine de cargar, o las dos?

### Aura, parte 3: lo que suena y tareas en curso
Hecho: aro de progreso con el degradado en el borde de Aura (arriba y en la Barra) · espacio de estado arriba con las tres barras Lily y "Canción · Artista" (máx. 200 px) · EN CURSO en Aura ampliada con la tarea ("… · 62 %" y barra dúo) y la música (carátula, Anterior · Pausar · Siguiente).
Pendiente o distinto:
- **Al terminar una tarea**, la tarjeta "Krita se instaló · Abrir" todavía no sale; Plasma muestra su propio aviso de tarea terminada. Llega con la Tienda (nuestras apps avisan) o con el Servicio Aura.
- **Al cambiar de canción**, Aura todavía no crece 4 s con la carátula.
- Temporizador, cronómetro y llamada (prioridades 1–3 del espacio de estado): no hay de dónde leerlos todavía (no hay app de reloj de Borealis).
- EN CURSO muestra hasta 2 tareas a la vez.

## 2026-11-13 · PAUSA del trabajo visual (pedido de diseño)
Diseño va a dibujar y aprobar en el lienzo todo lo que entra en la beta. Dev no sigue con la parte visual hasta recibir las fichas revisadas (incluida una nueva `os-aura.md` y `os-parche-proporciones.md`).
- La **parte 3 de Aura** (música y tareas) quedó construida pero **sin probar**; se revisa contra la ficha nueva.
- Avisos, lo no visual: **recibir los avisos del sistema, la fila de espera, el filtro en pantalla completa y el tiempo configurable necesitan el Servicio Aura** (programa propio en C++). Hoy los recibe Plasma; **no está avanzado**, así que no se empezó. Es lo primero a planear al retomar.
- Hecho: si una app no trae nombre de verdad (como `notify-send`), la lista de Aura la trata como "sin nombre" y no muestra el nombre técnico. Las ventanitas de Plasma (provisionales) sí lo siguen mostrando y no se puede cambiar.

## 2026-11-16 · Barra v2 (`fichas/os-barra.md`), entrega 1 de 3: piezas y estados
Se retoma tras la pausa. Respuestas de diseño del 2026-11-15 aplicadas: manda la ficha v2 sobre el prototipo del zip (anterior); se acepta que Plasma pegue la Barra al borde con ventana maximizada; punto de app abierta dentro de la ficha; miniaturas de grupo y "Ocultar" quedan para las fichas de Ventanas y Todas las apps; fijadas por defecto Archivos, Firefox, Tienda y Ajustes; tecla del logo + "T" se queda.

Hecho en esta entrega: cada app con **su propio icono** (ya no hay iconos de trazo para Archivos, Firefox ni Tienda) · **mismo aro** con ratón y teclado (3 px, 3 de aire, radio + 6, fondo `#26212B`) · tamaños **Normal y Compacto** · "Fijar en la Barra" / "Quitar de la Barra" · **sin límite fijo**: el "+" desaparece al llenarse y sale "La Barra está llena…" (Melon 15/600, 1,8 s, fundido) · punto de app abierta **dentro** de la ficha y **raya de 16 × 4** para la ventana al frente · **etiqueta emergente Borealis** con el nombre a los 0,5 s.

Distinto o provisional:
- **Tamaño:** mientras Ajustes no exista se cambia con el comando `borealis-barra normal` / `borealis-barra compacto`.
- **Etiqueta con el nombre:** por ahora sale también en las apps abiertas (las miniaturas llegan en la entrega 2).
- **"La Barra está llena…"** sale centrado sobre la zona de las apps, no sobre toda la Barra. Es solo texto, sin fondo, como pide la respuesta de diseño; **sobre una ventana clara puede leerse mal** (por probar).
- **Aura en la Barra en Compacto:** su píldora mide 46 y la Barra compacta deja 38. Se ajusta con la ficha de Aura v2.
- **Logo y "+":** siguen abriendo el panel de apps de Plasma hasta la ficha de Todas las apps.
- **Pastilla en Compacto:** las esquinas del fondo están dibujadas para 64 de alto; hay que ver cómo quedan a 52.

**Prueba de la entrega 1 (2026-11-16):** ✅ iconos propios, aro con ratón y teclado, etiqueta con el nombre, raya/punto, "Fijar en la Barra" / "Quitar de la Barra". ⚠️ `borealis-barra compacto` no cambió el tamaño (en revisión).
- **Decisión de Andrés (2026-11-16): quitar "Mover" del menú de la app.** En un escritorio, reordenar se hace arrastrando. Se quita en la entrega 2. **Para diseño:** actualizar la ficha (§ 6 y § 10) y decidir si hace falta otra forma de reordenar **con el teclado**, porque "Mover" era la única (accesibilidad).

## 2026-11-16 · Barra v2, entrega 2 de 3: miniaturas
Hecho: miniatura en vivo al pasar el ratón o el foco por una app abierta (a los 0,5 s, 12 px sobre la Barra; se va 300 ms después de salir, y se queda si el ratón entra) · clic en una app con varias ventanas: lista con miniaturas de 200, título y "×" · ventana al frente con borde Lily · la etiqueta con el nombre queda solo para apps cerradas · se quitó "Mover" del menú (decisión de Andrés) · corregido el tamaño Compacto (las piezas exigían 46 de alto y Plasma no dejaba bajar la Barra de 64).

Distinto o por decidir:
- **Sin imagen:** si Plasma no entrega la imagen de una ventana (está minimizada, o la app no la da), la miniatura muestra el **icono de la app en grande** con su título.
- **Con teclado y varias ventanas:** la lista sale, pero no recibe el teclado. Cada "Enter" sobre la app **pasa a la siguiente ventana**. **Para diseño:** ¿se acepta, o la lista debe poder recorrerse con flechas?
- La imagen de la miniatura tiene esquinas rectas dentro de su marco redondeado (la imagen en vivo no se puede recortar en redondo sin costo). Por ver si se nota.
- La demora de la miniatura es la misma de la etiqueta (0,5 s); la ficha no da un número para las apps abiertas.

**Prueba de la entrega 2 (2026-11-16):**
- ✅ La tarjeta de miniaturas sale, con título y borde Lily de la ventana al frente; ✅ etiqueta solo en apps cerradas; ✅ sin "Mover".
- ⚠️ **La imagen en vivo no llega en la máquina virtual.** La transmisión de la ventana se crea y se conecta, pero el sistema no envía cuadros (se queda en pausa). Todo apunta a la máquina virtual sin tarjeta gráfica. Mientras tanto se ve el icono en grande con el título. **Pendiente: comprobar las miniaturas en hardware real.**
- ⚠️ **Compacto:** Plasma no deja que la Barra sea más baja que las esquinas de su fondo, así que Compacto lleva su propio estilo (`borealis-compacto`). Con la pastilla exacta (esquinas de 26 en 52 de alto) las dos mitades del fondo se pisaban y salía una franja oscura en el centro; se bajaron las esquinas a **20**. **La Barra compacta no es una pastilla perfecta**: sus extremos quedan un poco más cuadrados. Por ver cómo se ve.

## 2026-11-16 · Barra v2: se deja abierta y se avanza (decisión de Andrés)
Entregas 1 y 2 construidas y probadas en lo principal. Para no estancarse en la Barra, lo que sigue queda **pendiente y se resuelve junto con otro avance**, no con parches sueltos:

**Pendientes de la Barra v2 (dev):**
1. **Compacto:** los extremos no quedan redondos y la Barra queda **pegada al borde derecho con espacio a la izquierda**. Revisar el fondo del estilo compacto y cómo Plasma coloca la Barra al cambiar de estilo y de alto.
2. **Minimizar hacia la Barra:** el efecto que llevaba la ventana a su icono **dejó de verse**; ahora la ventana solo desaparece. Hay que informarle a Plasma dónde está cada icono (es parte de la entrega 3).
3. **Entrega 3 (movimiento y comportamiento):** minimizar y volver viajando al icono, abrir creciendo desde el icono, "Se esconde sola" con la línea aurora y la pausa de 250 ms.
4. **Miniaturas en vivo:** en la máquina virtual no llega la imagen (se ve el icono en grande). Comprobar en hardware real.
5. **"La Barra está llena…":** sin probar todavía (hay que fijar muchas apps).
6. Quitar el registro de diagnóstico de miniaturas y el comando `borealis-prueba` cuando se cierre el tema.
7. Sin probar: escala 125 % y 150 %, y los bordes Arriba, Izquierda y Derecha.

**Para diseño:** lo ya anotado arriba (reordenar con teclado tras quitar "Mover"; lista de ventanas con teclado; Compacto sin pastilla perfecta).

## 2026-11-16 · Aura v2 (`fichas/os-aura.md`), entrega 1 de 4: Servicio Aura + reposo y línea
**Servicio Aura (experimento):** en la edición con Plasma, Aura recibe los avisos con la librería de avisos de Plasma, sin programa aparte. Se quitó la **campana** de la Barra: con eso desaparecen las ventanitas de Plasma y Aura queda como la única que muestra avisos. **Por comprobar en la prueba** que los avisos siguen llegando sin la campana; si no, hay que volver al programa propio en C++ (que igual hará falta para Lite).

Hecho: Aura de **tamaño fijo 470 × 52** (Compacto 400 × 40) · fecha "Lun 16 Nov" y **hora según la región** · campana con el número de **avisos sin ver** · **escalón 2, la línea** (icono de la app · quién en negrita · mensaje con "…") con "la línea pasa" (260 ms) · **el borde es el tiempo** (3 px, se vacía con el degradado; el ratón lo detiene; 6 s) · fila de espera de uno en uno, "Llegaron 5 avisos" y avisos de la misma app juntos · una **pasada aurora** al quedar avisos sin ver · en No molestar no sale ninguna línea · **saludo** en Gloock, 4,5 s, 3,5 s después de cargar · sin nombre de app: "Aviso" con icono neutro.

Provisional o distinto en esta entrega:
- **Clic en la línea** abre por ahora la ampliada (la tarjeta, escalón 3, llega en la entrega 3).
- **Alarma, llamada y batería crítica** todavía salen como una línea normal con contador (deben ir directo a la tarjeta; entrega 3).
- **Saludo "Hola de nuevo" al desbloquear:** pendiente de comprobar si la pieza puede detectar el desbloqueo (respuesta de diseño: si no, solo al iniciar sesión).
- **No molestar:** ya muestra hora → luna → tiempo en Lily; el borde Lily que se vacía y la línea "Llegaron <n> avisos mientras no molestabas" llegan en la entrega 4.
- **La música ya no sale en la píldora** hasta la entrega 2 (canales). El aro de progreso de tareas sigue.
- **Compacto:** Aura cambia de tamaño, pero su lugar (12, 12) no se mueve todavía.
- Fondo de Aura al 55 % como dice la ficha (el prototipo usa 62 %): **avisar a diseño de la diferencia**.

Pendientes de la Barra incluidos aquí: se le informa a Plasma dónde está cada icono, para que **minimizar viaje hacia la Barra** (por probar). Compacto (extremos y posición) **sigue pendiente**.

**Prueba de la entrega 1 de Aura v2 (2026-11-16):** ✅ saludo visible · ✅ fecha "Lun 16 Nov", sin campana en la Barra · ✅ la línea dentro de Aura y en la Aura de la Barra · ✅ campana con el número de avisos sin ver.
- ⚠️ **Las ventanitas de Plasma seguían saliendo** aunque se quitó la campana (en esta versión de Plasma no dependen de ella) y tapaban a Aura. Cambio: **Aura toma cada aviso apenas llega y lo pasa de una vez a la lista**, para que Plasma no alcance a mostrarlo; la línea se muestra con la copia de Aura. Por probar si queda algún parpadeo. Si no basta, el plan B es el programa propio en C++.
- ⚠️ **El borde empezaba arriba al centro**; ahora empieza arriba a la izquierda después de la curva y se vacía desde ahí, como en el prototipo.
- ⚠️ **Minimizar hacia la Barra sigue sin verse** aunque ya se informa dónde está cada icono. Pendiente de investigar (puede ser el efecto de KWin en la máquina virtual).
- ⚠️ **Prueba 2026-11-17:** las ventanitas de Plasma ya no salen ✅, pero **la línea no aparecía al llegar el aviso**, solo después de un clic en Aura. Medido: el procesador estaba libre (no es lentitud de la máquina virtual); Plasma no avisaba a Aura que había un aviso nuevo hasta refrescar la lista. Corregido: Aura escucha la llegada de cada aviso y revisa cada medio segundo como respaldo.

## 2026-11-17 · Pregunta de Andrés: ¿dejar de depender de Plasma?
Plasma es dos cosas: **el motor** (gestor de ventanas KWin, pantallas, wifi, sonido, batería, bloqueo, accesibilidad) y **la cara** (paneles, menús, avisos, escritorio). Borealis ya reemplaza la cara pieza por pieza.
Opciones, de menor a mayor esfuerzo:
1. **Seguir como vamos:** motor de Plasma + cara Borealis. A veces hay que rodear comportamientos de Plasma (como los avisos). Lo más rápido hacia la beta.
2. **Programas propios para las piezas que estorben:** p. ej. el Servicio Aura en C++ para los avisos (moderado; también sirve para Lite).
3. **Cara 100 % propia sobre KWin:** control total, pero meses de trabajo y rehacer o conectar a mano lo que Plasma da (bloqueo, wifi, sonido…).
4. **Cambiar de base:** empezar de nuevo; contradice la decisión D9.
**Recomendación de dev:** 1, pasando a 2 donde Plasma estorbe (los avisos son la primera candidata). La 3, cuando Borealis OS tenga usuarios y equipo. **Decisión de producto para diseño.**
- **Decisión de Andrés (2026-11-17), para el próximo parche:** al abrir Aura ampliada (desde el escritorio o desde la Barra), **la Barra no se oscurece ni se desenfoca**: el velo de Enfoque cubre solo el escritorio. Precisión a la ficha de Aura § 8 ("el escritorio entra en Enfoque"); **llevar a diseño** para que quede escrito.
  - **Hecho (2026-11-17):** el velo se detiene encima de la Barra y se desvanece en 32 px (sin corte duro). Lo que dev no pudo igualar: (a) la franja sin velo va de lado a lado de la pantalla, no solo la forma de la Barra (Plasma no le dice a Aura dónde está la Barra exactamente); (b) la ventana de Aura sigue encima de la Barra, así que un clic en la Barra con Aura abierta **cierra Aura** en vez de abrir la app (se resuelve cambiando la ventana, entrega 4); (c) si la máquina virtual muestra desenfoque, puede que siga cubriendo la Barra: por confirmar al probar.
- ⚠️ **Prueba 2026-11-17 (ráfaga):** la línea ya aparece sola ✅. Con 5 avisos seguidos salía "Aviso 1" y los otros esperaban turno, en vez de "Llegaron 5 avisos". Corregido: Aura espera 0,3 s antes de mostrar un aviso para juntar los que llegan seguidos.
- ✅ **Prueba 2026-11-17:** "Llegaron 5 avisos", aviso suelto al instante y Barra sin velo (desde el escritorio y desde la Barra): todo bien. **Entrega 1 de Aura v2 cerrada.**
- **Decisión de Andrés (2026-11-17), para un próximo parche:** con Aura ampliada abierta (en el escritorio o en la Barra, normal o Compacto), **la Barra sigue funcionando**: se puede abrir apps, ver etiquetas, etc. Hoy un clic en la Barra solo cierra Aura. **Llevar a diseño** como precisión a la ficha de Aura § 8.

## 2026-11-17 · Aura v2, entrega 2 (perilla, música y descarga)
- ✅ Canal de música (título · artista, tiempo, línea, controles) y rueda entre reposo y música: probado.
- ✅ Canal de descarga probado con Archivos: "Descargando · … %" y al terminar "Descarga terminada · tardó 40 s", aunque suene música (la descarga hace rodar a Aura, como dice la ficha § 5).
- ⚠️ Mostraba la carpeta de destino ("Documentos") en vez del archivo; corregido para el próximo parche.
- ⚠️ Solo aparecen las tareas que avisan su progreso a Plasma (Archivos sí; `kioclient` y Firefox no siempre).
- ⚠️ **Aura ampliada ya no lleva desenfoque detrás:** para que la Barra quede afuera y siga funcionando, la ampliada usa otra clase de ventana, sin desenfoque; el escritorio solo se oscurece. Si diseño quiere el desenfoque, dev lo busca (parte de C++).
- Con Aura ampliada abierta, la Barra funciona; abrir una app desde ella cierra Aura sola.
- ✅ **Prueba 2026-11-17:** Barra activa con Aura abierta, puntos de la perilla, canal "Avisos" y Aura en la Barra estirándose suave al girar: todo bien. **Entrega 2 de Aura v2 cerrada.**

## 2026-11-18 · Aura v2, entrega 3 (tarjeta y reproductor)
- ✅ **Prueba 2026-11-17:** tarjeta al hacer clic en la línea, tarjeta de cada app, "Llegaron 5" → ampliada y reproductor en miniatura (arrastrar, "–", "×"): todo bien.
- ⚠️ Desde la Barra, la tarjeta quedaba muy arriba o tapando la Barra (usaba el alto de la tarjeta anterior). Corregido: mide su alto antes de colgarse.
- ⚠️ **Los botones de los avisos no llegaban a la app** ("Sí, vamos" no respondía): Aura cerraba cada aviso al llegar para esconder las ventanitas de Plasma. Cambio: se quita de la imagen el widget de avisos de Plasma (el único que dibuja esas ventanitas) y Aura ya no cierra los avisos. **Por probar** que los avisos siguen llegando y que no vuelven las ventanitas; si no, plan B: Servicio Aura en C++.
- **Decisión de Andrés (2026-11-18):** la tarjeta tiene **el mismo ancho que Aura en el escritorio** (470; 400 en Compacto), no 440 como el prototipo. **Llevar a diseño.**
- **Decisión de Andrés (2026-11-18):** una tarjeta urgente se tiene que poder cerrar: **toda tarjeta urgente lleva una "×" redonda de 28 px arriba a la derecha** (como la del reproductor), traiga o no botones propios. Primero se probó un botón "Cerrar" y Andrés prefirió la "×". No está en el prototipo. "Esc" la cierra después de hacerle clic; no se adueña del teclado al llegar. **Llevar a diseño.**
- ✅ **Prueba 2026-11-18:** avisos llegan sin ventanitas de Plasma, "Sí, vamos" llega a la app, tarjeta urgente más ancha y cerrable. **Entrega 3 de Aura v2 cerrada** (la "×" va en la próxima imagen).
- Para diseño: la tarjeta y el reproductor no tienen sombra; el reproductor dice "Música · <app que suena>" en vez de la salida de audio.

## 2026-11-18 · Aura v2, entrega 4a (No molestar, pantalla completa, Modo Cine, borde)
- **No molestar:** el borde Lily de Aura se vacía con el tiempo que queda. Al terminar: "Llegaron N avisos mientras no molestabas" (con 1: "Llegó 1 aviso…"); clic → ampliada. Si No molestar se activa fuera de Aura, el borde cuenta desde que Aura lo nota.
- **Pantalla completa:** Aura mínima arriba a la izquierda (24, 20; alto 44; fondo 92 %), como en el prototipo. Pasan personas, alarmas y lo terminado; lo demás queda contado. Por ahora la Aura mínima solo sale con una línea o una tarjeta (la privacidad llega en la 4b).
- ⚠️ **"Personas":** Plasma no dice si un aviso viene de una persona. Dev lo deduce: avisos de tipo mensaje, correo o llamada, o de apps de mensajes y correo conocidas (Telegram, Signal, WhatsApp, Discord, Element, Slack, Thunderbird, KMail, Evolution, Geary…). **Revisar con diseño.**
- ⚠️ **Modo Cine:** como en el prototipo, solo cambia lo que pasa **en pantalla completa** (fuera de ella Aura sigue igual). Se activa en la ampliada, en una fila "Modo Cine" encima de No molestar (con "Activar"/"Terminar"); la ficha no dice dónde va exactamente: **revisar con diseño**. Deja pasar solo alarmas (lo predeterminado). **Falta decidir dónde elige la persona** qué deja pasar (Alarmas · Personas · Terminados): no se construyó.
- Al salir de Modo Cine no sale ninguna línea: lo que llegó queda contado en Aura (avisos sin ver). La ficha no pide más.
- **Borde de la pantalla:** marco de 4 px con el degradado que corre de lado a lado, 1,2 s, para personas, alarmas y críticos; no sobre pantalla completa. Esquinas rectas (las de la pantalla); el prototipo tiene radio 18 porque su escenario es redondeado. Con "Reducir movimiento": brillo quieto. Los dos interruptores de Ajustes ya existen por dentro (encendido / apagado).
- ✅ **Prueba 2026-11-18:** borde de pantalla, No molestar (borde Lily y línea al terminar), Aura mínima sobre pantalla completa y Modo Cine (solo alarmas, con tarjeta y ×): todo bien. **Entrega 4a cerrada.**

## 2026-11-18 · Aura v2, entrega 4b (privacidad y "Hola de nuevo")
- **Cápsula de privacidad** (cámara y micrófono): Melon, al inicio de Aura arriba y de la Aura de la Barra; sobre pantalla completa, sola en la Aura mínima. Ratón encima o clic: "EN USO AHORA" con una fila por app; clic en la fila trae su ventana al frente.
- Cómo se sabe: Aura le pregunta a PipeWire cada 3 s (todo dentro del equipo). La cápsula puede tardar hasta 3 s en salir o irse.
- ⚠️ Color fijo Melon hasta que exista Ajustes (Lily y Amarillo de alto contraste por construir).
- ⚠️ Pantalla compartida y ubicación: no construidas todavía (diseño dijo cámara y micrófono primero).
- ⚠️ Llevar a la app: se busca la ventana por el programa que usa el sensor; si lo usa un proceso sin ventana (p. ej. una herramienta de consola), la fila no lleva a ningún lado.
- **"Hola de nuevo, <nombre>" al desbloquear:** Aura revisa cada 3 s si la pantalla está bloqueada; al desbloquear saluda (4,5 s).
- Los iconos de cámara y micrófono los dibujó dev (trazo 2.4); **revisar con diseño** si hay iconos oficiales.
- ✅ **Prueba 2026-11-18:** cápsula del micrófono (sale y se va), "EN USO AHORA" y "Hola de nuevo" al desbloquear: todo bien. **Entrega 4b cerrada. Aura v2 completa** (falta probar la cámara en un equipo real; pantalla compartida, ubicación y elegir qué deja pasar Modo Cine quedan pendientes de diseño).

## 2026-11-18 · Barra v2, entrega 3 y pendientes (junto con el cierre de Aura)
- **Efecto propio de ventanas** ("Borealis: ventanas", en KWin): minimizar viaja al icono (360 ms, curva de salida), volver hace el camino al revés (curva de entrada), abrir crece desde el icono, cerrar se encoge un poco y se desvanece. Reemplaza los efectos de Plasma "Aplastar" y "Escalar".
- ⚠️ El efecto de Plasma no se veía porque **la ventana no recibía la posición de su icono**. Ahora la Barra la vuelve a informar justo antes de minimizar, y si aun así no llega, la ventana viaja **al centro de la Barra**. Por confirmar en la prueba cuál de los dos pasa.
- ⚠️ **Abrir desde el icono:** cuando la ventana nace, Plasma casi nunca sabe todavía dónde está su icono, así que crece **desde el centro de la Barra**. Para que crezca exactamente desde su icono hace falta más trabajo (programa propio). **Llevar a diseño** si la diferencia se nota.
- **Se esconde sola:** `borealis-barra sola` / `borealis-barra visible` mientras no exista Ajustes. Plasma esconde la Barra cuando una ventana la toca y la muestra con el ratón en el borde; la línea aurora (2 × 400, degradado al 90 %) la dibuja la Barra.
  - ⚠️ La bajada y el fundido al esconderse son los de Plasma (no los 100 px / 260 ms exactos). Los 250 ms del borde se pusieron para **todos** los bordes de la pantalla (Plasma usa una sola pausa). Los 600 ms antes de esconderse son los de Plasma.
  - ⚠️ La línea se va cuando el ratón está sobre las apps de la Barra; si el ratón está en otra parte de la Barra (Aura, sonido…), la línea puede verse debajo de ella.
- **Compacto:** fondo con esquinas de 26 (pastilla exacta), ahora que Plasma confirma que la Barra mide 52.
- Limpieza: se quitó `borealis-prueba` y los registros de diagnóstico de la Barra y de Aura.
- ✅ **Prueba 2026-11-19 (efecto de ventanas):** minimizar al icono y abrir desde la Barra se ven bien. ⚠️ En la máquina virtual KWin dibuja sin tarjeta gráfica y **apaga todas las animaciones**; para probar hubo que forzarlas en el usuario de prueba (no va en la imagen). En un PC real se ven solas.
- ⚠️ Al abrir una app, junto al puntero sale su icono animado ("aviso de inicio" de Plasma; viene de serie, no lo pide la ficha). **Preguntar a diseño** si se queda o se quita.
- ✅ **Prueba 2026-11-19 (Compacto):** pastilla con las puntas redondas, alto 52 y fichas de 38. Los márgenes a los lados y al borde siguen siendo los de Plasma (un poco menos de 12), como ya estaba anotado.

## 2026-11-19 · Barra: pastilla a cualquier escala y márgenes de la ficha
- ⚠️ **Prueba de escala:** a 125, 150 y 200 % las puntas de la Barra salían menos redondas (Plasma no agranda bien las esquinas de su fondo por piezas). Ahora la pastilla la dibuja dev dentro del panel de Plasma: radio = mitad del alto, a cualquier escala. Se modifica un archivo de Plasma al construir; si Plasma lo cambia, la construcción se detiene y avisa.
- **Márgenes:** ahora sí se pueden fijar. Normal: 16 a los lados, 14 del borde, 12 arriba (90 reservados). Compacto: 12, 12 y 8 (72). Resuelve la nota de "16/14 no se pueden fijar".
- ⚠️ El desenfoque detrás de la Barra sigue la forma de Plasma: a escalas mayores de 100 % puede asomar un poco en las puntas.
- ⚠️ Con una ventana maximizada Plasma sigue pegando la Barra al borde (ahora pegada conserva las puntas redondas).
- ⚠️ **"Barra llena" sin probar:** con 8 apps no se llena (caben más de 14). Queda para cuando haya más apps o en un equipo real.
- ⚠️ El "+" abre por ahora el panel de apps de Plasma (no fija): el modo fijar llega con la ficha de Todas las apps. Hoy se fija arrastrando o con "Fijar en la Barra" en el menú de una app abierta.
- ✅ **Prueba 2026-11-19:** puntas redondas a 150 % y separación de 16/14 (después de borrar la memoria del estilo).
- La memoria del estilo de Plasma ahora se renueva sola al iniciar cuando la imagen trae un estilo nuevo.
- **Ventana maximizada:** la Barra ya no se despega; sigue flotando como pastilla. ⚠️ Por confirmar en la prueba que la ventana se detiene a 12 por encima de la Barra (90 reservados).
- ✅ **Prueba 2026-11-21:** con una ventana maximizada la Barra sigue flotando como pastilla. ⚠️ Pero la ventana llegaba hasta abajo, por detrás de la Barra: Plasma solo reserva el alto de la Barra, no la separación. Ahora la Barra reserva el resto con una ventana invisible (26 en Normal, 20 en Compacto) para llegar a los 90 / 72 de la ficha.
- ✅ **Prueba 2026-11-21:** la ventana maximizada se detiene por encima de la Barra, con la franja del fondo entre las dos. **Pendientes de la Barra cerrados** (falta solo "Barra llena", cuando haya más apps).

## 2026-11-21 · Decisiones de Andrés (Barra)
- El icono que salta junto al puntero al abrir una app **se quita**. **Diseño hará los punteros propios** (normal, cargando, texto): nada visual que recuerde a otro sistema.
- El "+" se queda: con Todas las apps (v2) sabrá fijar.
- Desenfoque en las puntas a escalas > 100 %: se revisa en hardware real.

## 2026-11-21 · Centro rápido, entrega 1 (la pieza y el panel)
- **En la Barra:** pastilla de 46 (Compacto 38) con Wi‑Fi · sonido · batería al extremo derecho; reemplaza la red, el volumen y la batería de Plasma (también en equipos ya instalados, una vez). Abierto: anillo Lily como en el prototipo.
- **Panel:** se siguió el prototipo donde difiere de la ficha: **ancho 400** (ficha 360), fondo 92 % (ficha 90 %), **fila de apagado en el orden del prototipo** (Apagar · Reiniciar · Suspender · Bloquear · Cerrar sesión; la ficha dice Bloquear · Suspender · Cerrar sesión · Reiniciar · Apagar), confirmación "¿Apagar el PC?" con "Cancelar" y el botón con degradado; cabecera con los textos del prototipo ("75 % · Cargando", "Llena en…", "Quedan… · activa Ahorro de energía").
- ⚠️ **Sin sombra ni desenfoque** en el panel por ahora (igual que las tarjetas de Aura).
- ⚠️ **Casos que la ficha no cubre (dev decidió, revisar con diseño):**
  - Equipo **sin batería** (escritorio, máquina virtual): la Barra no muestra batería; la cabecera dice "Conectado a la corriente" con un enchufe (icono dibujado por dev).
  - Equipo **sin Wi‑Fi** con cable: la Barra muestra un icono de cable (dibujado por dev) y el botón Wi‑Fi dice "No disponible" (atenuado). Lo mismo Bluetooth, Ahorro y Micrófono si el equipo no los tiene.
  - Pastilla de salida: con dos salidas cambia a la otra; con más, abre una lista debajo del sonido (no dibujada: fila de 44, radio 14, la actual en Lily con ✓).
  - Batería llena: "Batería llena".
- **Luz cálida:** encender = cálida todo el tiempo; apagar = sin luz cálida (decisión de Andrés). Sin aceleración 3D puede no notarse.
- **Modo avión:** recuerda cómo estaban Wi‑Fi y Bluetooth y los devuelve igual; si se enciende Wi‑Fi o Bluetooth durante el Modo avión, el Modo avión se apaga.
- **Micrófono:** silencia todas las entradas de sonido.
- **Mientras no existan sus fichas responde Plasma:** el engrane abre los Ajustes de Plasma; Cerrar sesión, Reiniciar y Apagar con apps sin guardar los maneja Plasma ("Antes de apagar" sin ficha).
- ⚠️ **Bluetooth:** el código para emparejar lo muestra Plasma en su propia ventana (aceptado por ahora; llega en la entrega 2).
- Las **flechas de Wi‑Fi y Bluetooth** (subpaneles) y la fila **"Apps en segundo plano"** llegan en la entrega 2.
- ✅ **Prueba 2026-11-21 (Centro rápido, entrega 1):** pastilla, panel, Modo avión, Micrófono, sonido, Luz cálida, Ahorro, confirmar apagado, teclado y reinicio: todo bien.
  - ⚠️ La primera vez que arrancó con el cambio de piezas, la Barra quedó encogida (invisible) hasta reiniciar Plasma; al reiniciar el equipo aparece normal. Pasa una sola vez por persona.
  - Se quitó la raya de foco de Plasma encima de la pieza enfocada (salía sobre la pastilla y las apps): basta el aro con degradado (decisión de Andrés).
  - La máquina virtual sí informa batería (85 %, cargando). El icono de "cable" de la Barra se parece a un enchufe: **revisar con diseño** si hay icono oficial.

## 2026-11-21 · Centro rápido, entrega 2 (subpaneles y apps en segundo plano)
- **Flechas de Wi‑Fi y Bluetooth** (36 de ancho, raya a la izquierda) → subpanel dentro del Centro rápido, como el prototipo: "Volver", título en Gloock 24, filas de 48. "Esc" vuelve con el foco en la flecha. Las flechas no salen si el equipo no tiene Wi‑Fi o Bluetooth.
- **Wi‑Fi:** la conectada primero (fondo Lily, "Conectada" como en el prototipo; la ficha dice "✓ Conectada"), luego por señal; abiertas con "Abierta" en Melon; con contraseña, candado. Al abrir el subpanel se piden redes nuevas.
  - ⚠️ Red con contraseña nueva: la pide **Plasma en su ventana** (hasta que exista Ajustes › Conexiones › Conectarse) y el Centro rápido se cierra.
  - "Más ajustes de Wi‑Fi / Bluetooth": por ahora abren los Ajustes de Plasma.
- **Bluetooth:** Conectados (Glaciar, batería si el dispositivo la informa, "Desconectar"), Emparejados antes ("Conectar"), Agregar un dispositivo → "Buscando cerca de ti…" con "Emparejar" y "Cancelar" → "Emparejando con…".
  - ⚠️ El código para comparar lo muestra **Plasma en su ventana** (aceptado por Andrés). El texto de "Emparejando" dice: "Si tu dispositivo muestra un código, revisa que sea el mismo que aparece en la pantalla."
- **Apps en segundo plano** (no dibujada): título "APPS EN SEGUNDO PLANO" (12, negrita, como los grupos), fichas de 44 con radio 14 y fondo blanco 8 %, iconos de 28, encima de la fila de apagado; solo si hay alguna. Si la app no trae nombre: "App en segundo plano". **Traer captura a diseño.**
  - ⚠️ La pieza de Plasma que leía estos iconos ya no existe en Plasma 6.8: Borealis los lee directo del sistema (cada 5 s; 2 s con el Centro rápido abierto).
  - ⚠️ **Clic = su menú, dibujado por Borealis** en un subpanel como el de Wi‑Fi ("Volver", título = nombre de la app, una fila de 48 por opción, ✓ Lily si está marcada, atenuada si no se puede usar). Los separadores y submenús de la app no se muestran. Si la app no trae menú, el clic va a la app (suele abrir su ventana). **No dibujado: revisar con diseño.**
  - ⚠️ Se muestran también las apps que se marcan "pasivas" (Spotify lo hace aunque siga en segundo plano; Plasma las guarda en su lista escondida). Se excluye la pasarela de video del sistema (solo sale mientras se comparte pantalla). Los nombres en minúscula se muestran con mayúscula inicial ("spotify" → "Spotify").
  - ✅ **Prueba 2026-11-22:** Spotify sale en la fila; su menú se abre en el subpanel ("Minimize to Tray", "Exit": vienen en inglés porque así los manda Spotify) y la opción llega a la app.
  - ⚠️ Algunas apps dan su icono como imagen suelta: si no se encuentra, sale un icono genérico.
- ⚠️ En la máquina virtual no hay Wi‑Fi ni Bluetooth: las listas se prueban en un equipo real.
- **Prueba 2026-11-22 (Wi‑Fi simulado en la máquina virtual):** las redes salen bien ("Abierta" Melon, candado).
  - Arreglado: el aro y el fondo de la flecha partían el botón en dos → ahora el aro rodea **el botón entero** y la flecha no tiene fondo propio: solo se pone blanca (igual con teclado). El aro de las filas se cortaba en el borde de la lista → la lista tiene aire de 6.
  - ⚠️ **Avisos de conexión en Aura:** Plasma manda a veces "Conexión «…» desactivada" y Aura lo muestra; otras veces no avisa nada. **Decidir con diseño** si el Centro rápido debe avisar en Aura al conectarse o desconectarse (hoy depende de Plasma).
- Arreglado (2026-11-22): "Conectada", el candado y la batería quedaban pegados al borde derecho de la fila → ahora a 12. El aro de una red se montaba sobre la vecina → **8 px entre filas** (el prototipo no tiene espacio entre filas).

## 2026-11-22 · Parche de marca (docs/fichas/os-parche-marca.md)
- **Colores:** `glaciar → neptune` y `brasa → nova` en el código (no había textos visibles con esos nombres: Ajustes y los fondos "Neptune"/"Nova" todavía no existen).
- **Logo:** el isotipo Fusión reemplaza al viejo en los iconos del sistema (`borealis-logo`, y también `distributor-logo` y `start-here` en el tema base), en "Acerca de este sistema" de Plasma y en el logo de la Barra. 16 y 22 px usan la versión favicon (sin Polaris); hay SVG para que se vea nítido a cualquier escala.
  - ⚠️ El botón del logo de la Barra todavía es el lanzador provisional de Plasma: el círculo de 46/38 con el isotipo de 30/24 llega con Todas las apps.
  - ⚠️ El tema de iconos de Plasma (Breeze) puede tener su propio `start-here`/`distributor-logo` que gane al nuestro en algunos lugares: revisar al probar.
- **Arranque:** la animación de espera (luces que suben 0/120/240 ms en 480 ms, Polaris a los 500 ms con un brillo 0.4→1.35→1, quieto y fundido; bucle de 2,8 s) hecha como **84 cuadros** (30 por segundo) desde `docs/marca/`. Isotipo de 150 al centro (en un lienzo de 1280), fondo Night, **sin textos** (se quitaron los mensajes del sistema). Con la clave del disco: isotipo quieto de 96. Traer captura a diseño.
  - ⚠️ El mismo tema sale al **apagar**, pero sin "Hasta pronto, <nombre>": el arranque no sabe el nombre de la persona. Revisar con diseño.
  - ⚠️ "Reducir movimiento" no se puede saber en el arranque: siempre va la animación.
- ⚠️ **Firma en Acerca de** y **promesa de la Bienvenida**: Ajustes y Bienvenida aún no están construidos (diseño escribe sus v2); se aplican cuando lleguen. "Acerca de este sistema" de Plasma muestra solo el isotipo.
- ⚠️ Avatar de Invitado, Preparando y Desbloquear disco con isotipo quieto: llegan con sus fichas (Entrar y salir, Bienvenida).
- ✅ **Prueba 2026-11-22 (parche de marca y redes):** animación del arranque bien; lista de Wi‑Fi con margen derecho y espacio entre filas: todo bien. **Centro rápido completo** (Bluetooth real y emparejar con código: probar en un equipo real).

## 2026-11-23 · Todas las apps v2, entrega 1 (la pieza y la cuadrícula)
- **Logo de la Barra:** círculo de 46 (Compacto 38) con el isotipo de 30 (24); abierta: fondo #26212B y anillo de 2 px con el degradado (prototipo). Reemplaza al lanzador de Plasma en el mismo lugar (también en equipos ya instalados, antes de que arranque Plasma). La tecla del logo la abre y la cierra.
- **Enfoque:** como el escritorio no se puede agrandar desde fuera, Borealis dibuja **su fondo de pantalla** desenfocado (14), a 1.04 y con el velo, y encima el contenido (sube 12 px). ⚠️ Las ventanas abiertas no se ven detrás (quedan tapadas por el fondo en Enfoque). ⚠️ La pieza ocupa la pantalla **menos el espacio de la Barra** (como Aura ampliada): alrededor de la Barra se ve el escritorio normal.
- **Cuadrícula:** 8 columnas que ocupan todo el ancho (en pantallas más anchas que 1280 las celdas se separan más: **revisar con diseño**). Ficha 64, radio 18, blanco 8 %; ratón encima o foco: #3C3448 y aro con **4 px de aire** (prototipo; la ficha dice 3). "Modo TV · pronto" al final.
- **Menú:** Fijar en la Barra / Quitar de la Barra · Ocultar · Ver permisos · Desinstalar, con el estilo del prototipo.
  - ⚠️ **"Ver permisos" y "Desinstalar" solo salen en apps Flatpak**: las apps que vienen con el sistema no se pueden desinstalar y sus permisos no se manejan por app. Por ahora abren los permisos de Plasma y la ficha en Discover.
  - ⚠️ **Ocultar también la quita de la Barra** (así lo hace el prototipo; la ficha dice que sigue en la Barra). Revisar con diseño.
  - Fijar y quitar los hace la Barra (una sola fuente); "Deja al menos una app a la mano." también sale al quitar desde aquí.
- **Apps ocultas:** como el prototipo ("Clic derecho en una para volver a mostrarla.", "‹ Todas las apps", "Esc · Volver", "No tienes apps ocultas.").
- **Aura baja a la Barra** mientras Todas las apps está abierta.
- ⚠️ **Búsqueda provisional** hasta la entrega 2: escribir filtra las apps por nombre ("APPS" en Lily). Sin resultados: "No encontramos «…». Prueba con otra palabra." (sin el botón del navegador todavía).
- ⚠️ "Abrir escribiendo con el escritorio a la vista": Plasma no deja escuchar el teclado sobre el escritorio; queda pendiente.
- **Prueba 2026-11-23 (entrega 1):** todo bien, con dos arreglos:
  - El menú decía "Fijar en la Barra" en apps ya fijadas: Todas las apps no lograba leer las fijadas de la Barra. Arreglado.
  - Arrastrar: ahora la ficha va pegada al puntero hasta soltarla; dentro de Todas las apps no sale el símbolo de prohibido y, si se suelta ahí, la app sigue en su lugar.
- ✅ **Prueba 2026-11-23:** "Quitar de la Barra" en apps fijadas y arrastrar con la ficha pegada al puntero: bien. **Entrega 1 de Todas las apps cerrada.**

## 2026-11-23 · Todas las apps v2, entrega 2 (la búsqueda)
- **Cómo se buscó:** en vez del buscador de Plasma (que trae módulos que consultan internet), Borealis busca con piezas que solo miran el PC: la lista de apps, el **índice local de archivos** de Plasma y una **calculadora propia** para la Respuesta rápida. Además se apagaron los módulos de internet del buscador de Plasma ("Alt" + "Espacio").
- Secciones como el prototipo: **APPS** (Lily, fichas, máx. 8, las ocultas con la etiqueta "oculta") · **ARCHIVOS** (Melon, píldoras con nombre y carpeta "Documentos › Borealis", máx. 5 + "Ver todos en Archivos ›"; clic derecho → "Abrir la carpeta") · **RESPUESTA RÁPIDA** (20 px, "Clic para copiar" → "Copiado"). Fundido de 150 ms. El primer resultado lleva el foco; flechas para moverse; "Enter" abre; primer "Esc" borra.
  - Respuesta rápida entiende: cuentas (+ − × ÷ ^ % y paréntesis) y km↔mi, kg↔lb, cm↔in, °C↔°F. **Revisar con diseño** si se quieren más.
- ⚠️ **AJUSTES** no sale todavía (llega con los Ajustes de Borealis).
- ⚠️ "Buscar en el navegador" usa **DuckDuckGo** hasta que Ajustes deje elegir el buscador. "Ver todos en Archivos" abre Dolphin con la búsqueda hasta que exista Archivos.
- ⚠️ Los archivos aparecen solo cuando el índice de Plasma ya los tiene (los nuevos pueden tardar unos segundos).
- ✅ **Prueba 2026-11-24 (entrega 2):** búsqueda de apps, archivos, respuesta rápida, "No encontramos…" y "Esc": todo bien. **Entrega 2 de Todas las apps cerrada.**

## 2026-11-24 · Todas las apps v2, entrega 3 (modo fijar y distribuciones)
- **"Tus apps a la mano"** (desde el "+" de la Barra): cabecera, instrucción, búsqueda "Busca apps" (solo apps, sin las ocultas, todas las que coinciden; sin resultados: "No hay apps con «…».") y "Listo", con los textos del prototipo (la ficha dice "Elige las apps que quieres tener en la Barra."; el lector de pantalla usa esa frase). Fijadas al 55 % con check Lily. Clic = fijar o quitar; el check cambia al instante. "Listo" y "Esc" vuelven a Todas las apps (prototipo).
- La app nueva **aparece en su lugar en la Barra con un fundido de 200 ms**. ⚠️ Ese mismo fundido se ve en todas las fichas al arrancar el PC.
- **Distribución** (Amplia 6 × 72 · Equilibrada 8 × 64 · Compacta 10 × 56) y **forma** (Cuadrada · Circular; la Circular también en la Barra), con `borealis-barra amplia | equilibrada | compacta | cuadrada | circular` mientras no exista Ajustes. El editor con miniaturas llega con Ajustes.
- Arreglado (2026-11-24): en el modo fijar, quitar una app no la quitaba de la Barra (la Barra atendía cada pedido con un paso de retraso). Ahora Todas las apps y la Barra se hablan por el archivo compartido de Borealis: al instante.
- ✅ **Prueba 2026-11-24 (entrega 3):** fijar y quitar desde "Tus apps a la mano": el check y la Barra cambian al instante, también con varias apps seguidas. **Entrega 3 de Todas las apps cerrada.**

## 2026-11-24 · Ventanas y escritorio, entrega 1 (el marco)
- **Marco propio de Borealis** (no es el de Plasma), con las medidas de la ficha y el prototipo: radio 16, borde 1 px blanco 12 % (activa 20 %), sombras `0 18 44 / 45 %` y `0 30 80 / 62 %`, barra de título de 44 (Compacto 36), píldora de controles con Minimizar · Maximizar/Restaurar · Cerrar (Cerrar en Nova con el icono en Night). Inactiva: lo de la barra de título al 50 %. Maximizada: sin radio ni borde.
- **Color de la barra de título:** el de la paleta de Borealis Oscuro para ventanas (#1B1720, el mismo tono del prototipo #1B181F). Las apps que pintan su contenido claro tendrán la barra oscura igual. Revisar con diseño.
- **Apps de Borealis** (nombre en Gloock 18): se reconocen porque su nombre técnico lleva "borealis". Todavía no hay ninguna, así que por ahora todas las ventanas se ven como apps de terceros.
- **Compacto:** píldora de 28 con botones de 32 × 22 (la ficha dice 28 y no da la medida de los botones; el prototipo deja la píldora en 32). Revisar con diseño.
- **Etiquetas emergentes** de los botones: la píldora de Borealis (no la de Plasma), a los 350 ms, encima del botón.
- **Menú del clic derecho:** el de Borealis, con el estilo del prototipo (Minimizar · Maximizar o Restaurar · Acomodar a la izquierda "Logo ←" · Acomodar a la derecha "Logo →" · Siempre encima ✓ · Mover a otro Espacio › · Cerrar "Alt F4").
  - ⚠️ Con un solo Espacio, "Mover a otro Espacio" sale apagado (crear Espacios llega con Ajustes).
  - ⚠️ El menú no lleva sombra todavía.
- **Tamaño mínimo 320 × 200** para las ventanas de apps (no para los diálogos).
- **Prueba 2026-11-24:** el marco de Borealis ya se ve (hubo que escribir el ajuste directo en la configuración de la persona; la imagen ya lo hace sola).
  - ⚠️ **Para diseño:** con el ratón encima, el fondo #3C3448 de Minimizar y Maximizar casi no se distingue de la píldora (blanco 9 %). Cerrar en Nova sí se ve. Andrés lo lleva a diseño.
  - Arreglado: la etiqueta emergente salía cuadrada y sin borde; ahora Borealis la dibuja (píldora con borde Lily).
  - Arreglado: el tamaño mínimo 320 × 200 no se aplicaba en equipos que ya tenían su lista de reglas de ventanas.
- **Decisión de diseño (2026-11-24):** Minimizar y Maximizar: ratón encima blanco 24 %, presionado 32 %; icono blanco 80 % en reposo y pleno encendido. Cerrar igual (Nova). Etiquetas: píldora #2A2430 con borde del color de énfasis al 65 % (por ahora Lily: elegir el color de énfasis llega con Ajustes), debajo del botón si arriba no hay espacio. Aplicado.
- **Prueba 2026-11-24:** hover, etiquetas y tamaño mínimo bien. Arreglado: al pasar el ratón de derecha a izquierda por los botones, la etiqueta no salía.
- Arreglado: al subir el ratón a la barra de título salía la etiqueta "Cerrar" aunque el ratón no estuviera sobre ningún botón.
- ✅ **Prueba 2026-11-26:** etiquetas solo sobre su botón y en los dos sentidos. **Entrega 1 de Ventanas cerrada.**

## 2026-11-26 · Ventanas y escritorio, entrega 2 (acomodar ventanas)
- Arrastrar al borde izquierdo o derecho (o "Logo" + "←" / "→", o el menú) → media pantalla con **margen 8** a todos los lados y 8 entre las dos. Arriba → maximizar (sin margen).
- **Vista previa:** recuadro radio 16, borde 2 px del color de énfasis, relleno al 18 %; sale desde la ventana (160 ms, curva de entrada). ⚠️ **Sin desenfoque** detrás: la vista previa de KWin no lo permite.
- **"¿Qué ventana va aquí?"** en la otra mitad, con las demás ventanas del Espacio (también las minimizadas, "· minimizada"), tarjetas de 190 como el prototipo, aro al pasar el ratón o con el teclado. Clic → llena esa mitad; clic afuera o "Esc" → lado libre.
  - ⚠️ El nombre de cada tarjeta es el **título de la ventana** (el prototipo muestra el nombre de la app). ⚠️ Fondo Night 55 % **sin desenfoque** (igual que la vista previa).
  - No sale si el otro lado ya tiene una ventana, ni si no hay otras ventanas.
- **Aura baja a la Barra** también con una ventana acomodada a la derecha (antes solo bajaba si una ventana tapaba su lugar).
- Arreglado (prueba 2026-11-26): la ayuda "¿Qué ventana va aquí?" no salía (error al crearla dentro de KWin).
- **Apps que dibujan su propia barra (ficha § 10), para diseño:** **Firefox** pone sus pestañas en la barra de título y dibuja sus propios botones (no la píldora). Se puede forzar a usar el marco de Borealis (ajuste de Firefox "barra de título del sistema"), pero entonces la ventana pierde ~44 px de alto: queda nuestra barra de título **y debajo** la fila de pestañas. Decidir: (a) dejar a Firefox con su barra, (b) forzar nuestro marco en todo el sistema.
- **Prueba 2026-11-27:** la ayuda ya sale (la ventana de la ayuda esperaba a otra que nunca se mostraba). Clic en una tarjeta: bien.
  - **Decisión de Andrés:** la ayuda pregunta **siempre** que se acomoda una ventana a un lado, aunque el otro lado ya esté ocupado o haya ventanas maximizadas; las ofrece todas (la ficha decía "las demás ventanas abiertas", sin esa excepción).
  - Arreglado: "Esc" y el clic afuera no cerraban la ayuda.
- **Pedido de Andrés (2026-11-27), para el próximo parche:**
  - Miniaturas de "¿Qué ventana va aquí?" **más grandes** (como en Windows: ocupan buena parte de la mitad). Las tarjetas de 190 del prototipo se sienten pequeñas. Llevar a diseño la medida; dev propone llenar la mitad con 2 columnas.
  - **Desenfoque** detrás de la ayuda y de la vista previa: "es básico". Dev busca la forma (KWin no lo da directo en estas piezas).
  - Segundo intento (2026-11-27): "Esc" y clic afuera seguían sin cerrar. Causa: KWin no da el teclado a sus ventanas internas y la ventana recién acomodada quedaba encima de la ayuda. Ahora la ayuda va encima de todo y "Esc", "Enter" y las flechas son atajos solo mientras está abierta.
  - Clic afuera (2026-11-27): ahora también cierra la ayuda un clic en la Barra o en el escritorio. ⚠️ Ese clic solo cierra la ayuda (no abre lo que estaba debajo en la Barra); hay que hacer un segundo clic. Dentro de la mitad punteada, el clic fuera de las tarjetas no cierra (como el prototipo).
- **Decisiones de Andrés (2026-11-27) sobre "¿Qué ventana va aquí?":**
  - Un clic en **cualquier lugar** que no sea una tarjeta cierra la ayuda, también dentro de la mitad punteada (el prototipo no cerraba ahí). Aplicado.
  - El título pasa de Gloock 24 a **Montserrat Bold 24** (Gloock se lee difícil ahí). Aplicado. ¿Revisar con diseño si aplica a otros títulos sobre fondos oscuros translúcidos?
- **Miniaturas en vivo de la Barra:** Andrés nota que la ayuda sí muestra las ventanas en vivo y la Barra no. Son caminos distintos: la ayuda vive dentro de KWin; la Barra pide la imagen por transmisión y la máquina virtual no manda cuadros (pendiente desde el 2026-11-16). Se comprueba en hardware real con la USB.
- ✅ **Prueba 2026-11-27:** "Esc", flechas, "Enter", clic afuera (también en la Barra, el escritorio y dentro de la mitad) y título en Montserrat Bold: bien. **Entrega 2 de Ventanas cerrada.** Pendiente para el próximo parche: miniaturas más grandes y desenfoque.

## 2026-11-27 · Imagen para USB (prueba en equipos reales)
- Tarea manual "Imagen para USB": convierte la imagen de Borealis en un disco que se copia a una USB con balenaEtcher o Rufus. Borealis corre desde la USB sin tocar el disco del equipo.
- Usuario de prueba **borealis** con contraseña **borealis** (cambiarla al primer arranque). No pasa por una pantalla de bienvenida: eso llega con Bienvenida v2 y el instalador.

## 2026-11-27 · Ventanas, parche 2b (miniaturas grandes y desenfoque)
- **Miniaturas grandes** en "¿Qué ventana va aquí?": 2 columnas que llenan la mitad (máx. 560 de ancho por tarjeta; con más ventanas se achican para caber). Icono 20, título 14 Bold, miniatura con proporción 5:3, tarjeta radio 16.
- **Desenfoque** detrás de la mitad punteada y de la vista previa (KWin desenfoca toda la ventana que lleva su marca).
  - ⚠️ El desenfoque es rectangular: en las esquinas de radio 16 puede verse un poco por fuera de la curva. Revisar en hardware real.
  - ⚠️ La vista previa ya no "crece desde la ventana": aparece en su lugar con un fundido de 160 ms (si creciera, el desenfoque iría por delante del recuadro).

## 2026-11-28 · Primera prueba en hardware real (ROG Strix G16, desde la USB)
- ✅ Arranca y corre **fluido**; se ajusta bien a la pantalla. Momentos de congelamiento: atribuibles a la USB.
- Arreglado: al prender y apagar salían líneas de texto y no la animación del logo (la imagen de la USB no traía las instrucciones de arranque "rhgb quiet"; ahora van dentro de la imagen).
- ⚠️ **Brillo no se controla.** Por revisar el modo de GPU del portátil (si la NVIDIA maneja la pantalla, el controlador libre no controla el brillo). **Decisión pendiente:** incluir o no el controlador oficial de NVIDIA (pesa más y hay que firmarlo para el arranque seguro).
- **Pedido de Andrés para diseño:** el **flujo de primer uso** (crear cuenta, Wi‑Fi, idioma, configuración inicial). Hoy la USB entra con un usuario de prueba. Encaja con Bienvenida v2 y el instalador.
- ✅ Las miniaturas en vivo de "¿Qué ventana va aquí?" funcionan en hardware real. Las de la **Barra**: por mirar en la próxima prueba con la USB.
- Modo de GPU del portátil: **Ultimate** (la NVIDIA maneja la pantalla): explica que el brillo no se controle con el controlador libre. Probar en modo Estándar.
- **Prueba 2026-11-28 (modo GPU Estándar):** ✅ el **brillo funciona**. ⚠️ La **iluminación del teclado** se apagó (los ROG necesitan una pieza aparte para manejar las luces del teclado; por decidir si se incluye). ⚠️ Las **miniaturas en vivo de la Barra no aparecen** tampoco en hardware real: hay que diagnosticarlo en el portátil.

## 2026-11-28 · Ventanas, entrega 3a (grupos de dos ventanas)
- Dos ventanas acomodadas lado a lado (con la ayuda o a mano) forman un **grupo**.
- **Línea del medio:** zona de 16 px; al pasar el ratón, línea de 4 px Lily que se alarga (del 30 % al 8 % de alto). Arrastrar cambia el tamaño de las dos a la vez (cada una ≥ 320). Doble clic → mitad y mitad. Sale solo cuando una del grupo está activa (como el prototipo).
- **Clic en una del grupo → la otra sube con ella.**
- **Se deshace** si una se arrastra, se maximiza o se cierra. Minimizar una no lo deshace.
- ⚠️ **La parte de la Barra** (al pasar el ratón por una ventana agrupada: "el grupo" o "la ventana sola") va en la **entrega 3b**: la Barra vive en otra pieza de Plasma y hay que pasarle qué ventanas forman el grupo.
- **Prueba 2026-11-28 (3a y 2b):** miniaturas grandes ✅; suben juntas ✅; se deshace al arrastrar ✅. Arreglado: la línea del medio daba saltos y parpadeos (ahora sigue al ratón y las ventanas la alcanzan a ritmo parejo), la ayuda volvía a salir al arrastrar la línea, y el puntero de "mover a los lados" no salía. ⚠️ Desenfoque: KWin lo tiene apagado en la máquina virtual (sin tarjeta gráfica). Se prueba en el ROG con la USB.
- **Prueba 2026-11-28 (línea del medio, 2.º intento):** la línea se despegaba de las ventanas, la ayuda dejaba de salir y no había puntero de redimensionar. Causa: KWin no muestra punteros propios sobre sus ventanas internas y a veces no les entrega el "soltar". **Cambio:** la línea Lily queda como **guía visual** (aparece al acercar el ratón al borde compartido y sigue la división); el arrastre lo hace KWin con el borde de las ventanas, con su puntero ↔, y la otra ventana se ajusta sola.
  - ⚠️ **Se pierde el doble clic → mitad y mitad** (la línea ya no recibe el ratón). Alternativa para diseño: un atajo, o una opción en el menú de la barra de título ("Mitad y mitad").
- **Prueba 2026-11-28 (línea guía + arrastre de KWin):** ✅ funciona muy bien. Arreglado: con apps que tienen ancho mínimo grande (Spotify), al agrandar la otra, la app se salía de la pantalla y quedaba debajo, con la línea encima. Ahora, mientras hay grupo, la división no pasa del ancho mínimo de la más exigente de las dos (al menos 320).
- **Decisión de Andrés (2026-11-28):** en un grupo, cada ventana tiene un **ancho mínimo de 1/3 de la pantalla** (o el mínimo de la app, si es mayor). Mientras se arrastra el borde, KWin deja moverlo libre; **al soltar**, si se pasó del límite o una quedó encima de la otra, las dos vuelven al límite. El grupo ya no se rompe a mitad del arrastre. (Arreglo del caso Spotify: la otra ventana quedaba por delante.)
- Arreglado (2026-11-28): al armar un grupo nuevo encima de otro, la pieza seguía con el grupo de abajo (sin línea Lily y con saltos al redimensionar). Ahora manda siempre el grupo de las ventanas de más arriba en cada lado; minimizar una del grupo lo conserva.
- ✅ **Prueba 2026-11-28:** grupos nuevos encima de otros, línea Lily, límites al soltar y minimizar/volver: todo bien. **Entrega 3a de Ventanas cerrada.**

## 2026-11-28 · Ventanas, entrega 3b (el grupo en la Barra)
- La pieza de las ventanas le dice a la Barra qué dos ventanas forman el grupo (se actualiza al armarse, cambiar o deshacerse).
- Al pasar el ratón por una app agrupada: tarjeta **"<app> + <app>"** (las dos miniaturas lado a lado, etiqueta "Grupo") y **"Solo <app>"**. Clic en el grupo → vuelven las dos, cada una en su lado. Clic en "Solo" → vuelve solo esa (su compañera no sube); el grupo sigue disponible.
- Los nombres son los de la app (como el prototipo), no el título de la ventana.
- ⚠️ En la máquina virtual las miniaturas salen como icono (sin imagen en vivo).
- ✅ **Prueba 2026-11-28 (3b):** tarjeta del grupo, clic en el grupo, la ventana sola y apps sin grupo: bien. **Entrega 3b de Ventanas cerrada.**
  - **Decisión de Andrés:** la tarjeta de la ventana sola dice **solo el nombre de la app** (no "Solo <app>" como el prototipo). Aplicado; sale en el próximo parche.

## 2026-11-28 · Ventanas y escritorio, entrega 4 (iconos del escritorio)
- **Papelera** (encendida) · **Este PC** · **Mi carpeta** (apagados) en una columna arriba a la derecha (20 px del borde, cada 104), en una capa propia sobre el fondo y debajo de las ventanas. Mientras no exista Ajustes: `borealis-escritorio papelera|este-pc|mi-carpeta si|no`.
- Zona 92 radio 16; cuadro 56 Night 62 % con icono de línea 30 en el color de énfasis; nombre 13/600 con sombra. Ratón encima: blanco 14 % + aro. Clic: elegido con tinte del color de énfasis; clic en otro lugar lo quita; doble clic (o "Enter") abre.
- **Papelera:** con cosas, el icono lleva sus dos líneas adentro; vacía, sin ellas (el prototipo solo tenía un icono: revisar con diseño).
- ⚠️ Abren en **Dolphin** mientras no exista Archivos. **Este PC** abre la raíz del sistema ("/") por ahora: definir con diseño qué debe mostrar (discos y dispositivos).
- ⚠️ El cuadro de vidrio va **sin desenfoque** por ahora (la capa no lo pide todavía).
- Animaciones de abrir, minimizar y cerrar: las de la Barra (ya hechas), con las medidas de esta ficha.
- **Prueba 2026-11-28 (4):** la pieza no se agregó sola en el equipo ya instalado (arreglado: se busca el escritorio como al instalar). Agregada a mano: la Papelera se ve bien. Arreglado: el aro del ratón encima salía cortado abajo.
- Arreglado: la elección (tinte Lily) no se quitaba al hacer clic en otro lugar. Ahora se quita con un clic en el escritorio vacío o al pasar a otra ventana o app.
- ✅ **Prueba 2026-11-28 (4):** aro completo, quitar la elección con clic en el escritorio o en una ventana, una sola Papelera: bien. **Entrega 4 de Ventanas cerrada.** Pendiente para el próximo parche: un clic en la Barra también quita la elección (hecho, sale con el próximo parche).

## 2026-11-29 · Ajustes v2, entrega 1 (estructura, patrones, Conexiones, Pantalla y sonido)
- **App propia** (no la de KDE) a pantalla completa con **Enfoque**: el fondo desenfocado (14), a 1.04 y con el velo Night 74 % (380 ms). Va por encima de la Barra y de Aura (las tapa mientras está abierta).
- Título "Ajustes" (Gloock 44) + tu avatar y nombre (pastilla 44). Columna de 12 tarjetas (36, radio 14, 12 entre ellas; la elegida con icono y título en su color + aro). Panel 736 × 664 radio 28 con "Esc · Cerrar". Cambio de panel con fundido; subpanel que crece (320 ms) con "Volver" y "Esc · Volver".
- Patrones: secciones, filas píldora con aro (igual con ratón y teclado), interruptor 52 × 30, selector con el check reservado, lista desplegable (check + "Recomendada"), deslizador (con teclado de a 5), botones.
- **Conexiones:** Wi‑Fi (interruptor, red conectada en tarjeta Lily "✓ Conectada · Señal …", guardadas "se conecta sola", abiertas en Melon), subpanel **"Conectarse a <red>"** con contraseña; Bluetooth (interruptor, conectados con batería, emparejados, **Agregar un dispositivo** que busca y empareja); Red: Cable y VPN.
  - ⚠️ Cable y VPN abren las herramientas avanzadas (sus subpaneles no están en el prototipo).
- **Pantalla y sonido:** Brillo, Resolución (con "Recomendada"), Escala (100–200 %), **Luz cálida** (subpanel: ahora, sola al atardecer de 19:00 a 6:00 sin ubicación, intensidad), Varias pantallas (solo con 2 o más), Volumen, Salida, Entrada.
  - ⚠️ **Varias pantallas:** sin arrastrar las pantallas todavía (solo Extender · Duplicar · Solo la principal y Pantalla principal). Revisar en hardware real con 2 pantallas.
  - ⚠️ Al cambiar la resolución no hay "¿Mantener este cambio?" con cuenta atrás (Plasma lo tiene). Proponer a diseño.
- Se abre desde el **engrane del Centro rápido**, desde **"Más ajustes"** de Wi‑Fi/Bluetooth y desde **Todas las apps** ("Ajustes"). ⚠️ Clic derecho en el escritorio › Ajustes y la búsqueda de filas: más adelante.
- Las demás tarjetas muestran "Esta sección llega en una próxima versión…" + "Abrir herramientas avanzadas" hasta su entrega.
- ⚠️ Icono de Ajustes en Todas las apps: el de sistema de Plasma por ahora (no hay icono de sistema de Borealis todavía). ⚠️ "Preferencias del sistema" de Plasma sigue apareciendo en Todas las apps.
- ✅ **Prueba 2026-11-29 (entrega 1):** todo funciona. **Decisión de Andrés:** en pantallas grandes (o con escala baja) Ajustes se veía pequeño en el centro; ahora **el lienzo de 1280 × 720 crece con la pantalla** conservando sus proporciones (nunca se achica). La ficha decía "columna y panel quedan centrados". Revisar con diseño si aplica también a Todas las apps y otras piezas a pantalla completa.
- Arreglado (2026-11-29): los textos del panel se veían borrosos al crecer con la pantalla (la sombra hacía que el panel se pintara a tamaño original y luego se agrandara). **Pedido de Andrés sobre la sombra del panel:** más difuminada, sin caer hacia abajo (Y 0), repartida a los lados. Andrés revisa con diseño una **versión tipo ventana** de Ajustes.

## 2026-11-29 · Ajustes v2.1 (Ajustes pasa a ser ventana)
- **Ventana de Borealis:** se mueve, se acomoda, se maximiza, se minimiza a la Barra y se cierra; aparece en la Barra como app abierta y crece desde su icono. Ya no tapa la Barra ni Aura.
- El marco de Borealis **no le pone barra de título** a Ajustes (conserva radio 16, borde, sombra y bordes para estirar). **Cabecera propia de 64:** "Ajustes" Gloock 34 · avatar + nombre · espacio para arrastrar (doble clic maximiza) · píldora de controles igual a la del marco, con etiquetas debajo.
- Fondo al 92 % con **desenfoque** detrás (en la máquina virtual no se ve). Columna x 24 / ancho 340, **se desplaza** si no cabe con degradados de 28 px y sin barra. Panel x 388, radio 22, blanco 4 %, borde 8 %, sin sombra y sin "Esc · Cerrar". "Esc" en la columna ya no cierra.
- Tamaño al abrir: 90 % del ancho libre con la proporción del prototipo; mínimo 960 × 560 (si no cabe, abre maximizada). **Recuerda su tamaño** (y si estaba maximizada).
  - ⚠️ **El lugar no se recuerda:** en Wayland las apps no eligen dónde aparece su ventana (lo decide KWin, que la centra).
  - ⚠️ Abrirla cuando ya está abierta: KWin puede marcarla en la Barra en vez de traerla al frente (protección contra ventanas que roban el foco). Por probar.
- Queda sin efecto el "lienzo que crece con la pantalla" (ahora es una ventana a su tamaño).
- ✅ **Prueba 2026-11-29 (v2.1):** ventana, cabecera, arrastrar, estirar, acomodar, columna que se desplaza y tamaño recordado: bien. Arreglado: los iconos de Minimizar · Maximizar · Cerrar de la cabecera se veían pixelados. Andrés revisa con diseño la distribución del espacio.

## 2026-11-29 · Ajustes, revisión grande (ficha 🆕 del 2026-11-29)
- **Barra de título normal de 44** (Compacto 36): icono + "Ajustes" Montserrat 13/600, **"Busca un ajuste"** al centro (30 % del ancho, entre 240 y 420) y la píldora a 10. La dibuja la app (igual a la del marco), porque la búsqueda no puede ir dentro de la barra de KWin. Inactiva: lo de la barra al 50 %. ⚠️ Icono: el de sistema de Plasma mientras no haya icono de Ajustes de Borealis.
- **Mi perfil** primera tarjeta (52, avatar 36, nombre + "Mi perfil"). Columna de 300 sin subtítulos; el subtítulo va bajo el título del panel (14/500, 70 %). **Bloque centrado** columna + 32 + panel hasta 880, márgenes 24/32 según el ancho (1400). Panel con alto según su contenido (mín. 420), sin borde.
- **Búsqueda:** lista de hasta 6 (nombre + ruta), sin tildes ni mayúsculas que importen; "Enter" o clic abre la tarjeta, lleva la fila a la vista con el foco y un brillo del aro de 1,2 s. "Ctrl" + "F" o escribir desde la columna. Sin resultados: "No encontramos «…». Prueba con otra palabra." Por ahora encuentra las tarjetas y las filas de Conexiones y Pantalla y sonido.
- **Revisión UX:** Escala y Resolución con la franja "¿Mantener este tamaño?/esta resolución?" y vuelta sola en 15 s · lo elegido con tinte de su color sin aro (aro solo ratón encima y teclado) · tarjetas sin fondo en reposo (6 % encima) · nombres amables de sonido (Parlantes del PC, Audífonos, Monitor (HDMI), Micrófono del PC…; si hay dos iguales, "… 2") · resoluciones solo las estándar que caben, la nativa (Recomendada) y la actual · brillo honesto ("Este monitor se ajusta desde sus propios botones") · títulos Montserrat 700 24 (panel) y 19 (subpanel).
- **Maximizada:** fondo al 97 %. **Aura:** la de arriba se oculta de verdad cuando una ventana tapa su lugar (antes quedaba detrás y se veía a través).
- **Ventanas:** la barra de título de todas las ventanas (también las nuestras) con icono + Montserrat 13/600.
- **Prueba 2026-11-29 (revisión grande):** casi todo bien. Arreglado: la lista de resultados salía fuera de la pantalla; la búsqueda se quedaba con el cursor al elegir otra cosa; las listas desplegables y los resultados no se cerraban con un clic afuera; en **Compacto** la búsqueda y la píldora quedaban pegadas arriba (ahora 28, como el marco); los iconos de Minimizar · Maximizar · Cerrar se pixelaban a 125 % (ahora se dibujan con líneas simples, nítidas a cualquier escala). La resolución muestra la que está puesta aunque sea rara ("2559 × 1251" en la máquina virtual); las raras no aparecen en la lista.
- Arreglado (2026-11-29): al hacer clic en una fila quedaba con el aro (parecía elegida y con foco a la vez). Ahora **el aro es solo para el foco del teclado y el ratón encima**; con una lista abierta, el ratón encima vale solo en la lista. Los iconos de Minimizar · Maximizar · Cerrar de Ajustes eran más grandes que los del marco de las demás ventanas: ahora tienen sus mismas medidas y grosores.
- **Decisión de Andrés (2026-11-29): "el sistema debe ser consistente".** La píldora que dibujaba Ajustes se veía distinta (y levemente pixelada a 125 %) porque no era la del marco. Ahora **Ajustes usa la barra de título del marco** (icono, "Ajustes" y la píldora: la misma pieza que en todas las ventanas) y **"Busca un ajuste" va en una franja pegada arriba**, centrada, dentro de la app (la ficha lo permite). Costo: ~44 px de alto para esa franja.

## 2026-11-30 · Ajustes v3 (§ 0)
- **Nada detrás:** Ajustes le pregunta a KWin si hay desenfoque: con desenfoque 92 %, maximizada 97 %, **sin desenfoque 100 %** (la máquina virtual no tiene desenfoque: ahí va al 100 %).
- **"Busca un ajuste"** arriba de la columna (300 × 32), Mi perfil a 16; resultados sobre la columna del ancho del campo; "Ctrl" + "F" sube la columna y da el foco. Se quitó la franja centrada. El panel empieza a la altura de la búsqueda (bloque a 16 o 32 de la barra de título).
- **Barra de título:** es la del marco (44 y píldora 32; en **Compacto 36 y 28**). En la prueba la Barra estaba en Compacto (`borealis-barra compacto`), que también achica las barras de título: eso explicaría los ~30/24 medidos. Por confirmar en Normal.
- Inicial del avatar en Montserrat 700. "Wi-Fi" con guion normal en todo Ajustes; subtítulo "Wi-Fi, Bluetooth y red".
- **Sin Wi-Fi o sin Bluetooth:** su sección no aparece; al final, "Este PC no tiene Wi-Fi ni Bluetooth. Si conectas un adaptador, aparecerá aquí." (o el que falte). Si se conecta uno, aparece solo. **Cable · Conectado** sin el nombre técnico.
- ✅ **Prueba 2026-11-30 (Ajustes v3):** todo perfecto (maximizada a 125 %: nada detrás, búsqueda en la columna, barra de título de 44 en tamaño Normal).
  - **Pedido de Andrés:** la animación de **maximizar** se sentía mucho más rápida y fuerte que la de **restaurar**; se queda con la de restaurar. Hecho (sale en el próximo despliegue): maximizar dura 360 ms y restaurar 250, con la misma curva suave, porque al crecer la ventana recorre más espacio. Vale para todas las ventanas.

## 2026-11-30 · Parche de tipografía
- Montserrat 700 en lo de todos los días: "Todas las apps" / "Tus apps a la mano" 28 · saludo de Aura 18 (Compacto 14) · "¿Qué ventana va aquí?" 20. Antes ya: barra de título de toda ventana (13/600), títulos de Ajustes (24 y 19), avatar sin foto.
- ⚠️ No estaba en la tabla: **títulos de los subpaneles del Centro rápido** (Wi-Fi, Bluetooth, menús de apps) pasan de Gloock 24 a **Montserrat 700, 19**, como los subpaneles de Ajustes (la regla: Montserrat en todo lo diario). Revisar con diseño.
- Gloock queda solo en el arranque y la marca. Acerca de, Bienvenida, inicio de sesión, bloqueo y Apagando todavía no existen como piezas propias.
- En el mismo despliegue: maximizar con el ritmo de restaurar, y el clic en la Barra quita la elección de los iconos del escritorio.

## 2026-11-30 · Respuestas de diseño de Ventanas (aplicadas)
- **§ 1 · Barra de título y fondo, una sola pieza.** Un solo fondo de ventana **#171519** en el esquema Borealis Oscuro (antes la barra usaba #1B1720) y en nuestras apps. **Nuestras apps:** la barra copia el fondo translúcido de la ventana (92 %; maximizada 97 %; sin desenfoque 100 %) y el desenfoque cubre también la barra. **Terceros:** barra opaca #171519. En la máquina virtual (sin desenfoque) todo va al 100 %.
- **Menú del clic derecho** con la sombra de las etiquetas (0 12 32, negro 65 %).
- **"¿Qué ventana va aquí?":** nombre de la app 14/700 y debajo el título de la ventana 12/500 (60 %) si es distinto. ⚠️ El nombre de la app sale de lo que va después de " — " en el título ("Capturas de pantalla — Dolphin" → Dolphin) o, si no hay, de la clase de la app ("Spotify"). Revisar con apps que no lo traigan.
- **"Mitad y mitad"** en el menú de la barra de título, debajo de "Acomodar a la derecha", solo en las ventanas de un grupo.
- **"Preferencias del sistema"** de Plasma ya no aparece en Todas las apps.
- Firefox con su barra, píldora Compacto 28 / 32 × 22, clic en la Barra con la ayuda abierta, Este PC en Dolphin mientras no haya Archivos, vidrio de los iconos sin desenfoque por ahora, NVIDIA y luces del teclado fuera de la alfa, primer uso en Bienvenida v2: **sin cambios, aceptados.** Papelera con los iconos del set: va en el paso de iconos del sistema.
- **Sigue en dev:** diagnosticar las miniaturas en vivo de la Barra en el portátil; captura de las esquinas redondas con desenfoque en el portátil.
- **Prueba 2026-11-30 (tipografía + respuestas de Ventanas):**
  - Arreglado: la sombra del menú del clic derecho se veía doble (una pegada y otra flotando) y la opción de abajo ("Cerrar") se salía del menú al pasar el ratón. Ahora la sombra es una sola, desenfocada, y el menú calza con sus opciones.
  - Arreglado: "Preferencias del sistema" seguía fijada en la Barra (era la app de Ajustes por defecto). Ahora la Barra fija **Ajustes de Borealis** y, en equipos ya instalados, se cambia sola al entrar.
  - **Pregunta de Andrés para diseño:** ¿el ratón encima de las opciones de un menú debería llevar también el aro degradado? Hoy los menús (Barra, Todas las apps, listas de Ajustes, este menú) solo cambian el fondo (#3C3448), como los prototipos. Dev recomienda dejarlo así en menús (aro en cada opción de una lista apretada se vería recargado), pero lo decide diseño.
  - **Andrés evalúa con diseño:** en "¿Qué ventana va aquí?" hay poco aire entre el título y las tarjetas y el texto de "Esc" no se lee. Idea: quitar todos los textos y dejar solo las ventanas (la interacción ya se conoce de otros sistemas).
  - ⚠️ **Maximizar y restaurar** se siente suave en unas apps y en otras no (no es constante). En la máquina virtual (sin tarjeta gráfica) las apps tardan distinto en redibujarse al cambiar de tamaño, y eso se nota en la animación. Revisar en el ROG antes de tocar más; si allá también pasa, se regula.
- Arreglado (2026-11-30): **Aura bajaba a la Barra al entrar, sin nada abierto.** Causa probable: si la sesión anterior terminó con Todas las apps abierta, quedaba guardado "abierta". Ahora Todas las apps avisa "cerrada" al arrancar, y Aura anota en el registro qué la hace bajar (por si hay otra causa).
- Arreglado: la **segunda sombra del menú** del clic derecho venía del estilo de Plasma, que le pone su sombra a todo menú. Ahora solo queda la de Borealis (también en las etiquetas de los botones).
- ✅ **Prueba 2026-11-30:** Aura se queda arriba al entrar y el menú tiene una sola sombra. **Tipografía y respuestas de Ventanas cerradas.**

## 2026-11-30 · Iconos de apps de terceros (paso 4)
- **Sin caja por defecto:** su propio icono, grande y directo (Barra 38, Compacto 32; Todas las apps 56 en la ficha de 64). Con el ratón encima o el foco aparece la caja (blanco 9 %) con el aro.
- **La caja se queda solo si hace falta**, detectado por el sistema: icono **oscuro** (brillo medio < 25 %: caja blanco 14 %), icono **pequeño** (no se agranda más del doble) o **sin icono** (su inicial Montserrat 700 al 45 % sobre Lily, Peach, Melon, Neptune o aurora-verde elegido por su nombre).
- **Mismo tamaño visual:** se recorta el aire transparente del icono y los casi redondos van un 6 % más grandes. Cada icono **se mide una vez** (herramienta propia) y se guarda; la primera vez puede tardar un instante.
- **Nuestras apps** (Ajustes) siguen con su caja de hoy hasta el paso de iconos del sistema (Orbit).
- ⚠️ La Barra solo puede medir los iconos de las apps que tienen su archivo de app (casi todas). Una ventana sin él queda con la caja de siempre.
- "Puente" ya se llama "Portal" en las fichas; en el código no había menciones. `portal.svg` no se instaló (como pediste).
- **Prueba 2026-11-30 (iconos de terceros):** sin caja y mismo tamaño: perfecto. Arreglado: la herramienta que mide los iconos se caía con algunas apps (avisos de "error fatal" y Konsole sin su caja clara). Ahora no se cae, se vuelve a medir todo, y si una app fallara no se reintenta.
- ✅ **Prueba 2026-11-30:** sin avisos de fallo; terceros grandes y sin caja. Konsole queda sin caja en la Barra porque su icono mide brillo 29 % (el límite de "oscuro" es 25 %); en Todas las apps sí lleva caja porque su icono más grande es de 48 (menor que 56). Andrés: "no importa". Para diseño: ¿subir el límite de oscuro a ~30 %? **Paso 4 (iconos de terceros) cerrado.**
- Arreglado (2026-11-30): **maximizar y restaurar** iban bien en Konsole y no en otras apps. Konsole toma su tamaño nuevo al instante; otras apps tardan un momento y la animación arrancaba antes, sin nada que animar (la ventana "saltaba"). Ahora la animación espera a que la app cambie de tamaño: todas se animan como Konsole.

## 2026-11-30 · Entrar y salir, entrega 1 (Inicio de sesión)
- Fedora 45 usa el **gestor nuevo de Plasma** (Plasma Login Manager). Su pantalla viene dentro del programa: Borealis lo **recompila con nuestra pantalla** desde el código fuente exacto de Fedora (queda a la par de su versión).
- Fondo **Aurora** desenfocado (22), oscurecido al 62 % y a 1.04. ⚠️ No el "fondo de bloqueo de la persona": el inicio de sesión corre antes de entrar y no puede leer tu carpeta. Cuando exista Ajustes › Apariencia › Fondo de bloqueo, se copia a un lugar que sí pueda leer.
- Hora y fecha arriba; avatar 120 con aro (tu foto o tu inicial en Montserrat 700); nombre en Gloock 40; campo "Contraseña o PIN" ya enfocado con el botón de la flecha; otras personas debajo; Accesibilidad (texto grande, alto contraste, teclado en pantalla) y teclado a la izquierda; Suspender · Reiniciar · Apagar a la derecha.
  - ⚠️ "Lector de pantalla" no está en Accesibilidad todavía (el lector no viene instalado).
- Errores: sacudida, "Esa no es. Inténtalo otra vez.", "Mayúsculas activadas" y espera creciente (3 = 30 s · 5 = 5 min · 6 = 10 min · luego el doble). ⚠️ La espera la lleva la pantalla (si se reinicia el PC, se reinicia la cuenta); la del sistema (pam_faillock) sigue con sus reglas.
- ⚠️ Invitado: llega con Ajustes › Cuentas.
- **Prueba 2026-11-30 (Inicio de sesión):** se ve perfecto. **Decisión de Andrés:** el error dice solo **"Intenta otra vez."** (la ficha decía "Esa no es. Inténtalo otra vez."). Agregado: el campo con foco lleva el borde de 2 px con el degradado y con el ratón encima se aclara; el botón de la flecha lleva el aro con el ratón encima. Corregido: la hora salía "P. M." en mayúsculas (ahora "p. m."). El desbloqueo sigue siendo el de Plasma hasta la entrega 2 (Bloqueo).

## 2026-11-30 · Entrar y salir, entrega 2 (Bloqueo)
- Reemplaza la pantalla de bloqueo de Plasma. Si nuestra pantalla fallara al cargar, Plasma pone la suya de respaldo: nunca te quedas por fuera.
- En reposo: fondo nítido, hora en Gloock 150 con "a. m." pequeño, fecha, pastilla "3 avisos · entra para verlos" (solo el número, lo anota Aura) y "Pulsa cualquier tecla o haz clic para entrar".
- Al tocar una tecla o hacer clic (500 ms): el fondo se desenfoca, la hora sube y se encoge, y aparecen avatar 96, nombre en Gloock 30 y el campo igual al del Inicio de sesión. La tecla que tocas ya se escribe en el campo. "Esc" o 20 s sin escribir vuelven a la hora grande.
- Error: sacudida y "Intenta otra vez." (como en el Inicio de sesión). "Entrar con otra persona" lleva al Inicio de sesión y tu sesión sigue bloqueada.
- Esquinas: Accesibilidad y teclado a la izquierda; solo Apagar a la derecha.
- ⚠️ Fondo: Aurora, no el fondo de bloqueo de la persona (llega con Ajustes › Apariencia).
- Incluye el puntero de texto sobre el campo del Inicio de sesión (pedido de Andrés).
- **Prueba 2026-11-30 (Bloqueo):** "En interacción lo veo bien". Ajustes para coincidir con el prototipo:
  - La hora salía en 24 h ("20:30 p. m.") y la fecha larga ("Lunes 30 De Noviembre"); ahora "8:30 p. m." y "Lun 30 Nov".
  - Reposo: hora centrada; "Pulsa cualquier tecla…" a 34 del borde; pastilla de avisos sin borde.
  - Despierto: **decisión de Andrés:** avatar, nombre y campo a la misma altura que en el Inicio de sesión (antes quedaban muy arriba); la hora queda justo encima.
  - Las dos pantallas: el botón de la flecha va con el degradado (estaba blanco); el foco del campo es el aro de 3 px con aire; las pastillas de las esquinas llevan el aro con el ratón encima o con Tab; el teclado ("ES") siempre visible.
  - Corregido: Aura no cargaba ("error al cargar Aura") por un cambio de esta entrega.
- **Prueba 2026-11-30 (Inicio de sesión y Bloqueo):** Bloqueo "todo ok". **Decisión de Andrés:** en el Inicio de sesión, el campo **no lleva el aro** por tener el foco (siempre lo tiene); basta el hover, que aclara el borde. En el Bloqueo se queda como está. Va con el siguiente despliegue.

## 2026-11-30 · Entrar y salir, entrega 3 (Apagando y Antes de apagar)
- **Apagando:** al confirmar Apagar en el Centro rápido sale "Hasta pronto, <nombre>" (Gloock 40) con el isotipo de 130 y su animación de espera en bucle, sobre el fondo desenfocado; luego, negro. **Reiniciar:** lo mismo sin el nombre. **Cerrar sesión:** va directo al Inicio de sesión (como el prototipo).
  - ⚠️ El fondo es Aurora desenfocado (igual que Inicio de sesión y Bloqueo), no una foto del escritorio.
- **"Actualizar y apagar":** si hay una actualización lista, el botón de la fila de apagado lo dice. Se aplica al prender.
- ⚠️ **Antes de apagar — límite real:** las apps no le cuentan al sistema qué tienen sin guardar; cada una pregunta con su propia ventana cuando se le pide cerrar. No se puede armar de forma confiable la lista "Estas apps tienen cambios sin guardar" con "Ver". Lo hecho: si una app frena el apagado para preguntar, "Hasta pronto" se aparta para que se vea su pregunta; si se cancela, desaparece y el escritorio queda como estaba. **Para diseño:** ¿basta así, o se diseña otra cosa?
- **Prueba 2026-11-30 (Apagando):** "Hasta pronto" se ve bien, pero la pregunta de KWrite (cambios sin guardar) quedó **detrás** y Plasma apagó igual. Las ventanitas de pregunta no salen en la lista de ventanas. Arreglo: si el apagado tarda más de 3 s, "Hasta pronto" se aparta y queda a la vista la pregunta. ⚠️ Consecuencia visible: en un apagado lento sin preguntas, se ve el escritorio cerrándose unos segundos antes del negro.
- **Prueba 2026-12-01 (Apagando):** la pregunta de KWrite ya se ve. Al cancelar, el escritorio quedaba sin responder porque "Hasta pronto" se volvía invisible pero seguía encima. Corregido: se quita del todo.
- **2026-12-01 · Antes de apagar (decisión de Andrés):** se construye la ventana de la ficha § 7 con la lista que da Plasma. El botón principal dice solo **"Apagar"** (no "Apagar igual"); al reiniciar, "Reiniciar". Debajo: "Si no eliges, se apaga en 2 minutos." (los 2 min vienen dentro de KWin; quitarlos exige recompilarlo).
  - Flujo: "Hasta pronto" → a los 3 s se aparta y se ve la pregunta de la propia app → a los 10 s, si sigue abierta, sale "Antes de apagar" (en vez del aviso de Plasma, que ya no sale en Aura).
  - La fila muestra el nombre de la app y, como documento, el título de su ventana sin el nombre de la app (no siempre es el documento).
  - **Para diseño:** el nombre del documento no siempre se sabe; la pregunta de la app sale primero y la nuestra después.
- **2026-12-01 · Pantalla de carga de Plasma (decisión de Andrés):** se quita la pantalla que salía al entrar, antes del escritorio (traía el aniversario de 30 años de KDE). Ahora el escritorio aparece directo, como dice la ficha (§ 5 "Al entrar").
- **Prueba 2026-12-01 (Antes de apagar):** no salió: la pantalla se quitaba a mitad del apagado (entre sus dos tiempos Plasma dice un momento que no se está apagando). Corregido. Va con este despliegue también: sin la pantalla de carga de Plasma.
- **2026-12-01 · Antes de apagar, versión 2 (idea de Andrés):** al elegir Apagar, **antes de despedirse y sin cerrar nada**, se revisan los títulos de las ventanas: si alguno trae la marca de "sin guardar" ("*", "●"), sale centrada "Antes de apagar" sobre un fondo parejo (tapa ventanas y Barra; fondo de pantalla desenfocado, oscurecido al 45 % para que se vea). Cancelar = todo queda donde estaba (ninguna app pregunta). Ver = cancela y trae la app. Apagar = "Hasta pronto" y, si una app frena, se apaga igual (ya se decidió).
  - Respaldo para apps sin la marca: la pregunta de la app a los 3 s y "Antes de apagar" a los 10 s.
  - ⚠️ Para diseño: la marca en el título la usan la mayoría de editores, no todas las apps.
  - Corregido: el aviso de Plasma llegaba como "Notificaciones del sistema" y no se reconocía (salía en Aura).
  - La pantalla del aniversario de KDE: el cambio se aplica al entrar, así que desaparece desde el siguiente inicio de sesión.
- **Prueba 2026-12-01:** "Antes de apagar" — "espectacular" (Andrés). Ajustes:
  - "Si no eliges, se apaga en 2 minutos." solo sale cuando Plasma ya está apagando (antes no corre ningún tiempo).
  - Al apagar, "Hasta pronto" volvía al escritorio unos segundos antes del negro (el respaldo de los 3 s). Ahora se queda hasta el final; si una app sin la marca frena, "Antes de apagar" sale encima a los 10 s.
  - **Al entrar:** sin la pantalla de carga de Plasma quedaba negro mientras cargaba el escritorio. Ahora hay una propia: el fondo del Inicio de sesión (desenfocado y oscuro) que se va enfocando hasta quedar igual al escritorio. Sin logo ni textos. ⚠️ Usa Aurora; con otro fondo de escritorio el último paso no empata (llega con Ajustes › Apariencia). **Para diseño:** ¿así, o con algo encima?
- **Prueba 2026-12-01 (Al entrar):** seguía negro. Causa: la pantalla de carga corre sin aceleración gráfica en la máquina virtual y el desenfoque no se dibuja. Ahora el fondo nítido va siempre debajo: con aceleración se ve el desenfoque que se enfoca; sin ella, el fondo con el oscurecido que se aclara.
- **Pregunta de Andrés (2026-12-01):** al reiniciar solo sale el logo (ficha § 8: "Al reiniciar: lo mismo, sin el nombre"). **Decisión de Andrés:** se queda como está (solo el logo al reiniciar).
- **2026-12-02 · Campo del Bloqueo (decisión de Andrés):** sin el aro por tener el foco, igual que el Inicio de sesión (el prototipo lo pone en los dos). El campo siempre tiene el foco, así que el aro quedaba fijo. Basta el hover.
- **2026-12-02 · Prueba en la USB (ROG real):** se siente fluido, con momentos de congelamiento (casi seguro por la velocidad de la USB/SD; revisar al instalar en disco). Al entrar hay un parpadeo al principio (el paso del Inicio de sesión a la sesión). En Ajustes, la barra de título y el fondo se ven de tonos distintos (debe ser el mismo traslúcido con desenfoque): pendiente de foto para revisar.
- **2026-12-02 · Ajustes en el ROG:** se ve una línea entre la barra de título y el fondo: la barra sale traslúcida y el fondo de la app opaco (negro). Causa: Ajustes preguntaba por el desenfoque una sola vez y de otra forma que el marco; en el ROG le dijo "no". Ahora pregunta igual que el marco y se actualiza solo.
- **Iconos del escritorio en la USB:** solo sale la Papelera porque así es por defecto (ficha: Papelera encendida; Este PC y Mi carpeta apagados). En la máquina virtual se habían encendido.
- **2026-12-02 · Ajustes en el ROG:** barra y fondo ya coinciden, pero el fondo **no desenfoca** (se lee nítido lo de atrás). El pedido de desenfoque se perdía al abrir; ahora se repite al mostrarse, al activarse y cuando KWin confirma. Maximizada al 97 % es lo de la ficha (Andrés lo vio "sólido"; si se quiere más traslúcida, va a diseño).

## 2026-12-02 · Entrar y salir, entrega 4 (Arranque)
- **Ninguna línea de texto al prender, reiniciar ni apagar** (pedido de Andrés): el programa de arranque (GRUB) venía mostrando su menú 1 s en cada arranque. Ahora se esconde y el menú solo sale si el arranque anterior no terminó bien (10 s, como la ficha). También más silencio en los mensajes del sistema. ⚠️ El primer arranque tras instalar esta versión puede mostrar el menú una vez.
- **Volver solo tras 3 fallos:** con greenboot. Se considera que arrancó bien cuando el Inicio de sesión está andando. Si la versión nueva no lo logra 3 veces, arranca la anterior y queda como la principal.
- **Aura lo cuenta:** "Volviste a la versión anterior" en lugar del saludo (sin números: los de hoy son técnicos, p. ej. "0.1.20261202.45"). **Para diseño:** cómo nombrar las versiones.
- **El menú "Borealis no pudo iniciar"** con nuestro diseño: en investigación (vive fuera de la imagen; si es riesgoso, se trae a diseño). Hoy sale el menú del sistema con sus textos.
- **Desbloquear disco:** queda para cuando el instalador ofrezca cifrar el disco (hoy no se puede probar).
- **Prueba 2026-12-02 (0.5.20261202.132):** arrancó pero se quedó el texto del arranque; el Inicio de sesión no se mostró (agetty fallaba en la terminal). Andrés volvió a la anterior. Causa probable: las instrucciones de arranque nuevas ("splash" y más silencio). Se vuelven a las de antes; se conservan el menú escondido y la vuelta a la anterior.
- **Prueba 2026-12-02 (con las instrucciones de arranque de antes):** arranca sin texto y la animación se dibuja bien. Al terminar la animación hay un parpadeo fuerte a negro antes del Inicio de sesión (en la máquina virtual; falta ver en la USB).

## Pendientes en equipo real (decidido 2026-12-02)
Se terminan las fichas de la alfa probando en la máquina virtual. Esto se prueba en el ROG cuando Andrés instale el SSD (la USB tiene mucho lag y no es una prueba justa), una cosa a la vez:
1. Texto al prender, reiniciar y apagar (en la USB sí sale; en la máquina virtual ya no).
2. Parpadeo a negro al terminar la animación y al pasar del Inicio de sesión al escritorio. También al cerrar sesión y al entrar (visto el 2026-12-18 con "tu fondo en todas partes": hay un corte a negro en los dos casos).
3. Desenfoque de Ajustes y del resto (la máquina virtual no tiene tarjeta gráfica).
4. Miniaturas en vivo de la Barra.
5. Brillo y modo de gráficos (Estándar / Ultimate); decisión del controlador de NVIDIA.
6. Luces del teclado del ROG.
7. "Antes de apagar": botones Ver y Apagar.
8. Congelamientos (confirmar que eran de la USB).
9. Nitidez de los iconos Orbit a escala 100 %, 125 % y 150 % (en la máquina virtual se ven algo pixelados; los SVG son vectoriales, probablemente es VirtualBox estirando la ventana).
- **Arreglado (va en el próximo despliegue):** el logo del arranque se movía hacia arriba a la izquierda justo antes del Inicio de sesión. Pasaba cuando la pantalla cambiaba de tamaño a mitad del arranque: ahora el logo se vuelve a centrar.
- **Prueba de falla 2026-12-02:** la versión que falla sí se detectó 3 veces. Al tercer fallo, la vuelta a la anterior se quedó a medias por una falla conocida de una pieza del sistema (bootc-dev/bootc#2687, en equipos instalados con el instalador de Fedora), así que no se reinició solo y Aura no avisó. **Arreglado:** se crea lo que faltaba en cada arranque, la prueba usa una instrucción de arranque propia y el aviso de Aura sale de lo que registra greenboot. Por confirmar: en los arranques fallidos no se vio el menú.
- ✅ **Prueba de falla 2026-12-02 (segunda vez):** la versión que falla se detecta, el sistema vuelve solo a la anterior, la deja fija y Aura dice "Volviste a la versión anterior". **Ficha "Entrar y salir" cerrada.** Quedan para diseño: el menú del arranque cuando algo falla (hoy no se vio; con textos de Fedora si sale) y el parpadeo a negro al final de la animación (lista de equipo real).

## Iconos · entrega 1: Orbit (2026-12-02)
- Orbit instalado y **por defecto** (también en equipos ya instalados, una sola vez). Lo que Orbit no trae sale de Breeze oscuro.
- Ajustes usa su icono Orbit (`borealis-ajustes`). Archivos y Bienvenida lo tomarán cuando sean nuestras apps (sus fichas).
- **Escritorio:** Papelera, Este PC y Mi carpeta pasan del cuadro de vidrio con icono de línea al **icono Orbit de 52 con sombra**, como en el lienzo «Kit de iconos» › En uso · F3. Se mantienen la zona de 92, el encima, el elegido y el nombre 13/600 (en el lienzo es 12: lo dejé en 13 como dice la ficha del escritorio; por confirmar).
- "Puente" → "Portal": en el código no quedaba ningún "puente".
- **Lite (LXQt):** todavía no existe en la imagen; el `icon_theme=Orbit` se pone cuando se construya Lite.
- **Prueba Orbit 2026-12-02:** ✅ Orbit en el escritorio. Arreglado: la sombra se veía **a través** de la Papelera de cristal (ahora va solo por fuera del dibujo). Arreglado: **nuestras apps** (Ajustes) seguían en la caja vieja con el icono chico; ahora van **como las de terceros: su icono Orbit completo, sin caja** (Barra y Todas las apps), por pedido de Andrés.
- **Icono de Ajustes (Orbit) en la Barra:** se ve desnivelado, corrido hacia un lado en el eje vertical, y es más ancho que alto. Andrés le pide a diseño una versión **más cuadrada**; al llegar, se reemplaza `borealis-ajustes.svg` en Orbit.
- **Orbit v1.1 instalado** (Ajustes cuadrado y centrado; el paquete trae también retoques en otros archivos).
- **Para diseño · escritorio:** Andrés ve "efectos raros" en los iconos del escritorio. Lo que hay en los dibujos mismos: la **Papelera** es de cristal **oscuro** (por eso se ve una caja oscura detrás del contenido); **Este PC** trae un **resplandor Peach** detrás de la pantalla (el "velo"); y los tres traen su propia **sombra de piso** (una elipse negra abajo). Encima va la sombra que pide la ficha Orbit § 6 (solo por fuera del dibujo). Decidir: ¿se quita nuestra sombra (ya traen la de piso), se ajustan los dibujos o ambos?
- **Para diseño · Orbit se ve distinto en el sistema que en Illustrator:** 42 de los 79 SVG usan **recortes o máscaras** (clip-path / mask). El sistema los ignora al dibujar iconos, por eso el resplandor de Este PC se sale de la pantalla (el "velo Peach") y la Papelera se ve rara. Pedido: exportar **sin clip-path ni mask** (formas ya recortadas; perfil SVG Tiny 1.2 si se puede); el **objeto llenando casi todo el lienzo de 64** (2–4 px de margen); **sin sombra de piso ni resplandor por fuera del objeto**. Medidas en pantalla (escala 100 %): Barra 38 en ficha de 46 (Compacto 32 en 38); Todas las apps 56 en 64 (Amplia 63 en 72, Compacta 49 en 56); escritorio 52. Andrés decidió dejar la sombra del escritorio como está mientras tanto.

## Iconos · entrega 2: familia 1 (2026-12-02)
- La mayoría ya era de la familia 1 (Centro rápido 27 de 31, Ajustes 12 de 19). Cambiados ahora a los oficiales: cable (Centro rápido), candado de red (Wi‑Fi), cámara y micrófono (Aura · en uso), luna de No molestar (Aura), TV (Todas las apps), carpeta, imagen y CD/DVD (búsqueda), Dispositivos, Mi perfil, candado y parlante (Ajustes).
- **Sin equivalente en la familia 1 (se quedan como en el prototipo):** campana de avisos, "+" de agregar, flechita "abajo" (desplegar), enchufe (equipo sin batería), tabla/calendario de Aura, "×" y "−" pequeños de las miniaturas y del reproductor, y el sol simple del deslizador de brillo. **Para diseño:** ¿se suman a la familia 1?
- Controles de música (anterior, reproducir/pausa, siguiente): ya son casi iguales a los de la familia 1; se dejan como en el prototipo.
- Inicio de sesión y Bloqueo no entran en esta ficha (la ficha nombra Barra, Centro rápido, Aura, Todas las apps, Ajustes y Archivos).
- **Orbit v1.2 instalado** (sin recortes ni máscaras, sin sombra de piso, objeto llenando el lienzo). Las medidas guardadas de los iconos de la Barra y Todas las apps se rehacen solas (para que Ajustes tome su tamaño nuevo).
- **Archivos:** todavía no hay app Archivos nuestra (se usa la del sistema mientras tanto), así que no existe su `.desktop`. `Icon=borealis-archivos` va en la ficha de Archivos (paso 7), apenas exista.
- ✅ **Iconos cerrado (2026-12-02):** Orbit v1.2 y familia 1 validados por Andrés en la máquina virtual (escritorio y Barra).

## Archivos · entrega 1: ver y moverse rápido (2026-12-02)
- Archivos ya es **nuestra app** (`borealis-archivos`, icono `borealis-archivos` de Orbit). Esta entrega: ventana, panel izquierdo (ajustable de 170 a 360, doble clic vuelve a 206), ruta en pastillas, Atrás/Adelante, "Buscar aquí", cuadrícula y lista (con columnas a elegir y orden por columna), carpeta vacía, "Cargando… n", "Esta carpeta tarda en responder" y escribir para saltar a un nombre.
- **Barra de título:** la pone el marco del sistema, como en Ajustes (decisión del 2026-11-29). El prototipo dibuja sus propios botones de ventana; Archivos no.
- **Este PC:** muestra "Disco del equipo" (abre `/`) y las memorias USB conectadas; la barra de estado dice el espacio libre con una barra de uso con el degradado. El prototipo no define qué hay dentro de Este PC: **por confirmar** con diseño.
- **Aún no (entregas 2 y 3):** elegir varios, copiar/mover/borrar, menú del clic derecho, "Nueva carpeta" (por eso no está el botón +), Archivos como app predeterminada (el escritorio y las apps aún abren el gestor del sistema), avance en Aura, expulsar, nube.
- **Medición:** `herramientas/medir-archivos.sh` crea las carpetas de prueba (100.000 archivos; 10.000 imágenes) y mide. Las metas (300 ms / 500 ms) son del equipo real; en la máquina virtual se mide solo como referencia.
- **Decisión de Andrés (2026-12-02):** cuando Archivos funcione bien (después de compararlo con Dolphin en el equipo real), **se quita Dolphin de la imagen**. Mientras tanto sigue instalado como respaldo. Rumbo general: tener el software más propio posible.

## Archivos v1.1 (2026-12-03)
- **Cabecera compartida de nuestras apps (propuesta de dev, aprobada por Andrés):** en vez de que cada app dibuje su cabecera, hay una sola pieza (alto 58) con la píldora de controles igual a la del marco, arrastrar para mover y doble clic para maximizar; cada app pone su contenido a la izquierda, al centro (centrado en la ventana) y a la derecha. Archivos la estrena. **Para diseño:** ¿Ajustes también pasa a la cabecera compartida (sin la barra del marco)? Así las dos apps se ven iguales; hoy Ajustes sigue con la barra del marco (decisión del 2026-11-29).
- La ruta en pastillas, si no cabe, se corta **por el principio** con "…" (la carpeta actual siempre se ve).
- La cabecera no tiene versión Compacta (la barra del marco sí: 36). **Por confirmar** si hace falta.
- **Pestañas en Archivos (pedido de Andrés):** varias carpetas en pestañas, arrastrar una pestaña afuera para separarla en otra ventana y volver a meterla. Recomendación de dev: **después de la alfa** (separar y reintegrar ventanas es lo costoso), pero **pintarlo ya**, porque las pestañas seguramente van en la cabecera y conviene dejarles su lugar desde ahora.
- **Pedido de Andrés (2026-12-03) · tamaños de icono en Archivos:** poder elegir iconos **pequeños, medianos y grandes** (como en Windows) desde algún menú. No está en la ficha: **diseño define** los tamaños (celda e icono de cada uno), dónde se elige (¿menú del botón de vista? ¿clic derecho en vacío?) y si se recuerda por carpeta o para todo. Dev: el motor ya lo permite sin cambios (solo cambia la medida de la celda). Junto con esto, Andrés trabaja con diseño los **símbolos de las carpetas Orbit, que se ven muy pequeños**.

## Archivos · entrega 2: elegir y actuar (2026-12-03)
- Hecho: elegir varios (clic, "Shift", "Ctrl", flechas, "Ctrl" + "A", recuadro), menú del clic derecho (sobre uno, sobre varios, en vacío y en la Papelera), copiar · cortar · pegar (se entiende con las demás apps), cambiar nombre en el lugar (F2; el campo crece y se encoge), carpeta nueva (botón + de la cabecera), mover a la Papelera, restaurar, eliminar para siempre y vaciar (con la franja Melon y el foco en "Cancelar"), arrastrar y soltar (carpetas, panel izquierdo, Papelera; a otro disco copia), Vista rápida ("Espacio") y panel de Detalles (botón ⓘ).
- **Vista rápida:** la foto se muestra **entera** (la caja toma su forma, hasta 760 × 428), no recortada como en el prototipo (que la llena). Así se ve la foto completa. **Por confirmar.**
- **Desplazar:** la rueda y la barra delgada de la derecha. Arrastrar con el ratón sobre los archivos ya no desplaza: dibuja el recuadro para elegir o mueve archivos (como en cualquier gestor de escritorio). La barra delgada no está en el prototipo: **por confirmar** su aspecto.
- **Copias largas:** mientras llega la entrega 3, el avance se ve en la barra de estado ("Copiando 3 elementos · 45 %"), no en Aura.
- **En la Papelera:** abrir un archivo dice «En la Papelera no se abre: primero «Restaurar».» Lo de la Papelera no se arrastra (se restaura con el botón o el menú).
- **Pegar algo con el mismo nombre:** se pega como «Foto (1).jpg» sin preguntar. Restaurar algo cuyo lugar ya está ocupado: «Foto (restaurado).jpg». **Por confirmar** si diseño quiere preguntar.
- **Atajos sumados (no estaban en la ficha):** "Ctrl" + "Shift" + "N" carpeta nueva; "Shift" + "Supr" eliminar para siempre (con franja); tecla Menú abre el menú del elemento.
- **Prueba entrega 2 (2026-12-03), arreglado:** (1) el recuadro para elegir no se veía (error de dev); (2) al hacer clic fuera quedaba el borde: ahora el clic fuera quita todo; el borde sale con el ratón encima, y el elegido con el foco lleva borde y tinte (como el prototipo); (3) cambiar nombre o carpeta nueva: "Esc" y "Enter" no cerraban el campo; ahora siempre cierran ("Esc" deja el nombre anterior). El campo toma el estilo del prototipo (fondo Night, borde del énfasis).
- **Falta en el paquete v1.2:** la ficha nombra `os-cabecera-borealis.md` (cabecera de 56, Compacto 48), pero no venía en el zip. Hoy la cabecera mide 58. **Pedir a diseño** esa ficha.
- **Cabecera Borealis v1.1 (2026-12-03), construida:** barra de 48 (Compacto 40) en todas las ventanas; una sola píldora dibujada por el mismo código en el marco del sistema y en nuestras apps; Ajustes en una fila (icono + "Ajustes" 13/600, búsqueda al centro, la columna empieza en Mi perfil). **Falta:** el clic derecho en la cabecera de nuestras apps (el menú de ventana hoy solo sale en la barra del sistema); va en el próximo parche.
- **Cambiar nombre (arreglado otra vez):** el campo ahora es uno solo de la ventana, encima del nombre del elemento.
- **Grosor del texto (2026-12-04), decisiones de dev para revisar:** (1) en Aura y en los avisos, el nombre de quien escribe o de la app ("Descargando", "Telegram · 3 nuevos") quedó como **título (700)** y el mensaje como contenido (400), para que la fila tenga jerarquía. (2) La **pantalla de entrada** (inicio de sesión) no cambia: corre antes de que la persona entre y usa siempre Regular. (3) El título de las ventanas de terceros (barra del sistema, 13/600) no sigue el ajuste todavía. (4) Los títulos del lateral de Archivos ya van en el color de énfasis (hoy Lily fijo hasta que Archivos lea el énfasis de Ajustes).
- **Vista rápida (prueba de Andrés, 2026-12-04):** Andrés la pidió más grande y con menos sombra. En prueba: caja de hasta el 86 % del ancho y el 78 % del alto de la ventana (antes 760 × 428), sombra negra al 35 % y 14 hacia abajo (antes 60 % y 28). **Pedir a diseño** que confirme o ajuste las medidas en la ficha.

## Archivos · v1.2 Horizonte y entrega 3 (2026-12-05 al 2026-12-08)
- **Horizonte (aprobado por Andrés en la 154):** cambios pedidos al probar: el nombre del disco va siempre en una línea; en medianos la tarjeta tiene ancho fijo (cabe "999 GB libres de 999 GB"); todas las tarjetas miden lo mismo, con o sin Expulsar; se quitó la línea de arriba "Disco del sistema · … libres" con su barrita (cada tarjeta ya lo dice).
- **Este PC abre el disco completo**, no Inicio como en el prototipo (Inicio ya está en el panel). **Por confirmar.**
- **Idea de Andrés para decidir:** "Cambiar nombre" en el clic derecho de una memoria o disco (un nombre que solo recuerda Borealis, sin tocar el disco). Propuesta de dev: sí para memorias y otros discos; "Este PC" fijo.
- **Nube:** como Borealis no sabe cuánto espacio tiene la cuenta, la tarjeta de una nube muestra solo el cielo (sin aurora ni %), el nombre del servicio y "Se sincroniza con su app". **Por confirmar** el texto.
- **"Conectaste «nombre»" en Aura:** no salió desde Archivos (cada ventana abierta lo diría y, con Archivos cerrado, nadie). Debe ser del sistema; queda pendiente.
- **Dolphin:** ya no es el predeterminado, no aparece en Todas las apps ni en la Barra. **Se queda instalado solo para "Ver todos en Archivos"** de Todas las apps, porque Archivos todavía no busca en todo el equipo. Para quitarlo del todo: **pedir a diseño la búsqueda en todo el equipo dentro de Archivos.**
- **Color de énfasis:** Archivos ya lo lee y cambia en vivo, pero el selector de Ajustes › Apariencia aún no existe (Lily mientras tanto).
- **Un .exe abre Portal:** espera a que exista la app Portal.
- **Aura y las copias (prueba de Andrés, 2026-12-08):** el avance de las copias ya se ve en Aura. Arreglado por dev: la píldora decía "Descargando" también en las copias; ahora dice "Copiando" o "Moviendo", con un icono de dos hojas, y al terminar "Copia terminada".
- **Pedido de Andrés para diseñar (1): cancelar desde Aura.** Técnicamente se puede (Plasma deja detener la tarea). Falta decidir dónde va: propuesta de dev, un botón redondo "×" (o "Cancelar") a la derecha de la fila en EN CURSO de la Aura ampliada, y quizás en la píldora al pasar el ratón.
- **Pedido de Andrés para decidir (2): ver en Aura toda copia, también en el mismo disco.** En el mismo disco la copia es instantánea (el disco no duplica los datos hasta que cambian), así que no hay avance que mostrar. Opción: una línea corta al terminar ("Copiado · nombre"). Ojo: las copias desde la terminal no avisan a nadie; solo las de apps que informan su avance.

## Archivos · Abrir con (entrega 3 § 2) — 2026-12-08
- **"Buscar en la Tienda"** todavía no tiene a dónde ir, porque la Tienda de Borealis no existe aún. Mientras tanto, abre el buscador de apps que trae el sistema, ya filtrado por ese tipo de archivo. Cuando exista la Tienda, se cambia ahí.
- La ventanita "Elegir otra app…" no tiene un diseño dibujado en el prototipo. Se armó con lo que dice la ficha (cabecera de 48, solo cerrar, lista con icono y nombre, "Otras apps" plegado, casilla y botones). Lo elegido lleva el tinte del énfasis al 20 %. Conviene que diseño la mire.

## Archivos · Tareas en Aura (entrega 3 § 3a y 3b) — 2026-12-09
- **"No cabe en «USB»: faltan 3,2 GB"**, "No puedes guardar en «…»" y el aviso de los archivos de más de 4 GB salen en Aura como un aviso normal, todavía no en Nova. En Aura, lo único que hoy sale en rojo es un aviso "urgente", y ese abre una tarjeta que no se va sola, demasiado para esto. Falta decidir cómo se ve un **aviso de problema que no es urgente**: por ejemplo, el título en Nova con la duración normal.
- Si una carpeta que copias trae dentro un archivo de más de 4 GB, ese archivo no se puede sacar de la copia, así que la memoria lo rechaza a mitad de camino. Los archivos grandes que eliges sueltos sí se dejan fuera antes de empezar, y el resto se copia.
- **Prueba de Andrés (2026-12-09), paso 3 completo:** copiar, cancelar, conflictos y Deshacer funcionan como se esperaba. Hay detalles de cómo se ven los mensajes en Aura que Andrés deja **para la fase de pruebas de la beta**.

## Archivos · Cambiar nombre de discos (entrega 3 § 4) — 2026-12-09
- Si otra app tiene abierta la memoria, el aviso dice "Algo está usando «USB». Ciérralo y vuelve a intentarlo", sin nombrar la app. Saber qué app es requiere más trabajo y queda para después.
- El menú del disco trae **Abrir · Cambiar nombre · Expulsar**. Falta **Detalles**: el panel de Detalles todavía solo sabe mostrar archivos. Diseño puede decidir qué muestra para un disco (formato, espacio, nombre real…).
- **Pedido de Andrés (2026-12-09): que Aura avise al conectar una memoria.** Ya está decidido en las respuestas de diseño de la entrega 3 (punto 9): **"Conectaste «nombre»"** lo dice el sistema, con el botón **Abrir en Archivos**, y va en la ficha de respuestas de Barra, Aura, Centro rápido y Todas las apps. Dev lo construye cuando llegue esa ficha (o antes, si diseño lo prefiere).
- **Límite de letras en el nombre del disco (prueba de Andrés, 2026-12-09):** el límite lo pone el formato de la memoria (FAT32 guarda solo 11 letras), así que se mantiene como dice la ficha. Andrés pidió que, si la persona intenta escribir más, se explique: aparece debajo del campo, en Melon, **"En FAT32 el nombre admite hasta 11 caracteres"** (o el formato que sea), y el contador sigue como estaba. Diseño puede ajustar el texto o el color.
- **Pedido de Andrés (2026-12-09): "Actualizar" en el menú del fondo** (clic derecho en el espacio vacío), en el escritorio y en las carpetas de Archivos, para refrescar lo que se ve. Dev lo agrega cuando toque ese menú; diseño puede decidir el lugar exacto y si lleva atajo (F5).
- **Pendiente con diseño (prueba de Andrés, 2026-12-09): el mensaje de la nube con su app cerrada.** Hoy la tarjeta dice "Abre Dropbox para sincronizar". El doble clic abre la carpeta y muestra lo que ya está en el equipo, pero eso puede no estar al día con la nube. A Andrés el mensaje le parece confuso (parece decir que el doble clic abre la app), y en la tarjeta mediana no cabe. Dev propone algo como "Sin sincronizar"; diseño decide el texto.
- **Paso 7 de la entrega 3 (2026-12-09):** (1) Una memoria protegida contra escritura (con la pestañita) también se ve como "tiene errores y solo se puede leer": el sistema no las distingue. Diseño puede preferir un texto que sirva para las dos. (2) El aviso "Retiraste «USB» sin expulsarla" solo sale si Archivos está abierto; para que salga siempre lo tendría que dar el sistema (como "Conectaste «…»").
- **Pendiente con diseño (prueba de Andrés, 2026-12-11): los mensajes de error de Archivos no se ven.** Van en la barra de estado de abajo, en texto pequeño, con la salida al lado ("No tienes permiso para abrir «x»" · Detalles; "«x» ya no está…" · Actualizar; "«USB» tiene errores…" · Abrir de todas formas). Así lo pide la ficha (§ 8: "Aura o la barra de estado del panel"), pero en la prueba pasan desapercibidos. Andrés lo revisa con diseño antes de seguir: dónde van, cómo se ven y cuánto duran.
- **Parche de color de énfasis = mezclas (2026-12-11), lo que dev hizo distinto o dejó para después:**
  - **Borealis conserva el degradado de hoy** (Lily → Peach → Melon de izquierda a derecha). La ficha lo escribe al revés (Melon → Lily); se dejó como está hoy porque la regla es que con Borealis nada cambie.
  - **Pantalla de bloqueo:** no cambia con la mezcla, para verse igual que el inicio de sesión (que no puede saber qué mezcla eligió cada persona).
  - **"Color de los sensores en uso"** (Privacidad y seguridad) todavía no existe en Ajustes. Mientras tanto, los sensores van en Melon y con Mars pasan solos a Lily. El menú con Melon apagado llega con el panel de Privacidad.
  - **Teclado en pantalla:** todavía no existe; tomará la mezcla cuando se construya.
  - **No molestar** (la luna de Aura) sigue en Lily con cualquier mezcla: se tomó como color de estado. Diseño puede decidir otra cosa.
  - En vez de una señal D-Bus, cada pieza mira el archivo de la mezcla (igual que con el grosor del texto). El cambio también es en vivo.
- **Avisos y permisos (2026-12-12), lo que dev hizo distinto o dejó para después:**
  - **"Confirma que eres tú" va siempre centrada en la pantalla, con todo atenuado.** Cuando una app pide la contraseña, el sistema no dice desde qué ventana la pidió, así que no se puede poner sobre esa ventana. Tampoco se desenfoca lo de atrás, solo se atenúa.
  - **El modo administradora de Archivos, por ahora, es para ver y abrir.** Carpeta nueva, Pegar, Cambiar nombre y Mover a la Papelera salen apagados, con la etiqueta "En el modo administradora solo puedes ver y abrir". Cambiar cosas del sistema desde aquí es delicado; diseño decide si se permite y con qué cuidado.
  - **La franja del modo administradora** dice "Estás viendo esta carpeta como administradora · Ten cuidado: lo que hay aquí es de todo el PC" con **Salir**, en el color base del énfasis con el escudo. El segundo texto lo puso dev; diseño puede cambiarlo.
  - **Si cancelas la contraseña,** Archivos vuelve a donde estabas, sin decir nada.
  - **Los textos de la ventana** para las acciones que no vienen de nuestras apps (por ejemplo, otra app que pide permisos) usan el texto del sistema, tal cual. Para las conocidas (Ajustes, Tienda, actualizaciones) dev escribió frases como "Ajustes quiere cambiar la hora del sistema". Diseño puede revisarlas.
- **Color de énfasis con 6 mezclas (2026-12-13):**
  - **Venus y el amarillo de los sensores:** el ajuste "Color de los sensores en uso" todavía no existe, así que hoy no hay amarillo que choque con Venus (los sensores van en Melon, y con Mars en Lily). La regla de Venus se construye junto con el panel de Privacidad.
  - **Los dibujos del panel de Archivos** (candado y carpeta punteada) ahora son los del kit de carpetas, uno por mezcla, en vez de pintarlos con el degradado de la interfaz. El prohibido es uno solo, en gris.
- **Tamaño Normal y Compacto (parche de proporciones, 2026-12-16), lo que dev hizo distinto:**
  - **Medidas de la Barra:** la ficha de proporciones (del 13 de noviembre) dice fichas de 48 y 40, y reservar 90 y 76 para las ventanas. La ficha de la Barra (más nueva) dice fichas de 46 y 38, y reservar 90 y 72. Se dejó lo de la ficha de la Barra, que es lo que ya se probó.
  - **La Barra sigue con extremos redondos** en los dos tamaños (la ficha de proporciones habla de radio 22 y 18).
  - **Las ventanas también se achican en Compacto:** la barra de arriba de las ventanas pasa de 48 a 40, como dice la ficha de la cabecera. La ficha de proporciones dice que Ajustes no cambia con el tamaño; diseño decide si el tamaño de las ventanas va aparte.
  - **Cuándo se sugiere Compacto:** la ficha de proporciones dice "alto de 800 o menos" y la de Bienvenida v2.1 "ancho menor a 1440". Se seguirá la de Bienvenida.
  - **La vista previa** (pasar el ratón por Normal o Compacto) espera un instante antes de cambiar la Barra, para que pasar de largo no la haga saltar. El cambio tarda cerca de un segundo.
- **Fondos de pantalla v2 (2026-12-16), lo que dev hizo distinto o dejó para después:**
  - **Predeterminado provisional: Borealis** (pedido de Andrés, porque Cortinas aún no tiene paquete). También se usa en la pantalla de bloqueo y en el inicio de sesión, para que las tres se vean iguales.
  - **Las 24 de mezclas y las 6 con logo vienen en JPG** en el paquete (la ficha dice PNG). Se instalaron tal cual, sin convertir ni recomprimir. Solo Borealis y Borealis · Aurora son PNG.
  - **El viejo fondo «Aurora»** (el del launcher) sigue instalado, pero no sale en la lista de Ajustes.
  - **Cómo se ve la lista en Ajustes:** ahora sigue la § 7.1 de la ficha de Ajustes (subpanel con miniaturas, 2026-12-16).
  - **Quien ya tenía otro fondo** (como la VM de prueba) no cambia solo: el predeterminado es para cuentas nuevas. Se elige en Ajustes.
- **Subpanel de fondos (Ajustes § 7.1, 2026-12-16):**
  - Son **32 fondos**, no 33: falta Cortinas, que aún no tiene paquete.
  - **El fundido de 300 ms del fondo** lo hace el escritorio de Plasma con su propia transición. No se ajustó a 300 exactos.
  - **"Fondo de bloqueo"** (la lista con "Igual al escritorio") todavía no está: la pantalla de bloqueo usa siempre el fondo predeterminado. Llega con su parche.
  - Con el teclado, "Abajo" en la última fila y "Derecha" en la última miniatura no hacen nada.
  - **Pedido de Andrés: 4 columnas que llenan el ancho.** Las tarjetas ya no miden 200 fijos: se reparten el ancho del panel en 4 columnas (3 si el panel es muy angosto), con la imagen en 16:9. La ficha dice 200 de ancho.
  - **Pedido de Andrés: barra de desplazamiento en el panel de Ajustes**, para que se entienda que hay más abajo. Se usó la misma de Archivos (delgada, blanco 22 %, más clara al pasar el ratón), en el margen derecho del panel. Solo aparece cuando el contenido no cabe. La ficha de Ajustes no pide barra (en la columna usa un degradado); diseño puede definir cómo se ve.
- **Fondo con tu imagen (os-fondo-propio, 2026-12-16), lo que dev hizo distinto o dejó para después:**
  - **Vista rápida no tiene menú "…"** todavía, así que "Usar como fondo del escritorio" está solo en el clic derecho de Archivos. Se suma cuando Vista rápida tenga ese menú.
  - **El selector de archivos** es el del sistema (el de Plasma), porque Archivos todavía no sirve como selector para otras apps.
  - **"Quitar de la lista"** es una etiqueta pequeña que sale debajo de la "×" al pasar el ratón, con el estilo de las etiquetas de Ajustes.
  - **El nombre de tus imágenes** en la cuadrícula es el nombre del archivo, sin la extensión, con "Tuya" debajo.
  - **Fondo de bloqueo "Igual al escritorio"** llega con el parche del fondo de bloqueo. Hoy la pantalla de bloqueo usa siempre Borealis.
- **Bienvenida v2.1, parte 3a: ensayo con todas las pantallas (2026-12-16), lo que dev hizo distinto o dejó para después:**
  - **Es un ensayo:** se recorre entera, pero no cambia nada del PC. No crea la cuenta, no conecta el Wi‑Fi y no cambia el idioma, la hora, el fondo ni el tamaño. Arriba salen pastillas para saltar a cualquier pantalla y "Cerrar ensayo". Eso solo existe en el ensayo.
  - **Paso 1 · Accesibilidad:** Texto grande, Texto en negrita, Alto contraste y Reducir movimiento cambian la Bienvenida al instante. El lector de pantalla y el teclado en pantalla por ahora solo se ven encendidos o apagados; empiezan a funcionar en la parte siguiente. Texto grande agranda las letras un 15 %.
  - **Paso 2 · Idioma:** como en el prototipo, solo el español, el portugués y el inglés cambian los textos. Los demás idiomas llegan con las traducciones del sistema. La lista trae 52 ciudades por ahora.
  - **Paso 4 · Redes:** en el ensayo son tres redes de muestra. Si tocas "Siguiente" sin elegir una, sale en Melon "Elige una red o sigue sin conexión." (la ficha no dice qué pasa en ese caso).
  - **Paso 5:** la frase del disco cifrado sale solo si el disco de verdad está cifrado (en la VM no sale).
  - **Paso 7:** son 6 fondos, no 7, porque falta el paquete de Cortinas. El primero es Borealis, el predeterminado provisional.
  - **Sin nombre en el paso 3,** Aura dice «Buenos días», sin nombre.
  - **Todo listo › "Empezar"** cierra el ensayo. El escritorio con el saludo de Aura llega cuando la Bienvenida corra de verdad.
  - **Pedidos de Andrés al probar el ensayo (2026-12-17):**
    - **Conoce 4 sin números:** dice "Actualizaste a la nueva versión", "Volviendo a tu versión anterior…" y "Volviste a tu versión anterior" (la ficha usaba 0.7 y 0.6).
    - **Apoya:** las tres tarjetas tienen el mismo alto y el texto va en dos líneas ("Tú decides si apoyar / y cuánto.", "Borealis es igual / para todos.", "Tiempo y mejoras / para Borealis.").
    - **Fondos y miniaturas cambian con fundido** (400 ms el fondo, 320 ms las miniaturas).
    - **Preparando y Todo listo:** el fondo va con la capa oscura del prototipo (Night al 60 %; la ficha dice 55 %) y más desenfocado. Título: "¡<nombre>, todo listo!" (o "¡Todo listo!" sin nombre).
    - **Pendiente para diseño, paso 8 (Normal o Compacto):** elegir muestra el cambio solo en las miniaturas. El tamaño cambia la Barra, Aura y las barras de arriba de las ventanas; los botones y el contenido de las apps quedan igual. Mientras la Bienvenida ocupa toda la pantalla no se ven la Barra ni Aura de verdad, así que no se puede mostrar el cambio "en vivo".

## Tu fondo en todas partes (2026-12-17)
- La pantalla de carga al entrar, la de bloqueo y la de cerrar sesión o apagar ahora usan el fondo que elegiste en Ajustes (o tu imagen). Antes salía el fondo viejo "Aurora" o siempre Borealis.
- Si tu fondo no se encuentra (por ejemplo, borraste la imagen), sale el predeterminado de Borealis.
- **Para diseño:** la pantalla donde eliges usuario y escribes la contraseña sale antes de entrar a una cuenta, así que no sabe qué fondo elegiste y muestra el predeterminado. Si el equipo tiene varias personas, cada una tiene su fondo. ¿Está bien así?
- Si tu imagen está en modo "Completa", estas pantallas la muestran llenando toda la pantalla (recortada).

## Bienvenida, parte 3b: lo que eliges se aplica (2026-12-17)
- Al pasar por Preparando se ponen de verdad el fondo, el tamaño (Barra, Aura y ventanas), el texto en negrita y reducir movimiento. Preparando espera en 90 % si algo tarda.
- **Texto grande, alto contraste, lector de pantalla y teclado en pantalla:** la Bienvenida guarda lo que elegiste, pero el sistema todavía no tiene esos ajustes. Se usarán cuando lleguen con su ficha.
- **La ciudad** queda guardada para el clima de Aura (cuando exista).
- "Empezar" cierra la Bienvenida y Aura saluda.
- **Ajustes › Sistema** se abre por primera vez solo con "Repetir la bienvenida". Al repetirla salen 6 · Privacidad, 7 · Fondo, 8 · Tamaño, Conoce, Apoya y Todo listo, con tu nombre, tu fondo y tu tamaño de ahora. Si tienes una imagen tuya de fondo y no tocas el paso 7, se queda tu imagen.
- **Para diseño:** al repetirla, arriba siguen los 8 puntos (empieza en el 6). ¿Mostramos solo 3 puntos?

## Bienvenida, parte 3c, primera entrega: el primer arranque (2026-12-17)
- Se usa la pieza de primer arranque que ya trae KDE (una sesión especial con un usuario temporal), pero se abre la Bienvenida de Borealis en vez del asistente de KDE.
- **Diferencia con la ficha:** al terminar el paso 5 no se entra sola a la cuenta. KDE dejó apagado ese salto porque daba fallas con el Wi‑Fi y con las claves guardadas. Por ahora sale una pantalla nueva, sin ventana como Preparando: "Creando tu cuenta…" y luego "Tu cuenta está lista. Entra con tu contraseña para seguir." (o "con tu PIN"). Después aparece el inicio de sesión una vez y, al entrar, la Bienvenida sigue en el paso 6. Entrar sola queda para la segunda entrega.
- Si no se pudo crear la cuenta: "No pudimos crear tu cuenta." · "Inténtalo de nuevo. Si vuelve a pasar, reinicia el equipo." y el botón "Intentar de nuevo". **Textos para revisar en diseño.**
- Paso 4 de verdad: muestra las 4 redes con mejor señal; si hay cable, la fila "Conectado por cable" ya conectada. Mientras busca: "Buscando redes…"; si no hay ninguna: "No encontramos redes Wi‑Fi. Puedes seguir sin conexión." **Textos para revisar en diseño.**
- El avatar del paso 3 pasa a ser la foto de la cuenta.
- ✅ **Prueba 2026-12-18 (VM nueva sin cuenta, versión 177):** primer arranque completo. Bienvenida del paso 1 al 5, "Tu cuenta está lista", inicio de sesión con la contraseña nueva, la Bienvenida sigue sola en el paso 6 y "Empezar" hace saludar a Aura con el nombre. Andrés encontró **un cambio de flujo** (no de pantallas): lo lleva a diseño y lo trae.
- Arreglado antes de esta prueba: la pantalla de crear la cuenta se abría como Conoce y no creaba la cuenta.
- Pendiente: se alcanza a ver un momento el escritorio vacío de la sesión especial ("agregar widgets") antes de que salga la Bienvenida. Se pidió que la Bienvenida arranque antes; si sigue viéndose, se tapa en la segunda entrega.
- Pendiente: al prender salen líneas de texto en los discos armados en GitHub (USB y VM nueva). Se revisa con el instalador (Alfa 0.7).

## Bienvenida v3, entrega A: los 6 pasos (2026-12-19)
- La Bienvenida termina en el paso 6, "¿Cómo lo ves mejor?". Después vienen Preparando, "Tu PC está listo" con el confeti e "Ir al escritorio".
- Fondo, tamaño de la Barra, recorrido, privacidad y Apoya ya no salen la primera vez: pasan a Conoce Borealis (entrega B). Mientras tanto, "Repetir la bienvenida" sigue mostrando el recorrido de antes.
- Mientras no exista "Tu Barra" en Conoce Borealis, la Barra queda en Compacto si la pantalla, ya con la escala elegida, mide menos de 1440 de ancho.
- **Diferencia con la ficha, paso 6:** cambiar la escala de verdad en el mismo paso 6 no se veía bien. La escala vale para todo el PC, y por medio segundo se veían detrás el escritorio y la Barra cambiando, o la ventana estirada al doble. Por eso, en el paso 6 solo la ventana de la Bienvenida crece o se encoge suavemente desde su centro, al tamaño exacto que va a tener. Preparando y "Tu PC está listo" también se ven a ese tamaño. La escala de verdad se aplica una sola vez, al tocar "Ir al escritorio": se desvanece el contenido, cambia la escala detrás del fondo desenfocado, el fondo se aclara (es el mismo del escritorio) y aparece el escritorio. Andrés pidió que no se note ningún corte: probarlo también en un equipo real.
- **Diferencia con la ficha:** siempre salen las tres opciones (decisión de Andrés, 2026-12-19). "Recomendada" es la que KDE calcula para la pantalla (por su tamaño y resolución). Si la persona ya tiene elegida una de las tres, esa viene marcada; si no, viene marcada "Recomendada". Cuando la Recomendada es 100 %, "Más espacio" baja a 75 %.
- En la máquina virtual la Recomendada siempre es 100 %: VirtualBox no dice cuánto mide la pantalla y, sin ese dato, KDE elige 100 %. En un equipo real sale la que corresponde.

## Conoce Borealis, entrega B: la app (2026-12-20)
- Conoce Borealis ya es una app propia, con su icono Constelación. Tiene la ventana con la pastilla, el lateral con el avance "n de 10", la barra de avance y los checks en tres grupos (PERSONALIZA · CONOCE · Apoya), los 10 pasos y "Todo listo, <nombre>" con los tres sellos. Está en Todas las apps.
- El avance y el último paso visto se guardan al instante. Al abrirla otra vez, sigue donde quedó.
- Tu fondo, Tu color, Tu Barra y Tu escritorio cambian de verdad el escritorio, detrás de la ventana. Tu color repinta también la app: el lateral, los checks, la barra de avance, los botones y los interruptores.
- **Tu fondo:** salen 6 fondos, no 7, porque **Cortinas** todavía no tiene paquete. El fundido al cambiar es el de Plasma. Si dura distinto de los 600 ms de la ficha, lo anoto al probarlo.
- **Diferencia con la ficha, Tu escritorio:** el escritorio ya no usa el cuadro de cristal con glifo, sino los iconos Orbit de 52 (Este PC y Mi carpeta, este último del color de la mezcla). La vista previa muestra esos, porque son los que se verán.
- Pendiente para la entrega C: el icono anclado en la Barra con el aro de avance, que se abra sola al llegar al escritorio, el aviso de Aura al cerrar a mitad, el recordatorio diario, desanclarse al terminar con el aviso "¡Ya conoces Borealis!" y que "Repetir la bienvenida" abra esta app.

## Conoce Borealis, entrega C: unida al sistema (2026-12-22)
- Al pulsar "Ir al escritorio" en la Bienvenida, Conoce Borealis se fija en la Barra con su aro en 0 y se abre sola a los 2,6 s.
- **Aro de avance:** un anillo alrededor del icono, en el color de la mezcla, que se llena paso a paso. Al pasar el ratón dice "Conoce Borealis · te faltan <n>". Desaparece al terminar.
- **Cerrar a mitad:** Aura dice "Guardamos tu avance · te faltan <n>. Sigue cuando quieras desde la Barra.". **Diferencia:** el aviso dura lo mismo que cualquier otro aviso de Aura, no los 6,5 s de la ficha. Lo mismo pasa con la despedida.
- **Al terminar:** se quita de la Barra y Aura dice "¡Ya conoces Borealis! La app queda en Todas las apps.". Pasa con "Empezar a usar Borealis" y también si se cierra con la ✕ estando en "Todo listo". Sale una sola vez.
- **Recordatorio:** al iniciar sesión, si no terminó, Aura avisa "Te faltan <n> pasos para conocer Borealis". Sale una vez al día y máximo 3 días, empezando el día siguiente a la Bienvenida. Clic en el aviso: se abre donde quedó. **Diferencia:** "Seguir" y "No recordar más" están en la tarjeta del aviso (clic en la línea de Aura), como los botones de cualquier aviso, no en la línea misma.
- **Repetir la bienvenida** (Ajustes › Sistema): abre Conoce Borealis desde el primer paso, con los checks borrados, y la vuelve a fijar en la Barra con su aro. El texto de debajo sigue diciendo "Vuelve a ver tu privacidad, tu fondo, el tamaño y el recorrido". ¿Lo cambiamos?
- **Prueba 2026-12-24 (0.5.20261223.182):** "Repetir la bienvenida" abre Conoce Borealis desde cero, queda en la Barra y el aro se llena ✅. El recordatorio al iniciar sesión llegó a la lista de Aura, pero Andrés no lo vio pasar en la línea.
- **Diferencia con la ficha:** donde no hay desenfoque, la ventana de Conoce Borealis va sólida y no al 94 %. Al 94 % se leían los textos de la ventana de atrás (visto por Andrés en la máquina virtual). Es la misma regla de Ajustes y Archivos.
- **Aviso al cerrar a mitad ✅ (2026-12-24), pero no cabe:** con una ventana maximizada, Aura está en la Barra y se lee "Conoce Borealis · Guardamos tu avance · te falta…". Se corta justo antes del número y de "Sigue cuando quieras desde la Barra". **Para diseño:** ¿un texto más corto, o sin el nombre de la app (ya sale su icono)? La despedida "¡Ya conoces Borealis! La app queda en Todas las apps." también es larga.
- **Entrega C cerrada (2026-12-25), probada por Andrés en la máquina virtual:** al terminar, Conoce Borealis sale de la Barra y Aura se despide ✅. Al salir de la Bienvenida queda en la Barra y se abre sola en "Tu fondo" con 0 de 10 ✅. Sin probar todavía: los botones "Seguir" y "No recordar más" del recordatorio, y el máximo de 3 días.
