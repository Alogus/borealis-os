# Entrega a dev (Borealis OS): Ajustes (decidido 2026-11-11)

**Estado:** lista para dev. Ficha 4 de 5 del escritorio de Borealis OS.
**Diseño de referencia:** lienzo "Borealis OS · Pantallas clave" (https://claude.ai/artifact/WG5R1eLFXLxQhptQZn5wWr), página **"Alta fidelidad"**, frame **3 · Ajustes › Escritorio y Barra**. Estructura en "Baja fidelidad", frame 3.
**Decisiones:** `os-decisiones-diseno.md` (D6, D11, Aura) y `os-arquitectura-informacion.md` § 3 (árbol completo).
**Hereda del launcher:** columna + panel, Mi perfil primero, Apoya a Borealis al final, secciones de color, subpanel que crece desde su origen, enfocar = ver, créditos de cine.
**Medidas:** lienzo 1280 × 720 en píxeles lógicos (escala 1). Curvas: entrada `cubic-bezier(0.22, 1, 0.36, 1)`, salida `cubic-bezier(0.4, 0, 0.2, 1)`.

## ⚠️ Lenguaje
- **"Ajustes"**, nunca "Configuración" ni "Preferencias del sistema".
- Las filas invitan. Valores cortos ("Equilibrada · Cuadrada", "5 de 8 lugares").
- Botones por la acción ("Aplicar", "Cerrar"); atajo aparte entre comillas ("Esc").

## 1. Qué es
La app propia de Borealis para ajustar el PC (D6). **Columna de tarjetas** a la izquierda y **panel** a la derecha. Es la misma app en Borealis OS y en Lite.

## 2. Cómo se abre y se cierra
- **Abrir:** engrane del Centro rápido, Todas las apps, clic derecho en el escritorio › "Ajustes", o un resultado de la búsqueda (abre directo en esa fila).
- **A pantalla completa, con Enfoque:** el escritorio se desenfoca (14 px), escala a 1.04 y se oscurece con `scrim-settings` (`rgba(23,21,25,0.74)`) en 380 ms; el contenido sube 12 px (247 ms, 133 ms de retraso). Nunca un cuadro negro.
- **Sin Barra:** la Barra y Aura se ocultan mientras Ajustes está al frente. La privacidad y los avisos urgentes salen igual por encima.
- **Cerrar:** "Esc" (desde la columna), el botón **"Esc" · Cerrar** del panel o el botón atrás del ratón. 260 ms, curva de salida.
- Con "Alt" + "Tab", Ajustes sigue abierto y aparece en la Barra como app abierta.

## 3. Medidas (pantalla de 1280 × 720)
### Título
- **"Ajustes"**: Gloock 44, en (64, 30).

### Columna de tarjetas
- x 64, desde y 100, ancho 380, separación 4. **12 tarjetas de 44 de alto**, radio 16.
- Tarjeta: `fill-card` (blanco 7 %), relleno 0 16, separación 12; icono de trazo 20 (trazo 1.7) en el color de su grupo; **título 15/600** blanco; **subtítulo 12/500** `ink-muted` en la misma línea, con puntos suspensivos.
- **Mi perfil** (primera): avatar de 26 con aro del degradado (2 px) y la inicial en Gloock 12.
- **Apoya a Borealis** (última): tras una línea fina (`line`, margen 3 arriba y abajo, 12 a los lados); corazón Peach.
- **Seleccionada:** borde de 3 px con el degradado Borealis, interior `night-raised` (#26212B) radio 13; título 15/700; icono en blanco.
- Ratón encima (no seleccionada): fondo `night-raised`.
- Colores de iconos: Conexiones Lily · Apariencia Peach · Escritorio y Barra Melon · Pantalla y sonido Lily · Energía Peach · Dispositivos Melon · Apps Lily · Privacidad y seguridad Peach · Accesibilidad Melon · Sistema Lily · Apoya Peach.

### Panel
- x 480, y 28, **736 × 664**, radio 28; `scrim-panel` (`rgba(23,21,25,0.9)`), borde 1 px `line`, sombra `shadow-panel`; relleno 18 18 20.
- **Cabecera:** título Gloock 30 (relleno 6 20 8) y a la derecha **"Esc" · Cerrar** (alto 34, `fill-pill`, 13). Con ratón es un botón "Cerrar" del mismo tamaño.
- **Encabezado de sección:** `EtiquetaSeccion` (13/700, mayúsculas, espaciado 0.08em, relleno 4 20 8) en el color de la sección.
- **Separador entre secciones:** 1 px `line`, margen 8 20 4.
- El contenido se desplaza si no cabe; la cabecera no se mueve.

### Filas
| Tipo | Medidas | Contenido |
|---|---|---|
| Normal | alto 48, radio 16, relleno 0 20 | nombre 16/600 · valor 15/500 `ink-muted` · flecha 18 `ink-faint` si abre algo |
| Con interruptor | igual | nombre · `Interruptor` (52 × 30) |
| Selector de 2 opciones | igual | pastilla `fill-pill`, relleno 4; opciones de 30 de alto, 14/600; la elegida con `tile-focus`, texto 700 y check Lily de 14 |
| Ratón encima | fondo `night-raised` | — |
| Foco de teclado | alto 52, borde 3 px degradado, interior `night-raised` radio 14 | nombre 16/700, valor en blanco |
- Al cambiar un interruptor solo se mueve el interruptor. Todo se guarda al instante: no hay "Guardar".

### Pantallas más grandes
- Columna y panel (1152 de ancho) **centrados**; el panel crece en alto hasta dejar 28 arriba y abajo.

## 4. Cómo se usa
### Ratón
- **Clic en una tarjeta** → el panel cambia (fundido 200 ms). Pasar el ratón **no** cambia el panel.
- Clic en una fila con flecha → **subpanel** que **crece desde la fila** (panel se desvanece y escala a 0.94 en 200 ms; el subpanel crece de 0.55 a 1 en 320 ms). Arriba, botón **"Volver"**.
- Clic en una fila con interruptor (en cualquier parte) → lo cambia.

### Teclado (como el control remoto del launcher)
- "Arriba"/"Abajo" en la columna; **enfocar una tarjeta ya muestra su panel**.
- "Derecha" o "Enter" → entra al panel. "Izquierda" o "Esc" → vuelve a la columna.
- En el panel: "Arriba"/"Abajo"; "Enter"/"Espacio" activa; en un selector, "Izquierda"/"Derecha".
- En un subpanel, "Esc" vuelve; desde la columna, "Esc" cierra Ajustes.
- Navegación circular en la columna.

### Enfocar = ver
- Opciones visuales con más de 2 valores (Borde de la pantalla, Iconos y distribución, Fondo, Clics…) abren un subpanel o editor con **miniaturas en vivo** (`TarjetaOpcion`): pasar el ratón o enfocar la muestra; clic o "Enter" la aplica (check). Los sonidos solo suenan al hacer clic.

### Llegar desde la búsqueda
- Abre la app **en esa tarjeta y fila**, con la fila enfocada y un brillo del borde degradado que se apaga en 1,2 s.

## 5. Las 12 tarjetas
| # | Tarjeta · subtítulo | ¿En la v1? |
|---|---|---|
| 1 | Mi perfil · Avatar, nombre y acceso | Sí |
| 2 | Conexiones · Wifi, Bluetooth y red | Sí |
| 3 | Apariencia · Fondos, sonidos y efectos | Sí |
| 4 | Escritorio y Barra · Aura, apps fijadas y widgets | Sí (detalle abajo) |
| 5 | Pantalla y sonido · Resolución, brillo y audio | Sí |
| 6 | Energía · Batería y suspensión | Después |
| 7 | Dispositivos · Teclado, ratón, táctil e impresoras | Después |
| 8 | Apps · Instaladas, predeterminadas y avisos | Después |
| 9 | Privacidad y seguridad · Permisos, bloqueo y cifrado | Después ("Lo que Borealis no hace" y el color de los sensores sí en la v1) |
| 10 | Accesibilidad · Ver, oír y moverse | Después ("Tiempo de los avisos" y "Reducir movimiento" sí en la v1) |
| 11 | Sistema · Idioma, hora y actualizaciones | Sí |
| 12 | Apoya a Borealis · Patrocinar, aportar o donar | Sí |
- Tarjeta que todavía no llega: **"Esta sección llega en una próxima versión. Mientras tanto, puedes usar las herramientas avanzadas del sistema."** + botón **"Abrir herramientas avanzadas"** (Ajustes del sistema de KDE; en Lite, los de LXQt).

## 6. Panel "Escritorio y Barra"
**BARRA** (Lily)
- **Comportamiento** · selector: Siempre visible · Se esconde sola.
- **Borde de la pantalla** · "Abajo" › subpanel con 4 miniaturas.
- **Posición de las apps** · selector: Izquierda · Centrada (con la Barra a un lado: Arriba · Centrada).
- **Apps fijadas** · "5 de 8 lugares" › abre Todas las apps en modo fijar y cierra Ajustes.
**AURA** (Peach)
- **La hora se muestra en** · selector: Aura · Widget Reloj.
- **Mostrar el clima** · interruptor (encendido).
- **Saludo al entrar** · interruptor (encendido).
- **Mostrar segundos en la hora** · interruptor (apagado).
**TODAS LAS APPS** (Melon)
- **Iconos y distribución de las apps** · "Equilibrada · Cuadrada" › editor a pantalla completa.
**VENTANAS** (Lily)
- **Acomodar al arrastrar a los bordes** · interruptor (encendido).
- **Espacios** · "2" › subpanel.
**WIDGETS** (Peach)
- **Reloj** · interruptor (apagado; se enciende solo si "La hora se muestra en" es Widget Reloj).
- **Clima** · interruptor (encendido).
- **Ubicación del clima** · "[ciudad]" › búsqueda de ciudad.

## 7. Textos fijos decididos
- Privacidad y seguridad, tarjeta fija: **LO QUE BOREALIS NO HACE** · "Sin rastreadores · Sin telemetría · Sin cuentas obligatorias". Debajo, 15/500 `ink-muted`: **"No hay nada que apagar: Borealis no guarda ni envía lo que haces."**
- Color de los sensores (subpanel): **Elige el color que mejor veas. Solo te ofrecemos colores que siempre se distinguen del resto de Borealis, y este aviso no se puede apagar: así siempre sabes cuándo una app usa tu cámara, tu micrófono o tu ubicación.** Opciones: Melon · Lily · Amarillo de alto contraste.
- Sistema › Actualizaciones › **Volver a la versión anterior** · "Si algo dejó de funcionar tras actualizar, vuelve a como estaba."
- Sistema › **Acerca de Borealis OS** · "Créditos y versión" › créditos de cine (rueda o "Abajo" acelera, "Arriba" retrocede, "Esc" vuelve).
- Apoya a Borealis: el contenido del launcher (QR con aro que gira, corazones, "Es voluntario · No desbloquea nada · Ayuda a que siga"). En el PC el enlace se puede abrir con clic.

## 8. Lector de pantalla
- Al abrir: "Ajustes. <Tarjeta seleccionada>, <n> de 12."
- Tarjetas: "<título>, <subtítulo>", más "seleccionada". Filas: "<nombre>, <valor>", "interruptor encendido/apagado" o "selector, <opción>". Al cambiar: "<nombre>: <nuevo valor>".

## 9. Lite (LXQt)
- **La misma app.** Sin desenfoque: fondo de pantalla con velo `rgba(23,21,25,0.94)`. Fundidos de 120 ms. Las filas de efectos no aparecen.

## 10. Cómo se construye (para dev)
- **App propia en Qt 6 / QML** con los componentes del sistema de diseño (no el estilo de KDE).
- Por debajo, servicios que **también existan en Lite**:
  - Conexiones: NetworkManager y BlueZ.
  - Sonido: PipeWire / WirePlumber.
  - Pantallas: libkscreen (verificar en LXQt).
  - Energía: UPower y logind.
  - Mi perfil: AccountsService.
  - Idioma, región, hora: systemd (localed, timedated).
  - Actualizaciones y **Volver a la versión anterior**: rpm-ostree / bootc.
  - Permisos de apps: almacén de permisos de Flatpak y portales.
  - Barra, Aura y Todas las apps leen sus ajustes de un archivo propio de Borealis que las piezas de Plasma y de LXQt escuchan.
- **Módulo de búsqueda** para KRunner: publica cada fila con su ruta y un enlace que abre Ajustes en esa fila.
- **Puntos a probar:** 12 tarjetas de 44 px a 125 % y 150 %; libkscreen en LXQt; abrir en menos de 1 s.

## Para validar en la máquina virtual
- Abrir desde el Centro rápido, desde Todas las apps y desde la búsqueda (debe llegar a la fila exacta).
- Recorrer todo solo con teclado y solo con ratón.
- Cambiar la posición de la Barra y la hora (Aura · Widget Reloj) y ver el resultado al cerrar.
Cualquier diferencia: anotarla en `docs/notas-para-diseno.md`.
