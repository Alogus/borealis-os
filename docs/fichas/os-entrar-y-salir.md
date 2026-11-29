# Entrega a dev (Borealis OS): Entrar y salir · v1 (2026-11-28)

**Estado:** lista para dev. Ficha nueva.
**Prototipo (manda sobre el texto):** `docs/prototipos/entrar/prototipo.html` · https://claude.ai/artifact/CdVJHW7UWc9q82553JPbPG (arriba hay botones para saltar a cada pantalla).
**Decisiones:** `claude/os-decisiones-diseno.md` › "Parte 7 · Entrar y salir" y "Manual de marca aplicado al OS". Relacionadas: `os-parche-marca.md` (logo y animación), `os-centro-rapido.md` (fila de apagado), `os-aura.md` (saludos), `os-ajustes.md` (Mi perfil, Cuentas, Privacidad › Bloqueo).
**Medidas:** píxeles lógicos (lienzo 1280 × 720). Curvas: entrada `cubic-bezier(0.22,1,0.36,1)`, salida `cubic-bezier(0.4,0,0.2,1)`.

## ⚠️ Lenguaje
- "Inicio de sesión", "Bloqueo", "Apagar", "Reiniciar", "Suspender", "Cerrar sesión", "Invitado". Nunca "login", "greeter" ni "pantalla de bienvenida" (la Bienvenida es otra cosa).
- **Nada técnico en pantalla:** ni textos de arranque, ni nombres de kernel, ni "Fedora".

## 1. Qué cubre
Todo lo que pasa entre prender y usar el PC, y entre dejar de usarlo y apagarlo: **Arranque · Arranque con falla · Desbloquear disco · Inicio de sesión · Bloqueo · Antes de apagar · Apagando.**

## 2. Arranque
- Fondo **Night `#171519`**, el **isotipo de 150** al centro con la **animación de espera** (`os-parche-marca.md` § 4). Nada más: sin barra, sin textos.
- Pasa directo al Inicio de sesión (o a Desbloquear disco, si está cifrado).
- Esto **reemplaza** el logo que respira de la alfa 0.1 (nota 7 de dev).

## 3. Arranque con falla
- **Solo aparece si el arranque falla.** Fondo Night, isotipo quieto de 96, título **"Borealis no pudo iniciar"** (Gloock 30) y debajo, 16/500 blanco 72 %: **"Elige con "Arriba" y "Abajo" y pulsa "Enter". Tus archivos están a salvo."**
- Lista de 640 de ancho, filas de 48, radio 12, Montserrat 17/600; la elegida con fondo Lily al 22 % y texto blanco:
  1. **"Iniciar la versión anterior (0.6) · recomendado"** (elegida al entrar)
  2. **"Intentar de nuevo con la 0.7"**
- Pie 13/500 blanco 50 %: **"Si no eliges nada, en 10 s se inicia la versión anterior."**
- **Solo teclado.** Si el PC falla **3 veces seguidas**, vuelve solo a la anterior, sin preguntar.
- Al entrar después de volver, **Aura lo cuenta**: "Volviste a la 0.6" (en lugar del saludo).
- Los números de versión salen de la imagen instalada y de la anterior.

## 4. Desbloquear disco (solo si el disco está cifrado)
- Fondo Night, isotipo quieto de 96, título **"Desbloquea tu disco"** (Gloock 34), texto **"Es la clave del disco, la que elegiste al instalar. No es la de tu sesión."** (16/500 blanco 72 %) y el **campo** (§ 5).
- Placeholder **"Clave del disco"**. Error: mismo comportamiento que § 5.
- Al acertar: el isotipo con la animación de espera y sigue al Inicio de sesión.
- Simple a propósito: sale antes de que cargue el sistema.

## 5. Inicio de sesión
- **Fondo:** el fondo de bloqueo de la persona (Ajustes › Apariencia), **desenfocado** (22 px), oscurecido al 62 % y escalado a 1.04.
- **Arriba al centro** (y 26): hora y fecha, 16/600, blanco 85 %: "9:40 a. m. · Sáb 28 Nov" (formato de la región).
- **Centro:** avatar de 120 con aro degradado de 3 px · nombre en **Gloock 40** · campo **"Contraseña o PIN"** **ya enfocado** (basta escribir y "Enter").
- **El campo:** 340 × 52, radio completo, fondo `rgba(23,21,25,.78)` + desenfoque 14, borde 1 px blanco 14 %, texto 17/600; botón circular a la derecha con la flecha en Night sobre blanco (entrar).
- **Debajo, a 22:** las **otras personas** del PC (avatar 48 + nombre 13/600) e **Invitado** (si está encendido en Ajustes › Cuentas). Clic → esa persona pasa al centro.
- **Invitado:** en lugar del campo, botón **"Entrar como invitado"** y debajo **"Al salir, se borra lo que hiciste."** Su avatar es el isotipo blanco sobre `#3C3448`.
- **Esquinas abajo** (a 20 del borde; pastillas de 44, radio completo, fondo Night 70 % + desenfoque, 14/600 con icono de 20):
  - Izquierda: **Accesibilidad** (los mismos interruptores de la Bienvenida: texto grande, alto contraste, lector de pantalla, teclado en pantalla) · **teclado** ("ES"; cambia la distribución, por si la contraseña tiene símbolos).
  - Derecha: **Suspender · Reiniciar · Apagar** (directos: aquí no hay apps abiertas que cuidar).
- **La última persona que entró sale primero.**

### Errores
- Contraseña errada: **el campo se sacude** (360 ms) y sale en Melon, debajo: **"Esa no es. Inténtalo otra vez."** El campo se vacía.
- **"Mayúsculas activadas"** en Melon mientras estén activas.
- **Espera creciente:** 3 intentos fallidos = **30 s** · 5 = **5 min** · 6 = **10 min** · y se duplica con cada intento más. Mensaje: **"Demasiados intentos. Espera <tiempo>."**; el campo queda apagado mientras tanto.

### Al entrar
- El escritorio aparece con **Enfoque al revés** y **Aura saluda** según la hora ("Buenos días, Andrés"), como dice `os-aura.md` § 12.

## 6. Bloqueo
- Se bloquea con **tecla del logo + "L"**, por inactividad (por defecto 5 min; se podrá cambiar cuando llegue Ajustes › Energía), al cerrar la tapa, o con **Bloquear** del Centro rápido.
- **En reposo:** el fondo de bloqueo **nítido**; al centro la **hora en Gloock 150** con "a. m." 26/600, la **fecha** 22/600 debajo, y una pastilla **"3 avisos · entra para verlos"** con campana (se cuentan, no se leen). Abajo: **"Pulsa cualquier tecla o haz clic para entrar"** (15/600, blanco 80 %).
- **Qué se ve de los avisos** lo decide la persona: Ajustes › Privacidad y seguridad › BLOQUEO › "Avisos en la pantalla de bloqueo": **Solo cuántos** (predeterminado) · Con contenido · Ninguno.
- **Al tocar una tecla o hacer clic** (500 ms, curva de entrada): el fondo se desenfoca, **la hora sube y se encoge** (a 64), la fecha a 15, y aparecen **avatar 96, nombre Gloock 30 y el campo** (mismo diseño de § 5). Debajo: **"Entrar con otra persona"** (va al Inicio de sesión; esta sesión sigue abierta y bloqueada).
- Esquinas: Accesibilidad y teclado a la izquierda; **solo Apagar** a la derecha.
- **"Esc" o 20 s sin escribir** vuelven a la hora grande.
- Al entrar: Aura saluda corto, **"Hola de nuevo, <nombre>"**.

## 7. Apagar, reiniciar y cerrar sesión
- Se piden desde la **fila de apagado del Centro rápido**, que ya confirma en su fila (`os-centro-rapido.md` § 4).
- **"Antes de apagar"** (o "Antes de cerrar sesión") **solo si hay apps con cambios sin guardar**; si no, se apaga de una.
  - Fondo del escritorio desenfocado; ventana de 520, radio 28, fondo Night 92 %, borde 1 px blanco 14 %, sombra de modal; título Gloock 28; **"Estas apps tienen cambios sin guardar:"**; una fila de 52 por app (su propio icono, nombre 15/700, documento 14/500 blanco 65 %, botón **"Ver"**).
  - Botones: **"Cancelar"** (con el foco) · **"Apagar igual"** (o "Cerrar sesión igual"). "Esc" cancela.
  - **"Ver"** cancela y trae esa app al frente para guardar.
- **Si hay una actualización lista**, el botón principal dice **"Actualizar y apagar"**: no hay que esperar, se aplica al prender.

## 8. Apagando
- Sobre el fondo desenfocado: isotipo de 130 con la **animación de espera** y **"Hasta pronto, <nombre>"** (Gloock 40). Luego, negro.
- Al reiniciar: lo mismo, sin el nombre.

## 9. Teclado y lector de pantalla
- Todo se hace solo con teclado. Inicio de sesión: el foco empieza en el campo; Tab recorre personas y esquinas.
- Lector: "Inicio de sesión. Andrés. Contraseña o PIN." · Error: "Esa no es. Inténtalo otra vez." · Bloqueo: "Bloqueado. 9:40. 3 avisos."
- Accesibilidad se puede abrir desde el Inicio de sesión y el Bloqueo, antes de entrar.

## 10. Lite (LXQt)
- Mismo Inicio de sesión (el mismo tema). Bloqueo con el mismo diseño, **sin desenfoque** (fondo oscurecido al 80 %) y con fundidos de 120 ms en lugar del movimiento de la hora. Logo: solo fundido.

## 11. Cómo se construye (para dev)
- **Arranque y Desbloquear disco:** tema propio de **Plymouth** (también pide la clave del disco). Animación según `os-parche-marca.md` § 4.
- **Arranque con falla:** el menú de arranque del sistema (GRUB) con nuestro fondo, tipografía y la lista; **volver solo tras 3 fallos** con el contador de arranques de bootc/rpm-ostree (**greenboot** o equivalente). Probar que no se vean textos técnicos.
- **Inicio de sesión:** tema propio en QML del gestor de inicio de sesión de Plasma (SDDM o el que use la versión de Plasma); el mismo en Lite.
- **Bloqueo:** tema del bloqueo de Plasma (KScreenLocker) en QML. En Lite, el bloqueo de LXQt con nuestro diseño.
- **Espera creciente:** `pam_faillock` da una espera fija; la escalera (30 s → 5 min → 10 min → doble) necesita una regla propia. Si no se logra igual, traer a diseño.
- **Antes de apagar:** el gestor de sesión de Plasma ya pregunta a las apps si pueden cerrarse; nuestro diálogo lo reemplaza. **Solo las apps que avisan** (la mayoría de KDE y GTK) pueden aparecer en la lista: anotar cuáles no.
- **Invitado:** cuenta temporal que se borra al salir.
- **Puntos a probar y traer a diseño:** la animación del logo en Plymouth sin saltos; el paso de Desbloquear disco al Inicio de sesión sin parpadeo; que el campo tenga el foco al aparecer; volver a la versión anterior tras 3 fallos en la máquina virtual.

## Para validar
- Prender: arranque → Inicio de sesión con el campo enfocado → escritorio con saludo.
- Contraseña errada 3 veces: sacudida, mensaje y 30 s de espera.
- Bloquear con tecla del logo + "L", ver la cuenta de avisos, entrar: "Hola de nuevo".
- Apagar con un documento sin guardar: sale "Antes de apagar" con el foco en "Cancelar".
- Entrar como Invitado y salir: no queda nada.
- Forzar un arranque fallido: sale el menú y luego "Volviste a la 0.6".
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
