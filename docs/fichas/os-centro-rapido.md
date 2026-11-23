# Entrega a dev (Borealis OS): Centro rápido · v1 (2026-11-16)

**Estado:** lista para dev. Ficha nueva (antes era una parte de la Barra; hoy es la bandeja provisional de Plasma).
**Prototipo (manda sobre el texto):** `docs/prototipos/centro/prototipo.html` · https://claude.ai/artifact/UmGQfmPcpiHueaBMbqYMXa
**Decisiones:** `claude/os-decisiones-diseno.md` › "Parte 2 · Centro rápido". Relacionadas: `os-barra.md` (dónde vive), `os-aura.md` (los avisos NO van aquí).
**🆕 Marca (2026-11-22):** el color Glaciar ahora se llama **Neptune** (token `neptune`, mismo valor #7DB8FF).
**Medidas:** píxeles lógicos (lienzo 1280 × 720). Curvas: entrada `cubic-bezier(0.22,1,0.36,1)`, salida `cubic-bezier(0.4,0,0.2,1)`.

## ⚠️ Lenguaje
- **"Centro rápido"**. "Wi‑Fi", "Bluetooth", "Modo avión", "Luz cálida", **"Ahorro"** (nombre corto; completo en Ajustes y lector: "Ahorro de energía"), "Micrófono". Nunca "Configuración".

## 1. Qué es
**Lo que controlas** (Aura es "lo que pasa"). Solo controles: nada de avisos ni hora.

## 2. En la Barra
- Pieza al extremo derecho de la Barra: **Wi‑Fi · sonido · batería** (iconos según su estado). Clic → abre el panel.
- Si "Ahorro" está encendido, el icono de la batería de la Barra se pinta en Neptune.

## 3. El panel
- **Crece desde su esquina de la Barra** (320 ms, curva de entrada); se cierra al revés (200 ms, curva de salida). Ancho 360, radio 28, fondo `rgba(23,21,25,0.9)` + desenfoque 14, borde 1 px blanco 14 %, sombra de panel; 12 px sobre la Barra, alineado a su borde derecho.
- De arriba abajo:
  1. **Cabecera:** batería y tiempo ("82 % · quedan 3 h 20 min"; cargando: "Cargando · lleno en 40 min") + **engrane** (abre Ajustes).
  2. **6 botones del mismo ancho, 2 columnas** (`grid-template-columns: repeat(2, minmax(0,1fr))`), alto 64, radio 20: **Wi‑Fi** · **Bluetooth** · **Modo avión** · **Luz cálida** · **Ahorro** · **Micrófono**. Cada uno: icono + nombre + estado debajo (p. ej. "Casa Tovar", "Audífonos", "Apagado").
  3. **Sonido:** deslizador de volumen (clic en el altavoz = silenciar y volver al nivel anterior) + **pastilla de salida** (p. ej. "Audífonos"; clic → lista de salidas).
  4. **Brillo:** deslizador.
  5. **Fila de apagado:** Bloquear · Suspender · Cerrar sesión · Reiniciar · Apagar.
- **Encendido:** icono pleno + fondo suave de su color: Bluetooth y Modo avión y Ahorro en **Neptune** (16 %), Luz cálida en **Peach**, Wi‑Fi y Micrófono en **blanco 14 %** (no tienen color propio). **Apagado:** icono al 45 %, con raya, y borde fino blanco 14 %.

## 4. Lo que hace cada control
- **Modo avión** apaga Wi‑Fi y Bluetooth; al quitarlo **vuelven como estaban**.
- **Micrófono** silencia la entrada para **todas** las apps (no es el de una app).
- **Wi‑Fi y Bluetooth tienen flecha** (botón "más", posicionado absoluto a la derecha del botón) → **subpanel dentro del Centro rápido**, con título centrado y "Volver":
  - **Wi‑Fi:** redes; la conectada en Lily ("✓ Conectada"), las abiertas con "Abierta" en Melon. Red con contraseña → abre Ajustes › Conexiones › Conectarse. Al pie: "Más ajustes de Wi‑Fi".
  - **Bluetooth:** **Conectados** (con batería y "Desconectar") · **Emparejados antes** (clic = conectar) · **Agregar un dispositivo** (buscando → "Emparejar" → "Emparejando…" con el código para comparar → pasa a Conectados). Al pie: "Más ajustes de Bluetooth".
- **Apagado:** **Bloquear** y **Suspender** son directos. **Cerrar sesión, Reiniciar y Apagar confirman en la misma fila** ("¿Apagar ahora? · Cancelar · Apagar"), con el **foco en "Cancelar"**. Si hay apps con cambios sin guardar, sigue el diálogo "Antes de apagar" (ficha Entrar y salir).

## 5. Foco y teclado
- **Aro del sistema** en botones, flechas y fila de apagado: 3 px degradado como borde real, con aire, **igual con ratón y teclado**; **los deslizadores con ratón no llevan aro** (con teclado sí). Piezas redondas: aro redondo.
- "Enter" sobre el Centro rápido de la Barra lo abre con el foco en el primer botón. **Flechas = navegación espacial.** "Enter" activa. En deslizadores, "Izquierda"/"Derecha" cambian de a 5. **"Esc"** vuelve del subpanel (el foco queda en su flecha) y luego cierra.
- Lector: "Centro rápido. Wi‑Fi, encendido, Casa Tovar." Botón: "<nombre>, interruptor, encendido/apagado". Al confirmar apagado: "¿Apagar ahora? Cancelar".

## 6. Lite (LXQt)
- Mismo panel y mismos controles. Sin desenfoque (fondo 94 %), aparece con fundido de 120 ms.
- Luz cálida y Ahorro solo si el equipo los soporta; si no, el botón no aparece.

## 7. Cómo se construye (para dev)
- **Reemplaza la bandeja provisional de Plasma** (wifi, sonido, batería y campana sueltos). Una pieza QML propia dentro de "Barra Borealis".
- Fuentes: NetworkManager (Wi‑Fi, Modo avión), BlueZ (Bluetooth, emparejar con código), PipeWire/WirePlumber (volumen, salida, silenciar micrófono para todas), UPower (batería, tiempo, Ahorro con power-profiles-daemon), KWin Night Light (Luz cálida), brillo por el servicio de energía de Plasma (en Lite, el de LXQt o `brightnessctl`), logind (bloquear, suspender, apagar, reiniciar, cerrar sesión).
- **Bandeja de apps** (iconos que ponen algunas apps de chat, etc.): dev notó que se perdieron. **Decisión de diseño:** van en una **fila "APPS EN SEGUNDO PLANO"** al pie del Centro rápido, sobre la fila de apagado (iconos 28, clic = su menú), y **solo si hay alguna**. No se dibujó en el prototipo: hacerla simple, con el estilo de los botones, y traer captura a diseño.
- **Puntos a probar y traer a diseño:** emparejar Bluetooth con código en la máquina virtual (puede no tener Bluetooth: probar en hardware real); brillo en la máquina virtual (no aplica); Luz cálida sin aceleración 3D.

## Para validar
- Modo avión: apaga y devuelve Wi‑Fi y Bluetooth como estaban.
- Micrófono silenciado: ninguna app recibe sonido.
- Apagar desde la fila: confirma con el foco en "Cancelar".
- Todo solo con teclado.
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
