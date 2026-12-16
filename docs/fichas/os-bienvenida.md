# Entrega a dev (Borealis OS): Bienvenida · v2.1 (2026-12-16)

**Estado:** lista para dev (paso 8 de la fila). **v2.1 = v2 del 2026-11-29 revisada por diseño** con lo decidido después: grosor del texto, fondos nuevos, teclado en pantalla y color de énfasis. Reemplaza a la v1 del 2026-11-11.
**Prototipo (manda sobre el texto, salvo en lo marcado 🆕, donde manda esta ficha):** `docs/prototipos/bienvenida/prototipo.html` · https://claude.ai/artifact/QG1wDdh2Tm6PCVwvJ46acL (arriba hay botones para saltar a cada pantalla).
**Decisiones:** `claude/os-decisiones-diseno.md` › "Parte 6 · Bienvenida" (dos rondas) y "Manual de marca aplicado al OS". Hereda del launcher: `entregas/onboarding-conoce-borealis.md`, `entregas/onboarding-v2-y-qa.md`.
**Relacionadas:** `os-entrar-y-salir.md` (lo que pasa antes y después), `os-aura.md` (saludo), `os-parche-marca.md` (logo y animación), `os-parche-proporciones.md` (Normal y Compacto).
**Medidas:** lienzo 1280 × 720 en píxeles lógicos. Curvas: entrada `cubic-bezier(0.22,1,0.36,1)`, salida `cubic-bezier(0.4,0,0.2,1)`.

## 🆕 Qué cambió desde la v2 (2026-11-29)
1. **Grosor del texto** (`os-parche-grosor-texto.md`): los textos que la v2 tenía en 500 pasan a **400** (contenido); botones en **600**; títulos de Montserrat en **700**. Gloock no cambia. La Bienvenida **sigue el ajuste "Grosor del texto"** desde que la persona lo elige en Accesibilidad (paso 1).
2. **Accesibilidad (paso 1) suma "Texto en negrita"**: pone el grosor en Negrita para todo el sistema. Quien lo necesita, lo necesita desde el primer paso.
3. **Teclado en pantalla** (`os-teclado-en-pantalla.md`): viene en **Automático** desde el primer arranque. En un equipo táctil sin teclado físico, tocar un campo (ciudad, nombre, contraseña, red) abre el teclado acoplado y la ventana sube para que el campo no quede tapado.
4. **Fondos nuevos** (`os-fondos-pantalla.md` v2): el paso 7 y el fondo de la Bienvenida usan el paquete nuevo, no los del launcher (§ 3 › 7).
5. **Color de énfasis:** la Bienvenida no pregunta la mezcla; todo se ve en **Borealis** (la predeterminada), como en el prototipo (`os-parche-color-enfasis.md` § 6).
6. **Errores:** siguen en Melon, como el inicio de sesión. Nada de esto usa la ventana "Confirma que eres tú": la cuenta se crea aquí mismo.

## ⚠️ Lenguaje
- Se llama **"Bienvenida"** (nunca "asistente", "configuración inicial" ni "OOBE"). "Ajustes", nunca "Configuración". Tutear, frases cortas.
- Con teclado, el atajo va entre comillas junto a la acción: **"Enter" · Siguiente**.

## 1. El flujo de primer uso, completo
Lo que ve una persona desde que prende el PC recién instalado hasta su escritorio:

| # | Pantalla | Dónde corre |
|---|---|---|
| 1 | **Bienvenida** | Sesión de primer arranque |
| 2 | **¿Dónde estás?** (ciudad → idioma, teclado y hora) | Sesión de primer arranque |
| 3 | **¿Cómo te llamamos?** (nombre y avatar) | Sesión de primer arranque |
| 4 | **Conéctate a internet** | Sesión de primer arranque |
| 5 | **Protege tu PC** (contraseña o PIN) → **se crea la cuenta** | Sesión de primer arranque |
| 6 | **Tu privacidad, primero** | **Sesión de la persona** |
| 7 | **Elige tu fondo** | Sesión de la persona |
| 8 | **¿Qué tamaño te queda mejor?** | Sesión de la persona |
| — | **Preparando tu PC** → "Tu PC está listo." | Sesión de la persona |
| — | **Conoce Borealis OS** (4 pantallas) | Sesión de la persona |
| — | **Apoya a Borealis** | Sesión de la persona |
| — | **Todo listo** (celebración) → escritorio con el saludo de Aura | Sesión de la persona |

- **Antes de esto:** el instalador (y el disco cifrado, si se eligió). **Después:** el escritorio; los arranques siguientes van por `os-entrar-y-salir.md`.
- **El paso entre las dos sesiones no se ve:** mismo fondo aurora y la ventana en su lugar.
- **Los pasos 1 a 5 no se pueden saltar** (sin ellos no se puede usar el PC). El 7 tiene "Usar el predeterminado". Conoce tiene "Saltar recorrido".

## 2. El molde de cada paso (1 a 8)
- **Fondo:** 🆕 el **fondo predeterminado del sistema** (mientras Andrés elige el definitivo, **Cortinas**); desde el paso 7, el fondo elegido.
- **Ventana:** 960 × 608 centrada (160, 56); radio 28; fondo `rgba(23,21,25,.78)` + desenfoque 24; borde 1 px blanco 14 %; sombra **`0 18px 44px rgba(0,0,0,.4)`** (más suave que la de la v1, igual que el ajuste de Ajustes); relleno 30 48 28.
- Arriba: **8 puntos** (8 × 8; el actual se alarga a 26 con el degradado; los hechos en blanco 70 %).
- **Título** Gloock 40, centrado. **Subtítulo** 19/400 blanco 78 %, centrado, máx. 640.
- **Pie:** "Atrás" (secundario; no aparece en el paso 1) a la izquierda · pastilla **"Enter" · <acción>** al centro, solo si la persona usa el teclado · botón principal a la derecha.
- **Cambio de paso:** el contenido sale bajando 12 px con fundido (200 ms, salida) y el nuevo entra subiendo 12 px (380 ms, entrada). La ventana no se mueve.

## 3. Los pasos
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

### 6 · Tu privacidad, primero
- Subtítulo **"No hay casillas que desmarcar: Borealis no tiene nada que espiar."**
- Tres tarjetas (260 de ancho, radio 20, icono de 30 en Lily, Peach, Melon): **Sin rastreadores** · "Borealis no mide lo que haces ni lo envía a nadie." · **Sin cuentas obligatorias** · "Tu PC es tuyo. No necesitas registrarte en nada." · **Te avisamos** · "Aura te muestra cuándo una app usa tu cámara, tu micrófono o tu ubicación."
- Botón principal: **"Entendido"**.

### 7 · Elige tu fondo
- Subtítulo **"Puedes cambiarlo cuando quieras en Ajustes › Apariencia."**
- Carrusel: la tarjeta central con borde degradado y las vecinas a los lados; flechas; nombre debajo (18/700).
- 🆕 **Fondos (7, del paquete nuevo):** **el predeterminado primero**, luego **Borealis · Borealis · Aurora · Cortinas** y las 4 bases en la mezcla Borealis: **Aurora · Luces · Estela · Horizonte**. Las variantes por mezcla y las de logo quedan para Ajustes › Apariencia (7 es suficiente para elegir sin cansarse). Miniaturas: el `screenshot.png` de cada paquete.
- **Enfocar = ver:** el fondo detrás de la ventana cambia al instante.
- Bajo el pie: **"Usar el predeterminado"** (🆕 el que defina Andrés; mientras tanto, Cortinas).
- 🆕 Debajo del carrusel (13/400, blanco 55 %): **"Hay más fondos en Ajustes › Apariencia."**

### 8 · ¿Qué tamaño te queda mejor?
- Subtítulo **"Así se ven la hora, arriba, y la barra de tus apps, abajo. Puedes cambiarlo después en Ajustes."**
- Dos miniaturas del escritorio (330 de ancho) con el fondo elegido: **Normal** ("Cómodo en pantallas grandes") · **Compacto** ("Deja más espacio en pantallas pequeñas"). Sin nombrar a Aura ni a la Barra.
- **Viene elegido Compacto si el ancho lógico de la pantalla es menor a 1440** (portátiles con escala alta); si no, Normal.

## 4. Preparando tu PC
- Sin ventana, sobre el fondo elegido oscurecido: **isotipo de 130 con la animación de espera**, **"Preparando tu PC"** (Gloock 52), **"Estamos aplicando lo que elegiste."** (20/400), barra de 520 × 8 con el degradado y una frase que cambia (entra subiendo 10 px):
  1. **Acomodando tus apps…**
  2. **Trayendo el clima de <ciudad>…** (sin conexión: "Dejando todo a tu gusto…")
  3. **Poniendo tu nombre en la puerta…**
  4. **Encendiendo la aurora…**
- **La carga es real:** idioma, teclado, accesibilidad, tamaño, apps fijadas por defecto, clima (si hay conexión y ciudad), fondo y su versión desenfocada, Flathub listo. **Mínimo 4,2 s**; si tarda más, la barra espera en 90 %.
- Al terminar: círculo con el degradado y check · **"Tu PC está listo."** · **"Ahora, lo mejor."** · 1,7 s y pasa sola a Conoce.

## 5. Conoce Borealis OS
- En la ventana. Arriba, **4 segmentos** de 120 × 6. **El degradado recorre los 4 como un solo conjunto** (cada segmento muestra su parte del mismo degradado); el actual se llena en 450 ms.
- **La persona avanza cuando quiere** (ya no pasa sola). Etiqueta **"CONOCE BOREALIS · <n> DE 4"** (13/700 Lily), título Gloock 38, texto 17/400, zona de animación 640 × 240 con el fondo elegido y una **Barra de Borealis en miniatura** (logo, apps y la píldora de Wi‑Fi, sonido y batería).
- Pie: "Atrás" · "Siguiente" (en la 4: **"Continuar"**). Debajo: **"Saltar recorrido"** (va a Apoya).

| # | Título | Texto | Animación (en bucle) |
|---|---|---|---|
| 1 | Aura te cuenta lo que pasa | La hora, tus avisos y lo que suena viven aquí. Haz clic para verla completa. | Aura con la hora recibe un aviso de una persona en su línea y vuelve a la hora (6 s). |
| 2 | Tus apps, a la mano | Con el "+" de la Barra fijas tus favoritas. Clic derecho sobre una para moverla o quitarla. | Sobre una cuadrícula de apps, **3 apps** aparecen una tras otra en la Barra **en el lugar del "+"** (sin vuelo); luego se reinicia (9 s). |
| 3 | Escribe y encuentra | Pulsa la tecla del logo y escribe: apps, ajustes y archivos aparecen al instante. | **Todas las apps** (buscador arriba, cuadrícula, Barra abajo); se escribe "fon" y aparecen **Fondo del escritorio** (Ajuste) · **Fondos de viaje** (Carpeta) · **Fonoteca** (App) (7 s). |
| 4 | Siempre puedes volver | Si algo deja de funcionar tras actualizar, vuelve a como estaba en Ajustes › Sistema. | Tres momentos: **"Actualizaste a la 0.7 · y algo dejó de funcionar"** con el botón "Volver a la versión anterior" → **"Reiniciando en la 0.6…"** con barra → **"Volviste a la 0.6 · Tus archivos, apps y ajustes siguen igual."** (9 s). |

## 6. Apoya a Borealis
- Igual que el launcher: título con corazón que late (Peach), **"Borealis es gratis y vive de donaciones voluntarias. Escanea el código o abre el enlace."**, QR con aro que gira y corazones que suben, **GITHUB SPONSORS** + **github.com/sponsors/Alogus** (clic abre el navegador), y tres tarjetas: **Es voluntario** · "Tú decides si apoyar y cuánto." · **No desbloquea nada** · "Borealis es igual para todos." · **Ayuda a que siga** · "Tiempo y mejoras para Borealis."
- Pie: "Atrás" · "Siguiente".

## 7. Todo listo
- Sobre el fondo oscurecido: tres pantallas (la central con **el escritorio en miniatura**: Aura con "Buenos días, <nombre>" y la Barra; las de los lados inclinadas ±8° con otros fondos) · **"Todo listo"** (Gloock 52) · **"Ya puedes empezar a usar tu PC. Disfruta Borealis."** · botón **"Empezar"**.
- **Confeti y serpentinas iguales a los del launcher** (misma física de `Confetti.java`): **cañones a los 0,5 s** (90 papeles + 10 serpentinas desde las esquinas de abajo); **a los 2,7 s, lluvia** desde arriba (110) **+ otra ronda de cañones** (80 + 8). Colores Lily, Peach, Melon, blanco y amarillo suave. Los números exactos están en el prototipo.
- **"Empezar"** → el escritorio aparece con **Enfoque al revés** y **Aura saluda** ("Buenos días, <nombre>"), luego vuelve a la hora (`os-aura.md` § 12).

## 8. Repetir la bienvenida
- Ajustes › Sistema › BOREALIS › "Repetir la bienvenida": muestra **6 · Privacidad, 7 · Fondo, 8 · Tamaño, Conoce y Apoya** (no vuelve a crear la cuenta ni a pedir la ciudad). Termina en Todo listo.

## 9. Teclado, ratón y lector de pantalla
- "Enter" = botón principal; "Esc" = "Atrás" (en el paso 1, en Preparando y en Todo listo no hace nada); Tab entre controles; flechas en listas y carruseles.
- Todo se hace solo con teclado o solo con ratón. Nada que se toque mide menos de 44 px.
- Lector: "Paso <n> de 8. <título>. <subtítulo>". Preparando anuncia "Preparando tu PC" y "Tu PC está listo". Los errores se leen al aparecer.

## 10. Lite (LXQt)
- Mismos pasos y textos. Sin desenfoque (ventana al 94 %). Cambios de paso con fundido de 120 ms.
- Ilustraciones y Conoce: imágenes quietas con fundido entre ellas. Logo: solo fundido.
- **Todo listo sin confeti** (solo el mensaje y el botón), para no cargar PCs viejos.

## 11. Cómo se construye (para dev)
- **App propia en Qt 6 / QML**, la misma en Plasma y LXQt, con los componentes del sistema de diseño.
- **Pasos 1 a 5** en una **sesión especial de primer arranque** (como la configuración inicial de KDE): idioma y teclado con localed, zona horaria con timedated, red con NetworkManager, cuenta local con AccountsService. La lista de ciudades va dentro del sistema (sin internet).
- Al terminar el paso 5 se entra solo a la sesión de la persona; **del 6 en adelante corre en su sesión**, para que lo que elija quede en su perfil. Sin parpadeo entre las dos.
- Tamaño elegido → el ajuste de Ajustes › Escritorio y Barra › Tamaño (Normal · Compacto). Fondo → Ajustes › Apariencia. Ciudad → la ubicación del clima de Aura (sin ciudad, el clima queda apagado).
- **Puntos a probar y traer a diseño:** el salto entre las dos sesiones sin parpadeo; tiempo real de Preparando en la máquina virtual; que cambiar el idioma en el paso 2 cambie todos los textos al instante; el atajo del lector de pantalla.

## Para validar en la máquina virtual
- Instalar desde cero y recorrer todo con teclado solo, con ratón solo y con el lector de pantalla.
- Elegir "São Paulo" en el paso 2: idioma, teclado y hora cambian.
- 🆕 Encender "Texto en negrita" en el paso 1: toda la Bienvenida (y luego el sistema) pasa a Negrita al instante.
- 🆕 En una máquina virtual con pantalla táctil y sin teclado: tocar el campo del nombre abre el teclado en pantalla y la ventana sube.
- 🆕 El paso 7 muestra los 7 fondos del paquete nuevo y "Usar el predeterminado" pone el que esté definido.
- Seguir sin conexión: nada se rompe (clima, Tienda) y Preparando dice "Dejando todo a tu gusto…".
- Contraseña corta, contraseñas distintas y PIN de 3 números: salen sus errores.
- En una pantalla de 1280 de ancho lógico, el paso 8 trae Compacto elegido.
- Repetir la bienvenida desde Ajustes.
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
