# Entrega a dev (Borealis OS): Ajustes · v2.1 (2026-11-29)

**Estado:** lista para dev. **Reemplaza a la v2 del 2026-11-21.** 🆕 **v2.1 (pedido de Andrés, 2026-11-29): Ajustes deja de ser pantalla completa y pasa a ser una ventana de Borealis**, con la Barra a la vista y la píldora de controles. El panel ya no lleva sombra. Lo que cambió está marcado con 🆕; el contenido de los paneles no cambia.
**Prototipo (manda sobre el texto, sobre todo en el contenido de cada panel):** `docs/prototipos/ajustes/prototipo.html` · https://claude.ai/artifact/F51UufArqxaFyDaTJp8L3U
**Decisiones:** `claude/os-decisiones-diseno.md` › "Ajustes · paneles" y "Parte 5 · Ajustes v1".
**🆕 Marca (2026-11-22):** Glaciar → **Neptune** y Brasa → **Nova** (nombres de color y de fondo); **Acerca de** lleva la firma nueva (ver § 5 y `claude/entregas/os-parche-marca.md`).
**Medidas:** píxeles lógicos (lienzo 1280 × 720). Curvas: entrada `cubic-bezier(0.22,1,0.36,1)`, salida `cubic-bezier(0.4,0,0.2,1)`.

## ⚠️ Lenguaje
- **"Ajustes"**, nunca "Configuración". "Mi perfil", "Cuentas", "Color de énfasis".

## 1. Qué es
App **propia**. 🆕 **Es una ventana más**, con el marco de Borealis (`os-ventanas.md`): se mueve, se acomoda a media pantalla, se maximiza, se minimiza a la Barra y se cierra como cualquier ventana. Adentro: columna de tarjetas a la izquierda y panel a la derecha.

## 2. Cómo se abre
- Engrane del Centro rápido, Todas las apps, clic derecho en el escritorio › "Ajustes", o un resultado de búsqueda (abre en esa fila, enfocada, con un brillo del aro que se apaga en 1,2 s).
- 🆕 **Sin Enfoque:** la ventana **crece desde su icono de la Barra** (como toda app). **La Barra queda a la vista** y Ajustes aparece en ella como app abierta. **Aura** sigue sus reglas: si la ventana tapa su lugar, baja a la Barra.
- 🆕 **Tamaño al abrir:** 1152 × 608 en el lienzo de 1280 × 720 (90 % del ancho libre), centrada en el espacio sobre la Barra. **Mínimo 960 × 560**: si la pantalla no da para eso, abre maximizada. Recuerda su tamaño y lugar.
- Abrir Ajustes con la ventana ya abierta la trae al frente (no abre otra).

## 3. Estructura
- 🆕 **La ventana:** radio 16; fondo `rgba(23,21,25,0.92)` + desenfoque 14; borde 1 px blanco 20 % (activa) y sombra de ventana activa (`os-ventanas.md` § 2). Maximizada: sin radio ni borde, hasta el borde de la Barra.
- 🆕 **Cabecera integrada** (alto 64; **es la barra de título**, no hay otra encima): de izquierda a derecha, a 24 del borde:
  - Título **"Ajustes"** en **Gloock 34**.
  - **Tu avatar + nombre** (pastilla 44). Clic → panel **Mi perfil**.
  - Espacio libre: **se arrastra para mover la ventana**; doble clic maximiza o restaura.
  - **Píldora de controles** (a 12 del borde derecho): Minimizar · Maximizar/Restaurar · Cerrar, **igual que el marco** (`os-ventanas.md` § 2), con el hover nuevo: **fondo blanco 24 % e icono en blanco pleno** (en reposo, 80 %); presionado, blanco 32 %; Cerrar en Nova con el icono en Night. Cada botón con su **etiqueta emergente Borealis**, debajo del botón.
- **Columna** (🆕 x 24, y 72, ancho 340; con 8 px de aire adentro para que el aro no se corte): tarjetas de **36 de alto, radio 14, 12 px entre ellas** (así el aro de una no se monta sobre la vecina). Icono 20 + título 15/600 + subtítulo 12/500 (blanco 74 %, con "…").
  1. Conexiones · 2. Apariencia · 3. Escritorio y Barra · 4. Pantalla y sonido · 5. Energía · 6. Dispositivos · 7. Apps · 8. **Cuentas** · 9. Privacidad y seguridad · 10. Accesibilidad · 11. Sistema — línea fina — 12. Apoya a Borealis.
  - 🆕 **La columna se desplaza cuando no cabe** (ventana baja o pantalla pequeña): con la rueda, el panel táctil o el teclado (la tarjeta con el foco siempre queda a la vista, con un desplazamiento suave). Sin barra de desplazamiento visible: un **degradado de 28 px** abajo (y arriba, cuando ya se bajó) avisa que hay más. Las tarjetas nunca se encogen.
- **Abre en la primera tarjeta** (Conexiones).
- **Color de la columna (opción 3):** todo en blanco; **la tarjeta en foco lleva icono y título en su color** (Lily, Peach o Melon, alternados) + el aro del sistema.
- 🆕 **Panel** (x 388, y 64, el resto del ancho y alto con 16 de margen; 748 × 528 en el tamaño de apertura): radio 22, fondo **blanco 4 %**, borde 1 px **blanco 8 %**, **sin sombra** (ya está dentro de la ventana; la sombra pesada era de cuando flotaba sobre el escritorio). Título Gloock 30. **Sin la pastilla "Esc" · Cerrar**: cerrar es el botón de la ventana.

## 4. Patrones del panel
- **Secciones:** título 15/700 en su color (Lily, Peach, Melon); separador de 1 px.
- **Filas:** alto 48, radio 24 (píldora), relleno 0 20. Ratón encima o foco: fondo `#26212B` + aro del sistema (**igual con ratón y teclado**).
- **Interruptor** 52 × 30. **Selector** (2–3 opciones): **el espacio del check está reservado**, así al elegir **solo cambian la selección y el check: nada se mueve ni se recarga**. **Lista desplegable** (resolución, escala, salida, entrada, idioma, región, teclado, zona horaria…): menú con check en la elegida y "Recomendada" donde aplique. **Deslizador** (brillo, volumen): con ratón sin aro; con teclado, aro y "Izquierda"/"Derecha" de a 5.
- **Subpanel:** crece desde la fila; título 24 centrado con "…" y "Volver"; "Esc" vuelve con el foco en la fila de donde salió. **Elegir dentro de un subpanel tampoco recarga nada:** solo aparece el check (círculo completo, dentro de la miniatura).
- Todo **se guarda al instante**. **Enfocar = ver** (pasar el ratón por un fondo lo muestra detrás de Ajustes; por un borde de Barra, la Barra así).
- **Etiqueta emergente Borealis** en lo que la necesite (ver `os-barra.md` v2 § 5).

## 5. Paneles de la v1 (contenido exacto en el prototipo)
| Tarjeta | Qué lleva |
|---|---|
| **Mi perfil** (desde el avatar) | Avatar grande (clic = galería de avatares del launcher + "Usar una foto propia") y nombre · ACCESO: Contraseña (subpanel), Entrar con PIN, Entrar sin contraseña (apagado) |
| **Conexiones** | Wi‑Fi (fila con interruptor; red conectada en tarjeta Lily "✓ Conectada · Señal excelente"; abiertas en Melon) · Bluetooth · Red (Cable, VPN). Subpanel "Conectarse" con contraseña |
| **Apariencia** | FONDOS: Fondo del escritorio (subpanel: los 5 del launcher + Neptune, Nova, Noche), Fondo de bloqueo, Protector de pantalla (subpanel; los 2 primeros son video; "Empieza después de") · SONIDOS: Sonido de inicio, Clics (Aurora, Cometa, Marte, Púlsar, Polaris, Sin sonido), Sonidos de avisos · **COLOR: Color de énfasis** (Lily · Peach · Melon · Neptune · Aurora verde; pinta carpetas, lo elegido y los checks; el aro de foco siempre es el degradado) · EFECTOS: Desenfoque, Animaciones |
| **Escritorio y Barra** | BARRA: **Tamaño** (Normal · Compacto, primero), Comportamiento, Borde de la pantalla (subpanel con miniaturas), Posición de las apps · AURA: La hora se muestra en, Mostrar el clima, Saludo al desbloquear, Mostrar segundos · TODAS LAS APPS: Iconos y distribución · VENTANAS: Acomodar al arrastrar a los bordes, Espacios · **ICONOS DEL ESCRITORIO: Papelera (encendido), Este PC, Mi carpeta** · WIDGETS: Reloj, Clima, Ubicación del clima. *Sin fila "Apps fijadas".* |
| **Pantalla y sonido** | PANTALLA: **Brillo (primero)**, Resolución y Escala (desplegables), Luz cálida (subpanel), Varias pantallas (subpanel) · SONIDO: **Volumen (primero)**, Salida, Entrada |
| **Cuentas** 🆕 | PERSONAS EN ESTE PC: tú, Agregar una persona · INVITADO: Modo invitado |
| **Privacidad y seguridad** | Tarjeta "Lo que Borealis no hace" · PERMISOS: Color de los sensores en uso (subpanel con su texto), Buscar en tus archivos · **BLOQUEO: Avisos en la pantalla de bloqueo** (Solo cuántos · Con contenido · Ninguno) · Más adelante + "Abrir herramientas avanzadas" |
| **Accesibilidad** | AVISOS: Tiempo de los avisos (Corto 4 s · Normal 6 s · Largo 10 s), Borde de la pantalla en avisos, **"También sobre videos y juegos"** · MOVIMIENTO: Reducir movimiento · Más adelante |
| **Sistema** | IDIOMA Y REGIÓN: Idioma, Región, **Formato de hora (24 h · 12 h)**, Formato de fecha, La semana empieza el, Temperatura (°C · °F), Distribución del teclado + vista previa "Así se verá" · FECHA Y HORA: automáticas, Zona horaria · ACTUALIZACIONES: versión, "Buscar actualizaciones", **Actualizar solo (encendido)**, Volver a la versión anterior (subpanel) · BOREALIS: Acerca de (🆕 **firma horizontal "Borealis | OS"** con el isotipo animado, la promesa **"Tu computador, bajo una nueva luz."**, la versión y los créditos de cine; la rueda los acelera), Repetir la bienvenida |
| **Apoya a Borealis** | Igual que el launcher: corazón que late, QR con aro que gira, corazones que suben, GITHUB SPONSORS + enlace (clic abre el navegador), 3 tarjetas |
| Energía, Dispositivos, Apps | **"Esta sección llega en una próxima versión. Mientras tanto, puedes usar las herramientas avanzadas del sistema."** + "Abrir herramientas avanzadas" (Ajustes de KDE; en Lite, los de LXQt) |

## 6. Respuestas a las notas de dev
- **Actualizar solo:** encendido por defecto (descarga en segundo plano, se aplica al reiniciar).
- **Prueba de conexión (redes de hotel):** queda apagada en la alfa. Privacidad suma una fila **"Detectar redes que piden iniciar sesión"** (apagada; texto: "Para hacerlo, Borealis consulta un servidor cada pocos minutos.").
- **Hora por internet:** en "Lo que Borealis no hace" se agrega debajo una línea **"Lo que sí consulta: la hora exacta, las actualizaciones y el clima de tu ciudad (si la eliges)."**
- **Formato de hora:** según la región (Colombia: 12 h); este panel lo cambia.

## 7. Teclado y lector
- Columna: "Arriba"/"Abajo" (enfocar ya muestra el panel); "Derecha" o "Enter" entra al panel; "Izquierda" o "Esc" vuelve. 🆕 **"Esc" en la columna ya no cierra** (es una ventana): se cierra con su botón o "Alt" + "F4".
- Panel: flechas entre filas; selectores con "Izquierda"/"Derecha"; "Enter" abre subpanel o lista.
- Lector: "Ajustes. <Tarjeta>, <n> de 12." Filas: "<nombre>, <valor>, interruptor/selector/lista".
- **Búsqueda:** cada fila debe poder encontrarse desde Todas las apps con su ruta ("Apariencia › Color de énfasis"): módulo de búsqueda propio (ver `os-todas-las-apps.md` v2 § 10).

## 8. Lite (LXQt)
- La misma app, en ventana con el marco de Lite. Sin desenfoque (fondo de la ventana al 97 %); cambios con fundido de 120 ms. Sin filas de Efectos ni borde de pantalla.

## 9. Cómo se construye (para dev)
- **App propia en Qt 6 / QML**, la misma en Plasma y LXQt. Servicios por debajo: NetworkManager, BlueZ, PipeWire/WirePlumber, libkscreen, UPower/logind, AccountsService, localed/timedated, rpm-ostree/bootc (actualizaciones y volver atrás).
- Los ajustes de la Barra, Aura y ventanas se escriben en la configuración que ya leen esas piezas.
- **Entregas sugeridas:** (1) estructura, patrones, Conexiones, Pantalla y sonido · (2) Apariencia, Escritorio y Barra · (3) Mi perfil, Cuentas, Privacidad, Accesibilidad · (4) Sistema y Apoya.
- 🆕 **Ventana:** usa la decoración de KWin de Borealis con la barra de título oculta para esta app, y la cabecera propia hace de barra de título (mover con `startSystemMove`, estirar por los bordes, doble clic = maximizar). Si eso no se logra limpio, plan B: la barra de título normal de 44 con "Ajustes" en Gloock 18 y la cabecera de adentro sin la píldora; traer captura a diseño antes de elegir el plan B.
- **Enfocar = ver:** pasar el ratón por un fondo lo pone en el escritorio de verdad; se ve alrededor de la ventana y al minimizarla.
- **Puntos a probar y traer a diseño:** enfocar = ver con los fondos; volver a la versión anterior desde la interfaz; crear otra cuenta y el modo invitado.

## Para validar
- Recorrer todo solo con teclado y solo con ratón.
- Elegir opciones: nada se mueve ni se recarga, solo el check.
- Cambiar Tamaño, Borde y Posición y ver la Barra cambiar.
- Formato de hora y región: Aura cambia.
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
