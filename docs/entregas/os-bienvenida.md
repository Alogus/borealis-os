# Entrega a dev (Borealis OS): Bienvenida (decidido 2026-11-11)

**Estado:** lista para dev. Ficha 5 de 5 del escritorio de Borealis OS.
**Diseño de referencia:** lienzo "Borealis OS · Pantallas clave" (https://claude.ai/artifact/WG5R1eLFXLxQhptQZn5wWr), página **"Alta fidelidad"**, frame **4 · Bienvenida, pantalla 1**. Estructura en "Baja fidelidad", frame 4. Las demás pantallas siguen el mismo molde y el del launcher.
**Decisiones:** `os-decisiones-diseno.md` y `os-arquitectura-informacion.md` § 8.
**Medidas:** lienzo 1280 × 720 en píxeles lógicos (escala 1). Curvas: entrada `cubic-bezier(0.22, 1, 0.36, 1)`, salida `cubic-bezier(0.4, 0, 0.2, 1)`.

## ⚠️ Lenguaje
- Se llama **"Bienvenida"** (nunca "asistente", "configuración inicial" ni "OOBE").
- "Ajustes", nunca "Configuración". Tutear, invitar, frases cortas.
- Con teclado, el atajo va entre comillas junto a la acción: **"Enter" · Siguiente**, **"Esc" · Atrás**.

## 1. Qué es
Lo primero que ve una persona al prender Borealis OS por primera vez, después de instalarlo. Orden: **configurar → mostrar lo que puede hacer → pedir apoyo → celebrar**.
- La instalación al disco (y la elección de cifrar el disco) pasa antes, en el instalador de Fedora. Darle forma Borealis es un tema aparte.

## 2. Flujo
1. **Bienvenida** (con "Accesibilidad")
2. **Idioma** (y teclado)
3. **Conexión** (wifi; se puede seguir sin conexión)
4. **Tu nombre y avatar**
5. **Protege tu PC** (contraseña o PIN)
6. **Tu privacidad**
7. **Tu escritorio** (fondo y ciudad del clima)
→ **Preparando tu PC** (automático) → **"Tu PC está listo."**
→ **Conoce Borealis OS** (4 pantallas)
→ **Apoya a Borealis** → **Todo listo** → Escritorio (Aura saluda: "Buenos días, <nombre>").
- **Indicador de pasos:** 7 puntos (`IndicadorPasos`) para los pasos 1 a 7. Preparando sin puntos; Conoce con su barra de segmentos; Apoya y Todo listo sin puntos.

## 3. El molde de cada paso (1 a 7)
- **Fondo:** el fondo aurora predeterminado.
- **Ventana:** 960 × 608 centrada (160, 56); `scrim-modal` (`rgba(23,21,25,0.78)`), borde 1 px `line-slot`, radio 28, `shadow-modal`; relleno 30 48 32.
- Arriba, `IndicadorPasos`. **Título** Gloock 40 (44 en la Bienvenida), centrado, interlineado 1.05. **Subtítulo** 20/500 `ink-soft`, centrado, máx. 600 de ancho.
- **Pie:** a la izquierda **"Atrás"** (`Boton` secundario; no en el paso 1), a la derecha **"Siguiente"** (`Boton` principal). Entre los dos, `PildoraAtajo` **"Enter" · Siguiente**, solo con teclado.
- **Cambio de paso:** el contenido sale bajando 12 px con fundido (200 ms, curva de salida) y el nuevo entra subiendo 12 px (380 ms, curva de entrada). La ventana no se mueve; los puntos avanzan con 200 ms.
- **"Saltar":** no existe en los pasos 1 a 5. En "Tu escritorio": **"Usar lo predeterminado"** (botón de texto bajo el pie).

## 4. Los pasos
### 1 · Bienvenida
- Logo de Borealis 104 × 104 · **"Te damos la bienvenida"** · **"Un sistema ligero y bonito para darle una nueva luz a tu PC."**
- Tres sellos (alto 34, `fill-pill`, 14/600, punto de 8 px Lily / Peach / Melon): **Gratis · Sin rastreadores · Sin cuentas**.
- Pie: **"Accesibilidad"** (secundario, izquierda) y **"Empezar"** (principal).
- "Accesibilidad" abre un subpanel que crece desde el botón con interruptores: **Texto grande · Alto contraste · Lector de pantalla · Reducir movimiento · Teclado en pantalla**. Se aplican al instante. **"Listo"** vuelve.
- Bajo el pie, 13/500 `ink-faint`: **Para encender el lector de pantalla en cualquier momento: <atajo>.** (Plasma usa tecla del logo + "Alt" + "S"; dev lo confirma.)
- Texto en el idioma que eligió el instalador.

### 2 · Idioma
- **"¿En qué idioma te sientes como en casa?"** · **"Elige el idioma de Borealis. Puedes cambiarlo después en Ajustes."**
- Tarjetas (`TarjetaOpcion` 168 × 116): Español · Português · English. Elegido: check Lily. **Toda la pantalla cambia de idioma al elegir.**
- Fila: **"Teclado · Español (Latinoamérica)"** con **"Cambiar"** (lista con buscador).

### 3 · Conexión
- **"Conéctate a internet"** · **"Así Borealis puede traer el clima y las actualizaciones. Puedes seguir sin conexión."**
- Redes wifi (filas de 52, radio 16, `fill-card`): señal (Lily), nombre 16/600, candado si tiene clave. Cable: **"Conectado por cable"** con check.
- Red con clave → la fila crece con **"Contraseña de la red"** (con ojo) y **"Conectar"**. Error en Melon: **"No pudimos conectar. Revisa la contraseña e inténtalo de nuevo."**
- Botón de texto: **"Seguir sin conexión"**.

### 4 · Tu nombre y avatar
- **"¿Cómo te llamamos?"** · **"Puedes cambiarlo después en Ajustes › Mi perfil."**
- Avatar 128 centrado con lápiz de 40 siempre visible; **"TU NOMBRE"** 13/700 `ink-faint`; campo 440 × 64, radio 18, texto 22/600. Debajo: **Así te saluda Aura: «Buenos días, <nombre>»** 15/500 `ink-muted`.
- La lista de avatares crece desde el avatar, con los avatares de Borealis.
- Crea la cuenta local. El nombre de usuario técnico se genera solo (sin tildes ni espacios) y no se muestra.

### 5 · Protege tu PC
- **"Protege tu PC"** · **"Esta clave solo vive en tu PC. Borealis no la envía a ningún lado."**
- Selector: **Contraseña · PIN**.
  - Contraseña: **"Contraseña"** y **"Repítela"**, con ojo. Mínimo 8; barra de fuerza (Melon → Peach → Lily): **"Muy corta" · "Puede ser más fuerte" · "Fuerte"**.
  - PIN: 4 a 8 números en casillas grandes.
- No coinciden: Melon, **"Las dos no coinciden. Escríbela otra vez."**
- Sin opción "sin contraseña" aquí.
- Disco cifrado: nota 13/500 `ink-faint`: **"Tu disco ya está cifrado. Esta clave es para entrar a tu sesión."**

### 6 · Tu privacidad
- **"Tu privacidad, primero"** · **"No hay casillas que desmarcar: Borealis no tiene nada que espiar."**
- Tres tarjetas (radio 20, `fill-card`, 260 de ancho, icono Lily/Peach/Melon; título 17/700; texto 14/500 `ink-muted`):
  1. **Sin rastreadores** · "Borealis no mide lo que haces ni lo envía a nadie."
  2. **Sin cuentas obligatorias** · "Tu PC es tuyo. No necesitas registrarte en nada."
  3. **Te avisamos** · "Aura te muestra cuándo una app usa tu cámara, tu micrófono o tu ubicación."
- Pie: **"Entendido"** en lugar de "Siguiente".

### 7 · Tu escritorio
- **"Tu escritorio"** · **"Elige tu fondo y la ciudad del clima. Puedes cambiarlos cuando quieras en Ajustes."**
- Izquierda: carrusel de fondos (tarjeta central 320 × 180 con borde degradado, vecinas a los lados, nombre debajo): Aurora Lily · Lumen Peach · Velum Night · Pictura Peach · Luna Melon. **Enfocar = ver:** el fondo detrás cambia al instante.
- Derecha: **"CIUDAD DEL CLIMA"** (13/700 Peach), búsqueda de ciudad y el **widget del clima** en vivo (440 × 136).
- Sin conexión: "Podrás elegirla cuando tengas internet." y sin widget.
- Bajo el pie: **"Usar lo predeterminado"** (Aurora Lily, sin ciudad).

## 5. Preparando tu PC (sin ventana)
- Logo que respira (ondas 150 × 91; opacidad 0.75 ↔ 1 y escala 1 ↔ 1.04, 2,6 s), **"Preparando tu PC"** Gloock 52, **"Estamos aplicando lo que elegiste."** 20/500 `ink-soft`, barra 520 × 8 con el degradado y frases que entran subiendo 10 px:
  1. **Acomodando tus apps…**
  2. **Trayendo el clima de <ciudad>…** (sin ciudad: "Dejando todo a tu gusto…")
  3. **Poniendo tu nombre en la puerta…**
  4. **Encendiendo la aurora…**
- **La carga es real:** idioma, teclado y accesibilidad; Barra y apps fijadas por defecto; clima; fondo y su versión desenfocada; Tienda (Flathub). Mínimo 4,2 s; si tarda más, la barra espera en 90 %.
- Al terminar: **"Tu PC está listo."** · **"Ahora, lo mejor."** · "Todo en su lugar" con check. 1,7 s y pasa a Conoce.

## 6. Conoce Borealis OS
- Ventana de siempre, **4 segmentos** arriba (120 × 6, el actual se llena con el degradado en 6,5 s), **"CONOCE BOREALIS · <n> DE 4"** 13/700 Lily, título Gloock 42, texto 19/500 `ink-soft`, zona de animación 640 × 240.
- Pie: **"Atrás"** · **"Siguiente"** (en la 4: **"Continuar"**) y **"Saltar recorrido"** (va a Apoya). Pasa sola a los 6,5 s; con lector de pantalla no.

| # | Título | Texto | Animación (en bucle) |
|---|---|---|---|
| 1 | Aura te cuenta lo que pasa | La hora, tus avisos y lo que suena viven aquí. Haz clic para verla completa. | Aura recibe un aviso con su borde-contador, vuelve, y se amplía. Ciclo 6 s. |
| 2 | Tus apps, a la mano | Con el "+" de la Barra fijas tus favoritas. Clic derecho sobre una para moverla. | Una app vuela desde Todas las apps al "+" de la Barra. |
| 3 | Escribe y encuentra | Pulsa la tecla del logo y escribe: apps, ajustes y archivos aparecen al instante. | Se abre Todas las apps, se escribe "fon" y aparece "Apariencia › Fondo del escritorio". |
| 4 | Siempre puedes volver | Si algo deja de funcionar tras actualizar, vuelve a como estaba en Ajustes › Sistema. | Una miniatura del escritorio se desordena y vuelve a su lugar con **"Volver a la versión anterior"**. |

## 7. Apoya a Borealis y Todo listo
- **Apoya a Borealis:** igual que el launcher (Gloock 40, QR con aro que gira, corazones, "GITHUB SPONSORS" + enlace, "Es voluntario · No desbloquea nada · Ayuda a que siga"). Enlace con clic. Pie: "Atrás" · "Siguiente".
- **Todo listo:** la celebración del launcher (círculos que respiran, confeti, tres pantallas inclinadas) con el **escritorio en miniatura** en el centro. **"Ya puedes empezar a usar tu PC. Disfruta Borealis."** Botón **"Empezar"** → el escritorio aparece con Enfoque al revés y **Aura saluda**.

## 8. Teclado, ratón y lector de pantalla
- "Enter" = principal; "Esc" = "Atrás" (en el paso 1 nada); Tab entre controles; flechas en tarjetas y listas.
- Todo con solo teclado o solo ratón. Nada que se toque mide menos de 44 px.
- Lector: "Paso <n> de 7. <título>. <subtítulo>". Preparando: "Preparando tu PC" y "Tu PC está listo". Conoce no avanza sola.

## 9. Lite (LXQt)
- Mismos pasos y textos. Sin desenfoque. Fundidos de 120 ms. Conoce con imágenes quietas. Todo listo sin confeti.

## 10. Cómo se construye (para dev)
- **App propia en Qt 6 / QML** (la misma en Plasma y LXQt).
- **Pasos 1 a 5 antes de que exista la persona** (sesión especial del primer arranque, como la configuración inicial de KDE): crean la cuenta local (AccountsService), aplican idioma y teclado (localed) y conectan la red (NetworkManager).
- Al terminar el paso 5, se entra a la sesión de la persona y **los pasos 6 y 7, Preparando, Conoce, Apoya y Todo listo corren dentro de su sesión**. La transición no debe verse: mismo fondo y la ventana en su lugar.
- **Repetir bienvenida** (Ajustes › Sistema): solo pasos 6 y 7, Conoce y Apoya.
- **Puntos a probar:** el salto entre sesiones sin parpadeo; tiempo real de Preparando en la máquina virtual; el atajo del lector de pantalla.

## Para validar en la máquina virtual
- Instalar desde cero y recorrer todo con teclado solo, con ratón solo y con lector de pantalla.
- Seguir sin conexión: que nada se rompa.
- Repetir bienvenida desde Ajustes.
Cualquier diferencia: anotarla en `docs/notas-para-diseno.md`.
