# Entrega a dev (Borealis OS): Bienvenida y Conoce Borealis · v3 (2026-12-18)

**Estado:** lista para dev (paso 6 de la fila). **Reemplaza a la v2.1 del 2026-12-16.** La v3 parte el primer uso en dos:
1. **Bienvenida**: 6 pasos obligatorios, hasta tener el PC listo.
2. **Conoce Borealis**: una **app propia, con ventana**, para personalizar y conocer el sistema a su ritmo.

**Prototipo (manda sobre el texto, salvo en lo marcado 🆕, donde manda esta ficha):** `docs/prototipos/bienvenida/index.html` · https://claude.ai/artifact/QG1wDdh2Tm6PCVwvJ46acL. Arriba hay pastillas para saltar a cada pantalla, incluida la escena "Otro día, sin terminar".
**Decisiones:** `claude/os-decisiones-diseno.md` › "Parte 6 · Bienvenida" y "Bienvenida v3 y Conoce Borealis (2026-12-18)".
**Relacionadas:**
- `os-kit-apps.md`: ventana y lateral N2.
- `os-parche-color-enfasis.md`: las 6 mezclas.
- `os-fondos-pantalla.md`
- `os-parche-proporciones.md`: Normal y Compacto.
- `os-aura.md`
- `os-entrar-y-salir.md`
- `os-teclado-en-pantalla.md`
- `os-parche-grosor-texto.md`
- `os-parche-icono-conoce.md`: el icono de la app.

**Medidas:** lienzo de 1280 × 720 px lógicos. Curvas: entrada `cubic-bezier(0.22,1,0.36,1)`, salida `cubic-bezier(0.4,0,0.2,1)`.

## 🆕 Qué cambió desde la v2.1
1. **Dos partes:**
   - La Bienvenida termina en "Tu PC está listo" y deja a la persona en el escritorio.
   - Lo demás (fondo, color, Barra, escritorio, recorrido, privacidad y Apoya) pasa a la **app Conoce Borealis**, que se abre sola en el escritorio.
2. **Paso nuevo 6 · Escala** ("¿Cómo lo ves mejor?"). Reemplaza al antiguo paso 8 de tamaño, que pasa a Conoce como "Tu Barra".
3. **"Tu PC está listo"** es ahora la celebración con confeti y va justo después de Preparando. El botón es **"Ir al escritorio"**.
4. **Conoce Borealis:**
   - Es una ventana con la pastilla de ventana (minimizar, maximizar, cerrar) y un **menú lateral vertical con check por paso**.
   - Pasos agrupados en **PERSONALIZA**, **CONOCE** y **Apoya**.
   - Queda **anclada en la Barra con un aro de avance** mientras falten pasos.
5. **Personaliza suma dos pasos:**
   - **Tu color**: las 6 mezclas, con vista de carpetas.
   - **Tu escritorio**: los iconos Este PC y Mi carpeta.
6. **Cerrar a mitad no pregunta nada.** Aura avisa que se guardó el avance. Si no se termina, hay un recordatorio diario por un máximo de 3 días.
7. **Cierre "Todo listo, <nombre>"** dentro de la misma ventana. Al terminar, la app se desancla de la Barra.
8. **Novedades: fuera para la alfa.** Queda la regla para el futuro: cuando una actualización traiga algo que valga la pena contar, Conoce Borealis se abre solo después de reiniciar, con sus novedades primero (se diseña cuando toque).
9. **Se quitan:**
   - "Saltar recorrido": el menú permite ir a cualquier paso, y cerrar ya es saltar.
   - "Usar el predeterminado" del fondo.
   - La etiqueta "CONOCE BOREALIS · n DE 4" y los 4 segmentos.
10. **Se mantiene de la v2.1:** grosor del texto (400/600/700), "Texto en negrita" en Accesibilidad, teclado en pantalla en Automático, errores en Melon.

## ⚠️ Lenguaje
- Las dos partes se llaman **"Bienvenida"** y **"Conoce Borealis"**.
- Nunca "asistente", "configuración inicial", "OOBE", "tour" ni "tutorial".
- Se dice "Ajustes", nunca "Configuración". Tutear, con frases cortas.
- Con teclado, el atajo va entre comillas junto a la acción: **"Enter" · Siguiente**.

## 1. El flujo completo
| Parte | Pantalla | Dónde corre |
|---|---|---|
| Bienvenida | 1 Bienvenida · 2 ¿Dónde estás? · 3 Nombre · 4 Conexión · 5 Protege tu PC (**se crea la cuenta**) | Sesión de primer arranque |
| Bienvenida | **6 ¿Cómo lo ves mejor?** (escala) | Sesión de la persona |
| — | **Preparando tu PC** → **Tu PC está listo** (confeti) → "Ir al escritorio" | Sesión de la persona |
| — | Escritorio con el saludo de Aura → a los ~2,6 s **se abre Conoce Borealis** | Sesión de la persona |
| Conoce Borealis | PERSONALIZA: Tu fondo · Tu color · Tu Barra · Tu escritorio | App propia |
| Conoce Borealis | CONOCE: Aura · Tus apps a la mano · Escribe y encuentra · Siempre puedes volver · Tu privacidad | App propia |
| Conoce Borealis | Apoya a Borealis → **Todo listo, <nombre>** → "Empezar a usar Borealis" | App propia |

- **Los 6 pasos de la Bienvenida no se pueden saltar.** Conoce Borealis se puede cerrar en cualquier momento.
- El paso 6 ya corre en la sesión de la persona, para que la escala quede en su perfil. El salto entre sesiones no se ve.

# PARTE 1 · Bienvenida

## 2. El molde de cada paso (1 a 6)
- **Fondo:** el fondo predeterminado del sistema. Mientras Andrés elige el definitivo, es **Borealis** (ver `os-retomar-dev.md`).
- **Ventana:**
  - Tamaño y posición: 960 × 608, centrada (160, 56), radio 28.
  - Fondo `rgba(23,21,25,.78)` con desenfoque 24.
  - Borde de 1 px, blanco 14 %. Sombra `0 18px 44px rgba(0,0,0,.4)`. Relleno 30 48 28.
  - **Sin pastilla de ventana**: la Bienvenida no se puede cerrar.
- Arriba, 🆕 **6 puntos** de 8 × 8:
  - El actual se alarga a 26 y lleva el degradado.
  - Los hechos van en blanco al 70 %.
- **Título** en Gloock 40, centrado. **Subtítulo** 19/400 en blanco 78 %, centrado, máximo 640 de ancho.
- **Pie:**
  - Izquierda: "Atrás" (no aparece en el paso 1).
  - Centro: la pastilla **"Enter" · <acción>**, solo si la persona usa el teclado.
  - Derecha: el botón principal.
- **Cambio de paso:**
  - Sale: el contenido baja 12 px con fundido (200 ms, curva de salida).
  - Entra: sube 12 px (380 ms, curva de entrada).
  - La ventana no se mueve.
- Bienvenida y Conoce Borealis siempre se ven en la mezcla **Borealis**, hasta que la persona elige otra en "Tu color".

## 3. Pasos 1 a 5 (sin cambios de la v2.1)
### 1 · Bienvenida
- Limpia y centrada: **isotipo de 150** con la **animación de entrada** (`os-parche-marca.md` § 4) · "Te damos la bienvenida a" (19/400, blanco 78 %) · **"Borealis"** en Gloock 92 · **"Tu computador, bajo una nueva luz."** (subtítulo).
- **Sin sellos** (Gratis · Sin rastreadores · Sin cuentas): eso lo cuenta el paso 6.
- Pie: **"Accesibilidad"** (secundario) y **"Empezar"** (principal). Botones en 600.
- **Accesibilidad:** subpanel que crece desde el botón, dentro de la ventana: **Texto grande · 🆕 Texto en negrita · Alto contraste · Lector de pantalla · Reducir movimiento · Teclado en pantalla** (interruptores; se aplican al instante y se guardan para la persona) + "Listo". "Teclado en pantalla" encendido aquí = modo **Siempre**; apagado = **Automático** (punto 3 de "Qué cambió").
- Bajo el pie (13/400, blanco 55 %): **Para encender el lector de pantalla en cualquier momento: tecla del logo + "Alt" + "S".**
- Sale en el idioma que eligió el instalador.

### 2 · ¿Dónde estás?
- Título **"¿Dónde estás?"** · subtítulo **"Con tu ciudad ponemos el idioma, el teclado y la hora. Puedes cambiarlos aquí mismo."**
- **Izquierda: tarjeta del lugar** (380 × 214, radio 24): cielo según la hora local (día, atardecer o noche, con sol o luna y estrellas), **hora** Gloock 46, **ciudad** 18/700 y **país** 14.
- **Derecha:** CIUDAD (campo con búsqueda; sugerencias mientras se escribe; "No encontramos esa ciudad.") · IDIOMA (lista desplegable con **todos los idiomas del sistema**) · TECLADO (lista desplegable con buscador).
- **Elegir la ciudad propone idioma, teclado y zona horaria** (p. ej. Bogotá → Español, Español (Latinoamérica), UTC −5). Cambiar el idioma **cambia toda la Bienvenida al instante**.
- Nota (13/400, blanco 55 %): **"Borealis solo guarda el nombre de tu ciudad, no tu ubicación."** Sin banderas.
- **La búsqueda de ciudades es local** (este paso va antes de Conexión): una lista de ciudades dentro del sistema. El clima en vivo no se muestra aquí.

### 3 · ¿Cómo te llamamos?
- Subtítulo **"Puedes cambiarlo después en Ajustes › Mi perfil."**
- **Avatar de 128** con lápiz de 40 siempre visible. Clic → panel de avatares (548 de ancho, 9 por fila): **los 19 del launcher + 8 de color con el isotipo blanco**. Nota: "Después puedes poner tu propia foto en Ajustes › Mi perfil."
- "TU NOMBRE" + campo de 440 × 64 (texto 22, centrado, máx. 24 letras). Debajo: **Así te saluda Aura: «Buenos días, <nombre>»** (se actualiza mientras se escribe).
- Sin nombre: **"Escribe tu nombre para seguir."** (Melon).
- Por dentro: el nombre de usuario técnico se genera solo (sin tildes ni espacios) y no se muestra.

### 4 · Conéctate a internet
- **Ilustración Borealis:** ondas de Wi‑Fi con trazo del degradado, brillo suave detrás y las ondas encendiéndose una tras otra (2,4 s).
- Título **"Conéctate a internet"** · subtítulo **"Para traer el clima y las actualizaciones. También puedes seguir sin conexión."**
- Redes (filas de 560, radio 16): icono Lily, nombre, candado si tiene clave, **"Abierta"** en Melon si no. La conectada: **"✓ Conectada"**.
- Red con clave: la fila crece con **"Contraseña de la red"** (con ojo) y **"Conectar"** ("Conectando…"). Error en Melon: **"No pudimos conectar. Revisa la contraseña e inténtalo de nuevo."**
- Cable conectado: fila "Conectado por cable" con check; se puede seguir de una.
- Bajo el pie: **"Seguir sin conexión"** (salta al paso 5). Sin conexión, todo lo que pide internet espera (clima, Tienda).

### 5 · Protege tu PC
- **Ilustración Borealis:** escudo con candado, mismo estilo.
- Título **"Protege tu PC"** · subtítulo **"Esta clave solo vive en tu PC. Borealis no la envía a ningún lado."**
- Selector **Contraseña · PIN**.
  - Contraseña: "Contraseña" (con ojo) y "Repítela"; barra de fuerza: **"Muy corta"** (Melon) · **"Puede ser más fuerte"** (Peach) · **"Fuerte"** (Lily). Mínimo 8: **"Usa al menos 8 caracteres."** · No coinciden: **"Las dos no coinciden. Escríbela otra vez."**
  - PIN: "De 4 a 8 números", un campo grande (64 de alto, números espaciados). Error: **"El PIN lleva de 4 a 8 números."**
- Si el disco está cifrado, bajo el pie: **"Tu disco ya está cifrado. Esta clave es para entrar a tu sesión."**
- **Al seguir se crea la cuenta** y se entra a la sesión de la persona (sin que se vea).

### 6 · ¿Cómo lo ves mejor? 🆕
- Título **"¿Cómo lo ves mejor?"**.
- Subtítulo **"El tamaño de todo lo que hay en la pantalla. Cambia al instante: mira esta misma ventana."**
- **Tres opciones** (tarjetas de 250 de ancho, con check del degradado en la elegida):

  | Opción | Texto | Vista previa |
  |---|---|---|
  | **Más espacio** | "Cabe más en la pantalla" | ventana y Barra más chicas |
  | **Recomendada** | "La mejor para tu pantalla" | ventana y Barra al tamaño recomendado |
  | **Más grande** | "Todo se lee más fácil" | ventana y Barra más grandes |

  Cada vista previa es una miniatura de 222 × 125 con el fondo y una ventana y una Barra en ese tamaño.
- **Viene elegida "Recomendada"**, calculada según la pantalla (tamaño y densidad).
  - En Plasma corresponde a la **escala global** (`kscreen`).
  - Ejemplo: una pantalla de 14″ en 2880 × 1800 → Recomendada 200 %, Más espacio 175 %, Más grande 225 %. Más espacio es un escalón abajo y Más grande uno arriba.
  - En una pantalla al 100 %, "Más espacio" no existe y se oculta. Quedan dos opciones.
- **Cambia de verdad al instante:**
  - La propia ventana de la Bienvenida se redimensiona **desde su centro**: crece y se encoge sin moverse de su sitio, en 400 ms con la curva de entrada.
  - En el prototipo se simula con escala 0,92 / 1 / 1,08.
- Bajo el pie: **"Puedes cambiarlo después en Ajustes › Pantalla y sonido."**
- El botón principal ("Siguiente") lleva a Preparando.

## 4. Preparando tu PC
- Igual que en la v2.1:
  - Sin ventana, sobre el fondo oscurecido.
  - Isotipo de 130 con la animación de espera, **"Preparando tu PC"** y **"Estamos aplicando lo que elegiste."**.
  - Barra de 520 × 8 con estas frases:
    1. **Acomodando tus apps…**
    2. **Trayendo el clima de <ciudad>…** (sin conexión: "Dejando todo a tu gusto…")
    3. **Poniendo tu nombre en la puerta…**
    4. **Encendiendo la aurora…**
- La carga es real. Dura **mínimo 4,2 s**; si tarda más, la barra espera en 90 %.
- 🆕 Al terminar pasa directo a **Tu PC está listo**. Ya no hay pantalla intermedia "Ahora, lo mejor".

## 5. Tu PC está listo 🆕 (antes "Todo listo")
- Sobre el fondo oscurecido van tres pantallas:
  - La central muestra **el escritorio en miniatura**: Aura con "Buenos días, <nombre>" y la Barra.
  - Las de los lados van inclinadas ±8°, con otros fondos.
- Título **"Tu PC está listo"** (Gloock 52).
- Texto **"Ya puedes usarlo. En tu escritorio te esperamos para conocer Borealis."**
- Botón **"Ir al escritorio"**.
- **Confeti y serpentinas iguales a los del launcher** (misma física de `Confetti.java`): **cañones a los 0,5 s** (90 papeles + 10 serpentinas desde las esquinas de abajo); **a los 2,7 s, lluvia** desde arriba (110) **+ otra ronda de cañones** (80 + 8). Colores Lily, Peach, Melon, blanco y amarillo suave. Los números exactos están en el prototipo.
- **"Ir al escritorio"**:
  1. El escritorio aparece con **Enfoque al revés** y **Aura saluda** ("Buenos días, <nombre>"). Luego Aura vuelve a la hora (`os-aura.md` § 12).
  2. **El icono de Conoce Borealis ya está anclado en la Barra**, después de las apps fijadas, con su aro en 0.
  3. **A los ~2,6 s se abre Conoce Borealis sola.**
- En Lite, sin confeti.

# PARTE 2 · Conoce Borealis (app)

## 6. La ventana
- **Una app propia**, con su entrada en Todas las apps ("Conoce Borealis") y su icono propio (`os-parche-icono-conoce.md`; **Constelación**, `Icon=borealis-conoce`; el prototipo usa un dibujo provisional).
- La ventana sigue el **kit de apps, forma N2**:
  - 1010 × 604 en (36, 20), radio 22.
  - Fondo de la ventana del sistema: el mismo cristal de la Bienvenida.
  - Arriba a la derecha va la **pastilla de ventana**:
    - Contenedor: 32 de alto, con botones de 34 × 26.
    - Cerrar: en hover se pone rojo suave `#FF6F6F`.
- **Lateral (236 de ancho, dentro de la ventana a 12 del borde, radio 18, fondo blanco al 4 %):**
  - **Cabecera:** el icono de la app (22) y "Conoce Borealis" (13/600).
  - **Avance:**
    - El texto **"<n> de 10"** (12,5/600).
    - Debajo, una barra de 6 px con el degradado de la mezcla, que se llena con transición de 400 ms.
  - **Grupos:**
    - **PERSONALIZA** (12/700, color Melon): Tu fondo · Tu color · Tu Barra · Tu escritorio.
    - **CONOCE** (12/700, color Lily): Aura · Tus apps a la mano · Escribe y encuentra · Siempre puedes volver · Tu privacidad.
    - Una línea de 1 px y luego **Apoya a Borealis**.
  - **Filas:** 30 de alto, 8 de separación, radio 15, texto 14/500.
  - **Check por paso:** un círculo de 20.
    - Vacío: borde blanco al 30 %.
    - Hecho: relleno con el degradado y un check oscuro.
  - **Fila actual:** fondo del color base de la mezcla al 18 %, y el texto en ese color (600).
  - **Se puede ir a cualquier paso** desde el lateral; el orden no se impone.
- **Contenido:**
  - Va a la derecha del lateral (relleno 24 34 22, empezando en 268).
  - Mismo molde que la Bienvenida: título Gloock 40, subtítulo, zona central y pie con "Atrás" y el botón principal.
  - **No hay puntos arriba**: el avance vive en el lateral.
- **Un paso queda hecho (check) al pulsar "Siguiente" en él.**
  - Solo verlo desde el lateral no lo marca.
  - El avance se guarda al instante.
- Con la ventana abierta, el icono de la Barra lleva el **punto de app abierta**.

## 7. Los pasos de Conoce Borealis
**Personaliza: cada cambio se ve en vivo en el escritorio, detrás de la ventana.**

### Tu fondo
- Título **"Tu fondo"**.
- Subtítulo **"Elige uno y míralo ya en tu escritorio, detrás de esta ventana."**
- El carrusel de la v2.1 (tarjeta central con borde degradado, vecinas a los lados, flechas y el nombre debajo).
- 🆕 Muestra **7 fondos del paquete nuevo**:
  - Primero el predeterminado.
  - Luego Borealis · Borealis · Aurora · Cortinas, y Aurora · Luces · Estela · Horizonte en la mezcla Borealis.
  - El prototipo usa todavía 5 fondos viejos: manda esta ficha.
- 🆕 **Cambio de fondo con fundido:** el fondo anterior se desvanece en **600 ms** (curva de salida) y deja ver el nuevo. Sin cortes.
- Bajo el pie: **"Hay más fondos, y puedes usar una imagen tuya, en Ajustes › Apariencia."**
- Sin "Atrás": es el primer paso de la app.

### Tu color 🆕
- Título **"Tu color"**.
- Subtítulo **"Una mezcla que pinta todo Borealis: carpetas, interruptores, lo que eliges y el aro del foco."**
- **Las 6 mezclas en su orden:** Borealis · Venus · Mars · Earth · Neptune · Moon.
  - Cada una es un círculo de 60 con su degradado y el nombre debajo (13/600).
  - La elegida muestra un check oscuro y su nombre en blanco.
- **Muestra:** debajo va una tarjeta (radio 22) con:
  - **tres carpetas del tema Orbit** de esa mezcla;
  - el nombre de la mezcla en su color base;
  - el texto "Así se ven tus carpetas.";
  - un interruptor encendido.
- **Se aplica al instante en todo el sistema**: Plasma recibe el color base como `AccentColor` y el tema de carpetas `Orbit-<mezcla>`.
  - En esta misma ventana cambian el lateral (fila actual, checks, barra de avance), el aro del icono en la Barra y los botones.
- Colores, degradados y reglas: `os-parche-color-enfasis.md`.

### Tu Barra
- Título **"Tu Barra"**.
- Subtítulo **"Elige el tamaño y mira la Barra de abajo cambiar."**
- Las dos miniaturas de la v2.1: **Normal** ("Cómodo en pantallas grandes") · **Compacto** ("Deja más espacio en pantallas pequeñas").
- **La Barra real, abajo, cambia al instante.**
- Viene elegido Compacto si el ancho lógico de la pantalla es menor a 1440 (`os-parche-proporciones.md`).

### Tu escritorio 🆕
- Título **"Tu escritorio"**.
- Subtítulo **"¿Quieres estos accesos en tu escritorio? Actívalos y aparecen a la derecha."**
- **Dos tarjetas** (290 de ancho, radio 22) que **muestran el icono tal como se verá antes de ponerlo**:
  - Un cuadro de 96 con el fondo elegido y, encima, el icono del escritorio en su recuadro de cristal (64, con el glifo de 34 en el color de la mezcla).
  - Nombre (17/700), descripción (13/400) e interruptor.
  - **Este PC**: "Tus discos y memorias USB. Lo abres de un clic."
  - **Mi carpeta**: "Tus documentos, fotos y descargas, todo junto."
- Clic en la tarjeta o en el interruptor → el icono **aparece o se va del escritorio real**, a la derecha.
  - Vienen **apagados**.
  - Los iconos son los de `os-iconos-implementacion.md`.
- Nota: **"La Papelera siempre está."**
- "Este PC" abre Horizonte y "Mi carpeta" abre la carpeta personal (`os-archivos.md`).

**Conoce: lo mismo que el recorrido de la v2.1, sin la etiqueta "CONOCE BOREALIS · n DE 4".** Cada paso tiene título Gloock 38, texto 17/400 y la zona de animación de 640 × 240 con el fondo elegido y la Barra en miniatura:

| # | Título | Texto | Animación (en bucle) |
|---|---|---|---|
| 1 | Aura te cuenta lo que pasa | La hora, tus avisos y lo que suena viven aquí. Haz clic para verla completa. | Aura con la hora recibe un aviso de una persona en su línea y vuelve a la hora (6 s). |
| 2 | Tus apps, a la mano | Con el "+" de la Barra fijas tus favoritas. Clic derecho sobre una para moverla o quitarla. | Sobre una cuadrícula de apps, **3 apps** aparecen una tras otra en la Barra **en el lugar del "+"** (sin vuelo); luego se reinicia (9 s). |
| 3 | Escribe y encuentra | Pulsa la tecla del logo y escribe: apps, ajustes y archivos aparecen al instante. | **Todas las apps** (buscador arriba, cuadrícula, Barra abajo); se escribe "fon" y aparecen **Fondo del escritorio** (Ajuste) · **Fondos de viaje** (Carpeta) · **Fonoteca** (App) (7 s). |
| 4 | Siempre puedes volver | Si algo deja de funcionar tras actualizar, vuelve a como estaba en Ajustes › Sistema. | Tres momentos: **"Actualizaste a la 0.7 · y algo dejó de funcionar"** con el botón "Volver a la versión anterior" → **"Reiniciando en la 0.6…"** con barra → **"Volviste a la 0.6 · Tus archivos, apps y ajustes siguen igual."** (9 s). |

### Tu privacidad
- Título **"Tu privacidad, primero"**.
- Subtítulo **"No hay casillas que desmarcar: Borealis no tiene nada que espiar."**
- Tres tarjetas (🆕 200 de ancho, radio 20, icono de 30 en Lily, Peach, Melon): **Sin rastreadores** · "Borealis no mide lo que haces ni lo envía a nadie." · **Sin cuentas obligatorias** · "Tu PC es tuyo. No necesitas registrarte en nada." · **Te avisamos** · "Aura te muestra cuándo una app usa tu cámara, tu micrófono o tu ubicación."

### Apoya a Borealis
- Igual que el launcher: título con corazón que late (Peach), **"Borealis es gratis y vive de donaciones voluntarias. Escanea el código o abre el enlace."**, QR con aro que gira y corazones que suben, **GITHUB SPONSORS** + **github.com/sponsors/Alogus** (clic abre el navegador), y tres tarjetas: **Es voluntario** · "Tú decides si apoyar y cuánto." · **No desbloquea nada** · "Borealis es igual para todos." · **Ayuda a que siga** · "Tiempo y mejoras para Borealis."
- El botón principal dice **"Terminar"**.

## 8. Todo listo, <nombre> 🆕
- Va **dentro de la misma ventana**, con el lateral y todos los checks hechos.
- Contenido centrado:
  - Isotipo de 110 con la animación de entrada.
  - **"Todo listo, <nombre>"** (Gloock 48).
  - **"Ya conoces lo esencial de Borealis. Tu PC es tuyo: disfrútalo."** (18/400, en dos líneas).
  - **Tres sellos de lo que eligió** (38 de alto, radio 19): miniatura y nombre del fondo · círculo y nombre de la mezcla · "Barra normal" o "Barra compacta".
  - Nota (13/400, blanco 55 %): **"Puedes cambiar todo esto cuando quieras en Ajustes."**
- Pie: sin "Atrás". Botón principal **"Empezar a usar Borealis"**.
- **"Empezar a usar Borealis":**
  1. Cierra la ventana.
  2. **Desancla el icono de la Barra.**
  3. Aura dice **"¡Ya conoces Borealis! La app queda en Todas las apps."** (unos 6 s; luego vuelve a la hora).
- "Todo listo" usa el nombre y no "Bienvenido/a": así sirve para todos y no repite "Te damos la bienvenida" ni "Tu PC está listo".

## 9. Salir antes de terminar
- **Minimizar:** la ventana baja a su icono de la Barra, como cualquier app.
- **Cerrar (✕) a mitad: no pregunta nada.**
  - Guarda el avance y el último paso visto.
  - Aura muestra en su línea, con el icono de la app: **"Guardamos tu avance · te faltan <n>. Sigue cuando quieras desde la Barra."** (6,5 s).
- **El icono sigue anclado en la Barra** con su **aro de avance**:
  - Es un anillo de 3 px alrededor del icono, con el fondo blanco al 15 %.
  - El tramo hecho va en el color base de la mezcla, empezando arriba y avanzando en sentido horario.
  - Tooltip: "Conoce Borealis · te faltan <n>".
- Clic en el icono → **abre en el último paso visto.**
- **Recordatorio:**
  - Mientras no termine, una vez al día (en el primer inicio de sesión del día), Aura avisa: **"Te faltan <n> pasos para conocer Borealis"** con **"Seguir"** (abre en el último paso) y **"No recordar más"**.
  - **Máximo 3 días.**
  - "No recordar más" apaga el recordatorio, pero el icono sigue anclado con su aro.
- **Quitar el icono a mano** (clic derecho › "Quitar de la Barra") funciona como con cualquier app. La app sigue en Todas las apps.

## 10. Cuándo se abre Conoce Borealis
- **Sola, la primera vez**, a los ~2,6 s de llegar al escritorio desde "Tu PC está listo".
- **Desde Todas las apps**, siempre.
- **Ajustes › Sistema › BOREALIS › "Repetir la bienvenida"** abre **Conoce Borealis** desde el primer paso, con los checks borrados. No vuelve a la parte 1.
- **Futuro, no en la alfa:** después de una actualización con novedades que valga la pena contar, se abre sola tras reiniciar, con un grupo NOVEDADES primero. Se diseña cuando haya una.

## 11. Teclado, ratón y lector de pantalla
- "Enter" = botón principal. "Esc" = "Atrás", y no hace nada en el paso 1, en Preparando, en Tu PC está listo, en Tu fondo ni en Todo listo.
- Tab recorre los controles; en Conoce Borealis el lateral es lo primero. Las flechas mueven el foco en el lateral, las listas, las mezclas y el carrusel.
- Todo se puede hacer solo con teclado o solo con ratón. Nada que se toque mide menos de 44 px de zona activa.
- **Lector de pantalla:**
  - En la Bienvenida: "Paso <n> de 6. <título>. <subtítulo>".
  - En Conoce Borealis: "<título>. <n> de 10 hechos." Cada fila del lateral dice "hecho" o "pendiente".
  - Preparando anuncia "Preparando tu PC" y "Tu PC está listo".

## 12. Lite (LXQt)
- Mismos pasos y textos. Sin desenfoque: la ventana va al 94 % de opacidad. Cambios de paso con fundido de 120 ms.
- Escala sin animación: cambia de golpe.
- Fundido del fondo: 300 ms.
- Ilustraciones y animaciones de Conoce: imágenes quietas con fundido entre ellas.
- **Tu PC está listo sin confeti.**
- El aro de avance y el recordatorio de Aura funcionan igual.

## 13. Cómo se construye (para dev)
- **Las dos son apps propias en Qt 6 / QML** con los componentes del sistema de diseño y del kit de apps.
- **Bienvenida:**
  - Pasos 1 a 5 en la sesión de primer arranque (localed, timedated, NetworkManager, AccountsService).
  - Paso 6, Preparando y Tu PC está listo en la sesión de la persona.
- **Escala:** se escribe en `kscreen` (escala global); el cálculo de la "Recomendada" es el de KDE. En Lite, la escala de LXQt (`QT_SCALE_FACTOR` / DPI de Xft).
- **Conoce Borealis:**
  - Se instala como app normal (`.desktop` con su icono).
  - En el primer arranque se ancla a la Barra y se lanza con autostart de un solo uso.
  - **Estado** en `~/.config/borealis/conoce.json`: `{ "hechos": [...], "ultimo": "<paso>", "recordatorios": n, "no_recordar": bool, "terminado": bool }`.
  - **Al terminar:** desancla el icono (lo quita de los lanzadores de la Barra) y marca `terminado`.
  - **Recordatorio:** un servicio de usuario (systemd `--user` timer, o un chequeo al iniciar sesión) mira el estado y pide a Aura la notificación con dos acciones.
  - Fondo → Ajustes › Apariencia. Mezcla → `os-parche-color-enfasis.md`. Barra → Normal/Compacto. Iconos del escritorio → los de Plasma (`desktop` containment), los mismos interruptores que en Ajustes.
- **Puntos a probar y traer a diseño:**
  - que la escala se aplique en vivo sin parpadeo;
  - el tiempo real de Preparando;
  - que el aro del icono se vea bien en Normal y en Compacto;
  - que cambiar la mezcla repinte la app abierta sin reiniciarla.

## Para validar en la máquina virtual
- Instalar desde cero y recorrer todo con teclado solo, con ratón solo y con el lector de pantalla.
- Paso 6: cambiar entre las 3 opciones. La ventana crece y se encoge desde su centro, y la escala queda igual en el escritorio.
- "Tu PC está listo" → "Ir al escritorio": Aura saluda, el icono de Conoce Borealis está en la Barra y la app se abre sola.
- **Tu fondo:** el cambio se ve con fundido, sin corte.
- **Tu color:** elegir Venus cambia carpetas, botones, el lateral y el aro del icono.
- **Tu escritorio:** las tarjetas muestran los iconos antes de activarlos; al activarlos aparecen en el escritorio.
- Cerrar en "Aura": sale el aviso con los pasos que faltan, el icono sigue con su aro y al abrirlo vuelve a "Aura".
- Cambiar la fecha de la máquina virtual 4 días: el recordatorio sale 3 veces como máximo; "No recordar más" lo apaga.
- Terminar: "Todo listo, <nombre>" con los 3 sellos; "Empezar a usar Borealis" cierra, desancla y Aura avisa.
- Repetir la bienvenida desde Ajustes: abre Conoce Borealis desde el primer paso.
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
