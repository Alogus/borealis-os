# Entrega a dev (Borealis OS): Ajustes · v2 (2026-11-21)

**Estado:** lista para dev. **Reemplaza a la v1 del 2026-11-11** (cambió la arquitectura).
**Prototipo (manda sobre el texto, sobre todo en el contenido de cada panel):** `docs/prototipos/ajustes/prototipo.html` · https://claude.ai/artifact/F51UufArqxaFyDaTJp8L3U
**Decisiones:** `claude/os-decisiones-diseno.md` › "Ajustes · paneles" y "Parte 5 · Ajustes v1".
**🆕 Marca (2026-11-22):** Glaciar → **Neptune** y Brasa → **Nova** (nombres de color y de fondo); **Acerca de** lleva la firma nueva (ver § 5 y `claude/entregas/os-parche-marca.md`).
**Medidas:** píxeles lógicos (lienzo 1280 × 720). Curvas: entrada `cubic-bezier(0.22,1,0.36,1)`, salida `cubic-bezier(0.4,0,0.2,1)`.

## ⚠️ Lenguaje
- **"Ajustes"**, nunca "Configuración". "Mi perfil", "Cuentas", "Color de énfasis".

## 1. Qué es
App **propia**, a pantalla completa con la **transición Enfoque** (como el launcher): columna de tarjetas a la izquierda + panel a la derecha. "Esc" vuelve; desde la columna, cierra.

## 2. Cómo se abre
- Engrane del Centro rápido, Todas las apps, clic derecho en el escritorio › "Ajustes", o un resultado de búsqueda (abre en esa fila, enfocada, con un brillo del aro que se apaga en 1,2 s).
- **Enfoque:** el escritorio se desenfoca (14), escala a 1.04 y se oscurece (`rgba(23,21,25,0.74)`) en 380 ms. **La Barra y Aura se ocultan** mientras Ajustes está al frente; privacidad y urgentes salen igual por encima.
- En pantallas más grandes, columna y panel quedan centrados.

## 3. Estructura
- **Arriba a la izquierda:** título **"Ajustes"** (Gloock 44) y a su lado **tu avatar + nombre** (pastilla 44 de alto). Clic → panel **Mi perfil**.
- **Columna** (x 64, y 100, ancho 380): tarjetas de **36 de alto, radio 14, 12 px entre ellas** (así el aro de una no se monta sobre la vecina). Icono 20 + título 15/600 + subtítulo 12/500 (blanco 74 %, con "…").
  1. Conexiones · 2. Apariencia · 3. Escritorio y Barra · 4. Pantalla y sonido · 5. Energía · 6. Dispositivos · 7. Apps · 8. **Cuentas** · 9. Privacidad y seguridad · 10. Accesibilidad · 11. Sistema — línea fina — 12. Apoya a Borealis.
- **Abre en la primera tarjeta** (Conexiones).
- **Color de la columna (opción 3):** todo en blanco; **la tarjeta en foco lleva icono y título en su color** (Lily, Peach o Melon, alternados) + el aro del sistema.
- **Panel** (x 480, y 28, 736 × 664, radio 28, fondo `rgba(23,21,25,0.9)`, borde 1 px blanco 14 %, sombra de panel): título Gloock 30 + pastilla **"Esc" · Cerrar**.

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
- Columna: "Arriba"/"Abajo" (enfocar ya muestra el panel); "Derecha" o "Enter" entra al panel; "Izquierda" o "Esc" vuelve; "Esc" en la columna cierra Ajustes.
- Panel: flechas entre filas; selectores con "Izquierda"/"Derecha"; "Enter" abre subpanel o lista.
- Lector: "Ajustes. <Tarjeta>, <n> de 12." Filas: "<nombre>, <valor>, interruptor/selector/lista".
- **Búsqueda:** cada fila debe poder encontrarse desde Todas las apps con su ruta ("Apariencia › Color de énfasis"): módulo de búsqueda propio (ver `os-todas-las-apps.md` v2 § 10).

## 8. Lite (LXQt)
- La misma app. Sin desenfoque (velo 94 %); cambios con fundido de 120 ms. Sin filas de Efectos ni borde de pantalla.

## 9. Cómo se construye (para dev)
- **App propia en Qt 6 / QML**, la misma en Plasma y LXQt. Servicios por debajo: NetworkManager, BlueZ, PipeWire/WirePlumber, libkscreen, UPower/logind, AccountsService, localed/timedated, rpm-ostree/bootc (actualizaciones y volver atrás).
- Los ajustes de la Barra, Aura y ventanas se escriben en la configuración que ya leen esas piezas.
- **Entregas sugeridas:** (1) estructura, patrones, Conexiones, Pantalla y sonido · (2) Apariencia, Escritorio y Barra · (3) Mi perfil, Cuentas, Privacidad, Accesibilidad · (4) Sistema y Apoya.
- **Puntos a probar y traer a diseño:** enfocar = ver en vivo detrás de Ajustes; volver a la versión anterior desde la interfaz; crear otra cuenta y el modo invitado.

## Para validar
- Recorrer todo solo con teclado y solo con ratón.
- Elegir opciones: nada se mueve ni se recarga, solo el check.
- Cambiar Tamaño, Borde y Posición y ver la Barra cambiar.
- Formato de hora y región: Aura cambia.
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
