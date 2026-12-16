# Entrega a dev (Borealis OS): Teclado en pantalla · v1 (2026-12-04)

**Estado:** aprobada por Andrés (2026-12-04), incluida la activación de § 2. **Va de último en la fila de dev.**
**Prototipo (manda sobre el texto):** `docs/prototipos/teclado/prototipo.html` · https://claude.ai/artifact/WevpDR2MhCuJSuvv7TLjZt
**Viene de:** el teclado de Borealis del launcher (`TextEntryView`, `claude/decisiones-diseno.md` › "Teclado de Borealis"): misma distribución en español con ñ, teclas redondeadas en blanco 10 %, "Listo/Intro" con el degradado y texto Night, sugerencias, navegación circular. Lo que cambia para el PC: no es pantalla completa sino un panel abajo, se usa con el dedo y el ratón, y no tapa lo que escribes.
**Medidas:** píxeles lógicos (lienzo 1280 × 720). Curvas: entrada `cubic-bezier(0.22,1,0.36,1)`, salida `cubic-bezier(0.4,0,0.2,1)`.

## 1. Qué es
Un teclado para pantallas táctiles (portátiles 2 en 1, tabletas, pantallas táctiles) y para quien no puede usar un teclado físico. Escribe en cualquier app (nuestras y de terceros).

## 2. Dónde se activa (aprobado)
Ajustes › Accesibilidad › MOVERSE › **"Teclado en pantalla"**: **Automático** (predeterminado) · Siempre · Solo a mano.
- **Automático:** sale solo **al tocar un campo de texto con el dedo** y no hay teclado físico conectado. Con ratón no sale (casi siempre hay teclado). Si conectas un teclado físico, deja de salir solo.
- **Siempre:** sale al enfocar cualquier campo, con dedo o ratón.
- **Solo a mano:** nunca sale solo.
- **Icono de teclado en la píldora de la Barra** (a la izquierda de wifi): abre y cierra el teclado a mano en cualquier modo. Aparece **solo si el equipo tiene pantalla táctil o si el modo no es Automático** (en un PC de escritorio sin táctil no ocupa espacio). Abierto: fondo del color de énfasis al 30 %.
- **Atajo:** "Logo" + "Ctrl" + "K".
- **Inicio de sesión y bloqueo:** el botón de la esquina "Accesibilidad y teclado" lo abre (para escribir la contraseña sin teclado físico). Ahí siempre acoplado.
- No va en el Centro rápido (su cuadrícula de 6 botones es para conexiones y energía).

## 3. Acoplado (el predeterminado)
- Panel de todo el ancho, pegado abajo: fondo `rgba(23,21,25,0.9)` + desenfoque 14, borde de arriba 1 px blanco 14 %, **radio 24 arriba**. Relleno 10 arriba, 14 abajo.
- **Mientras está abierto, la Barra se esconde** (como "Se esconde sola") y vuelve al cerrarlo: en 720 de alto no caben los dos.
- **La ventana con el campo sube** lo necesario para que el campo quede a la vista (nunca debajo del teclado); al cerrar, vuelve a su lugar. Las ventanas maximizadas se acortan hasta el borde del teclado.
- Contenido centrado, ancho máximo **1000**:
  - **Manija** 44 × 5, blanco 30 % (arrastrar hacia abajo lo cierra; doble clic: acoplado ↔ flotante).
  - **Sugerencias**: fila de 38, hasta 3, la primera en 700; separadores de 1 px. Se calculan **en el PC** con el idioma del teclado; **nada de lo que escribes sale a internet** y no se guarda historial fuera del equipo.
  - **Teclas**: 4 filas de **48** de alto, **8** entre teclas y filas, **radio 16**, fondo blanco 10 %; letras **Montserrat 20, grosor de contenido** (sigue "Grosor del texto"); teclas de función en 14/600 y fondo blanco 6 %.
- Distribución (español latinoamericano):
  - `q w e r t y u i o p ⌫`
  - `a s d f g h j k l ñ Intro`
  - `⇧ z x c v b n m , . ⇧`
  - `?123 · ☺ · espacio (5 de ancho) · idioma (ES) · esconder`
  - **?123:** `1–0 ⌫` / `@ # $ % & - + ( ) / Intro` / `=\< * " ' : ; ! ? ¿ ¡ ⇧` / `ABC ☺ espacio ES esconder`.
- **Intro** con el degradado Borealis y texto Night 700 (como "Listo" del launcher). Si la app pide otra acción, el texto cambia: "Buscar", "Ir", "Enviar", "Siguiente".

## 4. Flotante
- Más pequeño para no tapar: **640** de ancho, radio 28, borde 1 px blanco 16 %, sombra de ventana activa; teclas de **40**, 6 entre ellas, radio 14, letras 17.
- Se mueve arrastrando la manija; **la Barra queda a la vista** y la ventana no se mueve.
- Recuerda su lugar.

## 5. Comportamiento de las teclas
- **Color de énfasis del sistema** (Ajustes › Apariencia, igual que en Archivos): **tecla presionada** con fondo de su color al 38 % y escala 0.96 (100 ms); **burbuja** de 56 × 62 encima (con el dedo, no con ratón), fondo `#2A2430`, borde 1 px de su color al 65 %, letra en 28; **⇧ activo** al 34 %; **tilde elegida** al 38 %; **cursor** e **icono de la Barra** abierto en su color. **Intro** conserva el degradado Borealis.
- **Mantener 420 ms una letra con variantes:** menú de **tildes** encima (fondo `#2A2430`, radio 20, botones 46 × 50): a → á à ä â · e → é è ë ê · i · o · u (+ ü) · n → ñ · c → ç · ? → ¿ · ! → ¡. La primera va marcada con el color de énfasis; deslizar o tocar elige.
- **⇧:** un toque = la siguiente letra en mayúscula; doble toque = mayúsculas fijas (icono relleno, fondo del color de énfasis al 34 %). Mayúscula automática al empezar un campo y después de ". ".
- **Espacio:** doble espacio pone ". ". Deslizar el dedo sobre el espacio mueve el cursor.
- **⌫:** mantener borra seguido, primero letras y luego palabras.
- **☺:** panel de emojis dentro del teclado, con búsqueda.
- **ES:** cambia entre las distribuciones elegidas en Ajustes › Sistema › Idioma y región.
- **Esconder** (o "Esc", o tocar fuera de un campo): baja en 260 ms.
- Sonido de clic del sistema (Ajustes › Apariencia › Clics) y vibración donde exista.

## 6. Movimiento
- Abrir: sube desde abajo, **320 ms** con la curva de entrada; la ventana sube a la vez. Cerrar: **260 ms** con la curva de salida. Flotante: fundido + 12 px.
- "Reducir movimiento": aparece y se va con fundido de 120 ms.

## 7. Lector y teclado físico
- Cada tecla se anuncia ("q", "Mayúsculas", "Borrar", "Intro", "Espacio"). Los menús de tildes y emojis se recorren con flechas.
- El teclado en pantalla nunca toma el foco de la app: el cursor sigue en el campo.

## 8. Lite (LXQt)
Solo acoplado, sin desenfoque (fondo 96 %), sin burbuja ni animación (fundido 120 ms). Activación igual.

## 9. Cómo se construye (para dev)
- En Plasma 6 (Wayland), el teclado en pantalla es un **método de entrada** del sistema: **plasma-keyboard** (Qt Virtual Keyboard) o **Maliit**; KWin ya sabe mostrarlo al tocar un campo y **acortar las ventanas** para dejarle espacio. Usar uno de ellos con **nuestro estilo en QML** (Qt Virtual Keyboard tiene estilos personalizables), no escribir uno desde cero. Dev elige y lo justifica.
- Apps GTK y navegadores: por el protocolo de método de entrada de Wayland (text-input). Anotar las que no lo pidan solas.
- Sugerencias: el diccionario local del motor (Hunspell o el de Qt Virtual Keyboard) en el idioma elegido; sin red.
- Inicio de sesión y bloqueo: el mismo teclado dentro del tema de SDDM y del bloqueo (Qt Virtual Keyboard ya se usa ahí en Plasma).
- **Puntos a probar y traer a diseño:** que el campo nunca quede tapado; apps que no lo abren solas; tildes con pulsación larga; rendimiento del desenfoque.

## Para validar
- En un equipo táctil, tocar el buscador de Archivos: sale el teclado, la Barra se esconde y el campo queda visible; escribir "café" con la pulsación larga en la e.
- Con ratón en Automático: no sale; el icono de la Barra lo abre.
- Flotante: moverlo, cerrar, abrir de nuevo en el mismo lugar.
- Escribir la contraseña en el inicio de sesión solo con el teclado en pantalla.
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
