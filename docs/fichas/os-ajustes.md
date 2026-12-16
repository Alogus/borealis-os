# Entrega a dev (Borealis OS): Ajustes · v3.1 (2026-12-03)

**Estado:** lista para dev. **Reemplaza a la v2 y a la v2.1.** Ficha limpia: dice solo cómo debe quedar, sin historial. Lo nuevo frente a lo que ya está construido va en § 0.
**Prototipo (manda sobre el texto, sobre todo en el contenido de cada panel):** `docs/prototipos/ajustes/prototipo.html` · https://claude.ai/artifact/F51UufArqxaFyDaTJp8L3U
**Decisiones:** `claude/os-decisiones-diseno.md` › "Ajustes · paneles", "Parte 5 · Ajustes v1" y "Ajustes v3 · marco normal".
**Medidas:** píxeles lógicos (lienzo 1280 × 720). Curvas: entrada `cubic-bezier(0.22,1,0.36,1)`, salida `cubic-bezier(0.4,0,0.2,1)`.
**Lenguaje:** "Ajustes", nunca "Configuración". "Mi perfil", "Cuentas", "Color de énfasis", "Wi-Fi" (con guion, siempre).

## 0.1 v3.1 · Cabecera Borealis (2026-12-03, aprobado por Andrés)
Ajustes pasa a la **cabecera Borealis** compartida (`os-cabecera-borealis.md`): icono + "Ajustes" a la izquierda, **"Busca un ajuste" centrada en la ventana** y la píldora a la derecha, en una sola franja de 48. **La búsqueda sale de la columna** y la columna vuelve a empezar con Mi perfil. Reemplaza lo de la v3 sobre la búsqueda en la columna (§ 0.2) y la barra de título de KWin (§ 0.3).

## 0.2 Qué cambiar en lo que ya está construido (v3) (captura de Andrés, 2026-11-29)
1. **No debe verse nada detrás de la ventana.** En la captura, arriba se lee la barra de Archivos ("Nueva pestaña", "Dividir vista", "Pegar", "Buscar"). Fondo: ver § 3. Es lo más urgente.
2. ~~La búsqueda sube a la columna~~ → **reemplazado por § 0.1**: la búsqueda va centrada en la cabecera Borealis.
3. ~~Barra de título de KWin~~ → **reemplazado por § 0.1**: cabecera Borealis de 56 con la píldora de 32 (Compacto 48 y 28).
4. **La inicial del avatar va en Montserrat 700**, no en Gloock.
5. **Subtítulo de Conexiones:** "Wi-Fi, Bluetooth y red" (no "Wifi").
6. **El panel empieza a la misma altura que Mi perfil.**
7. **Conexiones sin Wi-Fi o sin Bluetooth:** esas secciones no aparecen (§ 6).
8. **Fila Cable:** "Cable · Conectado", sin "Conexión cableada 1" (§ 6).

## 1. Qué es
App propia, en una **ventana normal de Borealis**: se mueve, se acomoda a media pantalla, se maximiza, se minimiza a la Barra y se cierra como cualquier ventana. Adentro: **columna** a la izquierda (búsqueda, Mi perfil y tarjetas) y **panel** a la derecha.

## 2. Cómo se abre
- Engrane del Centro rápido, Todas las apps, clic derecho en el escritorio › "Ajustes", o un resultado de búsqueda (abre en esa fila, enfocada, con un brillo del aro que se apaga en 1,2 s).
- La ventana **crece desde su icono de la Barra**. La Barra queda a la vista con Ajustes como app abierta. Aura sigue sus reglas: si la ventana tapa su lugar, se oculta arriba y baja a la Barra.
- **Tamaño al abrir:** 1152 × 608 en el lienzo de 1280 × 720, centrada en el espacio sobre la Barra. **Mínimo 960 × 560**; si la pantalla no da, abre maximizada. Recuerda tamaño y lugar.
- Abrir Ajustes con la ventana ya abierta la trae al frente (no abre otra).
- **Abre en Conexiones.**

## 3. La ventana
- **Marco de Borealis sin barra de título + cabecera Borealis** (`os-cabecera-borealis.md`), alto **48** (Compacto 40): **icono de Ajustes (22) + "Ajustes" en Montserrat 13/600** a la izquierda, **"Busca un ajuste"** al centro de la ventana y la **píldora de controles** a la derecha.
- **Fondo:** `rgba(23,21,25,0.92)` + desenfoque 14. **Maximizada: 97 %. Sin desenfoque disponible: 100 %.** Nunca se ve otra ventana ni el escritorio a través.
- Borde y sombra de ventana activa/inactiva como en `os-ventanas.md`. Maximizada: sin radio ni borde, hasta el borde de la Barra.

## 4. Columna
De arriba abajo, **ancho 300 siempre** (con 8 px de aire adentro para que el aro no se corte):

1. **Mi perfil**, 52 de alto, radio 18, sin fondo en reposo; avatar 36 con el aro degradado e **inicial en Montserrat 700**; nombre 15/600 y "Mi perfil" 12/500 debajo. Clic → panel Mi perfil.
2. A **12**: las **tarjetas**, 36 de alto, radio 14, 12 entre ellas; **icono 20 + título 15/600, sin subtítulo**:
   Conexiones · Apariencia · Escritorio y Barra · Pantalla y sonido · Energía · Dispositivos · Apps · Cuentas · Privacidad y seguridad · Accesibilidad · Sistema — línea fina — Apoya a Borealis.

- **Estados:** reposo sin fondo · ratón encima blanco 6 % + aro · **elegida: fondo de su color al 16 % e icono y título en su color (Lily, Peach, Melon alternados), sin aro** · foco de teclado: aro.
- **Si no cabe, la columna se desplaza** (rueda, panel táctil, teclado; la tarjeta con foco siempre a la vista). Sin barra de desplazamiento: un **degradado de 28** abajo (y arriba cuando ya se bajó). Las tarjetas nunca se encogen.

### Búsqueda: cómo funciona
- El campo está en la cabecera (`os-cabecera-borealis.md` § 3): placeholder **"Busca un ajuste"**, lupa Lily 18.
- Mientras se escribe, debajo del campo (a 8) sale la lista, del ancho del campo: radio 22, fondo `#2A2430`, hasta 6 resultados en píldoras de 44 con **nombre** 14/600 y **ruta** 12/500 ("Pantalla y sonido › Escala"). Sin tildes ni mayúsculas que importen.
- "Enter" o clic: abre esa tarjeta, lleva la fila a la vista, le da el foco y un brillo del aro que se apaga en 1,2 s. Flechas para moverse; "Esc" borra y luego sale del campo.
- Sin resultados: **"No encontramos «xyz». Prueba con otra palabra."**
- Solo busca ajustes (el mismo índice que usa Todas las apps para sus resultados de AJUSTES). Atajos: "Ctrl" + "F", o empezar a escribir con el foco en la columna.

## 5. Panel y distribución
- **Panel:** a la derecha de la columna, a **32**. Ancho hasta **880** (nunca menos de 320); alto según su contenido (mínimo 420, máximo hasta el margen de abajo; ahí se desplaza por dentro). Radio 22, fondo blanco 4 %, **sin borde ni sombra**.
- **Título** Montserrat 700, 24; debajo, el **subtítulo** de la tarjeta (14/500, blanco 70 %): "Wi-Fi, Bluetooth y red", "Brillo, volumen y pantallas"… Mi perfil: "Tu nombre, tu avatar y cómo entras".
- **Columna + 32 + panel = un solo bloque centrado** en la ventana:

| | Ventana de menos de 1400 | Ventana de 1400 o más |
|---|---|---|
| Margen mínimo a los lados y abajo | 24 | 32 |
| Aire entre la barra de título y el bloque | 16 | 32 |
| Panel | lo que queda, hasta 880 | 880 |

- **La parte de arriba del panel se alinea con la de Mi perfil.** El bloque empieza a 16 (ventana de menos de 1400) o 32 de la cabecera.

## 6. Reglas de contenido
1. **Lo que el equipo no tiene no ocupa espacio.** Si no hay Wi-Fi o Bluetooth, su sección no aparece. Al final del panel, una línea en 13/500, blanco 55 %: **"Este PC no tiene Wi-Fi ni Bluetooth. Si conectas un adaptador, aparecerá aquí."** (o solo el que falte: "Este PC no tiene Wi-Fi. Si…"). Si se conecta un adaptador, la sección aparece sola. Lo mismo en todo Ajustes: nunca una sección vacía ni un control que no hace nada.
2. **Brillo honesto.** Si el monitor no deja cambiar el brillo desde el PC: fila **"Brillo · Este monitor se ajusta desde sus propios botones"**, sin control.
3. **Nombres para personas.** Nunca el nombre técnico del sistema: **"Cable · Conectado"** (sin "Conexión cableada 1"); sonido: "Parlantes del PC", "Audífonos", "Monitor (HDMI)", "Micrófono del PC", "Micrófono de los audífonos". Si no hay un nombre claro, el tipo de aparato.
4. **Resolución:** solo las que el monitor soporta bien, con **"Recomendada"** en la nativa.
5. **Escala y Resolución piden confirmación:** franja arriba del panel (Melon 14 %, borde Melon 45 %, radio 20): **"¿Mantener este tamaño?"** (o "esta resolución") · "Si no eliges, vuelve a la anterior en 15 s." (cuenta atrás) · "Volver" · **"Mantener"** (con el foco). Sin respuesta, vuelve sola.
6. **Elegido no es foco** (regla de todo el sistema): lo elegido = fondo suave de su color + texto e icono en su color, sin aro. El aro es solo para ratón encima y foco de teclado.

## 7. Patrones del panel
- **Secciones:** título 15/700 en su color (Lily, Peach, Melon); separador de 1 px.
- **Filas:** alto 48, radio 24, relleno 0 20. Ratón encima o foco: fondo `#26212B` + aro.
- **Interruptor** 52 × 30. **Selector** (2–3 opciones): espacio del check reservado; al elegir solo cambian la selección y el check, nada se mueve. **Lista desplegable** con check y "Recomendada". **Deslizador** (brillo, volumen): con teclado, aro y "Izquierda"/"Derecha" de a 5.
- **Subpanel:** crece desde la fila; título Montserrat 700, 19, con "Volver"; "Esc" vuelve con el foco en la fila de origen. Elegir adentro tampoco recarga nada.
- Todo **se guarda al instante**. **Enfocar = ver** (pasar el ratón por un fondo lo muestra en el escritorio real, alrededor de la ventana).
- **Etiqueta emergente Borealis** donde haga falta (`os-barra.md` v2 § 5).

### 7.1 Subpaneles con miniaturas (Fondo del escritorio, Protector de pantalla, Borde de la pantalla) · 🆕 escrito el 2026-12-16
Así está en el prototipo; aquí queda escrito para no depender del código.
- **Entrar:** clic (o "Enter") en la fila → el subpanel crece desde la fila (escala .92 → 1 y fundido, 320 ms, curva de entrada). Título centrado **Montserrat 700, 19**, con "…" si no cabe; **"Volver"** a la izquierda. El foco de teclado va a la miniatura elegida.
- **Ayuda** arriba, 15/400 blanco 74 %: "Pasa el ratón para verlo detrás de Ajustes · clic para elegirlo" (en el protector: "Pasa el ratón para verlo en movimiento · clic para elegirlo"; en el borde: "Pasa el ratón para verlo · clic para aplicar").
- **Miniaturas:** tarjeta de 200 de ancho, radio 18, relleno 10, fondo blanco 6 %; imagen de 180 × 101 (16:9), radio 12; nombre debajo en 14/600 (y una línea pequeña en 11/400 si hace falta, como "Video"). Filas con 16 de separación; se acomodan solas al ancho del panel.
- **Elegida:** fondo de la tarjeta `#3C3448` + **check** en un círculo de 26 arriba a la derecha de la imagen (a 7 del borde), relleno con **el degradado de la mezcla de color elegida** (con Borealis, el de la marca) y check en Night. Aparece con escala .6 → 1 en 220 ms. Sin aro (elegido no es foco).
- **Ratón encima o foco de teclado:** el aro del sistema alrededor de la tarjeta.
- **Enfocar = ver:**
  - *Fondo del escritorio:* pasar el ratón (o enfocar con teclado) pone ese fondo **en el escritorio real**, alrededor de la ventana. **Al salir de la miniatura vuelve el fondo elegido.** Cambio de fondo con fundido de 300 ms.
  - *Protector de pantalla:* el video corre dentro de la miniatura mientras el ratón está encima; al salir se detiene y vuelve al inicio. Los protectores de imagen hacen un acercamiento lento (5 s).
  - *Borde de la pantalla:* la miniatura ya muestra dónde queda la Barra.
- **Elegir:** un clic (o "Enter"/"Espacio"). Se guarda al instante; solo se mueve el check, nada se recarga ni se reordena.
- **Teclado:** flechas en las 4 direcciones dentro de la cuadrícula; "Izquierda" en la primera miniatura no hace nada dentro de un subpanel; "Esc" o "Volver" regresan al panel **con el foco en la fila de origen**.
- **Imagen propia:** la primera tarjeta del subpanel de fondos es **"Tu imagen"**; todo su flujo está en `os-fondo-propio.md`.
- **Fondo de bloqueo** no usa miniaturas: es una **lista desplegable** con "Igual al escritorio" (predeterminado) y los nombres de los fondos.
- ⚠️ **El contenido del subpanel de fondos se rediseña** para los 33 fondos nuevos (escena + color). Hasta que llegue esa ficha, van los 33 en esta cuadrícula, en el orden de `os-fondos-pantalla.md` § 5, con esta misma interacción.

## 8. Paneles (contenido exacto en el prototipo)
| Tarjeta | Qué lleva |
|---|---|
| **Mi perfil** | Avatar grande (clic = galería de avatares + "Usar una foto propia") y nombre · ACCESO: Contraseña (subpanel), Entrar con PIN, Entrar sin contraseña (apagado) |
| **Conexiones** | Wi-Fi (interruptor; red conectada en tarjeta Lily "✓ Conectada · Señal excelente"; abiertas en Melon) · Bluetooth · Red (Cable, VPN). Subpanel "Conectarse" con contraseña. Sin hardware: § 6.1 |
| **Apariencia** | FONDOS: Fondo del escritorio (subpanel § 7.1; hoy los 33 de `os-fondos-pantalla.md`), Fondo de bloqueo, Protector de pantalla · SONIDOS: Sonido de inicio, Clics, Sonidos de avisos · COLOR: Color de énfasis (6 mezclas en menú flotante: `os-parche-color-enfasis.md` § 6) · EFECTOS: Desenfoque, Animaciones |
| **Escritorio y Barra** | BARRA: Tamaño (Normal · Compacto), Comportamiento, Borde de la pantalla, Posición de las apps · AURA: La hora se muestra en, Mostrar el clima, Saludo al desbloquear, Mostrar segundos · TODAS LAS APPS: Iconos y distribución · VENTANAS: Acomodar al arrastrar a los bordes, Espacios · ICONOS DEL ESCRITORIO: Papelera (encendido), Este PC, Mi carpeta · WIDGETS: Reloj, Clima, Ubicación del clima |
| **Pantalla y sonido** | PANTALLA: Brillo (primero), Resolución y Escala, Luz cálida, Varias pantallas · SONIDO: Volumen (primero), Salida, Entrada |
| **Cuentas** | PERSONAS EN ESTE PC: tú, Agregar una persona · INVITADO: Modo invitado |
| **Privacidad y seguridad** | "Lo que Borealis no hace" + "Lo que sí consulta: la hora exacta, las actualizaciones y el clima de tu ciudad (si la eliges)." · PERMISOS: Color de los sensores en uso, Buscar en tus archivos, Detectar redes que piden iniciar sesión (apagado) · BLOQUEO: Avisos en la pantalla de bloqueo · Más adelante |
| **Accesibilidad** | AVISOS: Tiempo de los avisos (4 · 6 · 10 s), Borde de la pantalla en avisos, También sobre videos y juegos · MOVIMIENTO: Reducir movimiento · Más adelante |
| **Sistema** | IDIOMA Y REGIÓN (con "Así se verá") · FECHA Y HORA · ACTUALIZACIONES: versión, Buscar actualizaciones, Actualizar solo (encendido), Volver a la versión anterior · BOREALIS: Acerca de (firma "Borealis \| OS", promesa "Tu computador, bajo una nueva luz.", versión y créditos), Repetir la bienvenida |
| **Apoya a Borealis** | Igual que el launcher: corazón que late, QR, GitHub Sponsors, 3 tarjetas |
| Energía, Dispositivos, Apps | "Esta sección llega en una próxima versión. Mientras tanto, puedes usar las herramientas avanzadas del sistema." + "Abrir herramientas avanzadas" |

## 9. Teclado y lector
- "Ctrl" + "F": búsqueda. Columna: "Arriba"/"Abajo" (enfocar ya muestra el panel); "Derecha" o "Enter" entra al panel; "Izquierda" o "Esc" vuelve. "Esc" no cierra la ventana: se cierra con su botón o "Alt" + "F4".
- Panel: flechas entre filas; selectores con "Izquierda"/"Derecha"; "Enter" abre subpanel o lista.
- Lector: "Ajustes. <Tarjeta>, <n> de 12." Filas: "<nombre>, <valor>, interruptor/selector/lista".

## 10. Lite (LXQt)
La misma app con el marco de Lite. Sin desenfoque (fondo al 100 %); cambios con fundido de 120 ms. Sin filas de Efectos ni borde de pantalla.

## 11. Cómo se construye
- Qt 6 / QML, la misma en Plasma y LXQt. Servicios: NetworkManager, BlueZ, PipeWire/WirePlumber, libkscreen, UPower/logind, AccountsService, localed/timedated, rpm-ostree/bootc.
- **Cabecera:** la pieza compartida `os-cabecera-borealis.md` (la misma de Archivos). Ajustes solo llena izquierda (icono + nombre) y centro (búsqueda).
- Detectar hardware para § 6.1: NetworkManager (dispositivos Wi-Fi) y BlueZ (adaptadores); escuchar cuando se conecta uno.

## Para validar
- Captura maximizada a 125 %: nada se ve detrás; barra de título de 44.
- Recorrer todo solo con teclado y solo con ratón; "Ctrl" + "F" con la columna desplazada.
- PC sin Wi-Fi ni Bluetooth: solo Red + la línea al final.
- Elegir opciones: nada se mueve, solo el check.
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
