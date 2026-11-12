# Borealis OS · Arquitectura de información (2026-11-11)

Estado: **APROBADA por Andrés el 2026-11-11.** Actualizada el mismo día con **Aura**. Resumen de decisiones en `os-decisiones-diseno.md`.

---

## 1. Idea guía

Borealis OS es **el launcher hecho escritorio**. La persona que ya conoce Borealis en su TV reconoce todo:
- **Apps fijadas** del Home → **la Barra** (mismo "+", mismo modo fijar "Tus apps a la mano").
- **La píldora del Home** (hora, clima, fecha) → **Aura**, que además cuenta todo lo que pasa en el PC.
- **Todas las apps** → se abre desde la Barra a pantalla completa con blur (mismas distribuciones y formas).
- **Ajustes** → app propia a pantalla completa, columna + panel, Mi perfil primero, Apoya a Borealis al final.
- **Onboarding** → Bienvenida con el mismo orden: configurar → mostrar → pedir apoyo → celebrar.
- **Transición Enfoque**, enfocar = ver, las cosas viajan, subpanel que crece, voz cálida.

Cuatro reglas de arquitectura:
1. **Todo sale de la Barra o de Aura.** Desde ellas se llega a cualquier superficie en un clic o una tecla.
2. **Aura = lo que pasa. Centro rápido = lo que controlas.** Avisos, actividad y privacidad en Aura; wifi, sonido, brillo y batería en el Centro rápido.
3. **Menos lugares que recordar.** Si dos cosas se usan juntas, viven juntas (búsqueda dentro de Todas las apps; avisos dentro de Aura).
4. **Lite y completo tienen el mismo mapa.** Lite corre sobre LXQt y quita funciones y efectos, pero nunca cambia dónde están las cosas ni cómo se llaman.

---

## 2. Mapa de superficies

### 2.1 Recorrido de arranque (de prender el PC al escritorio)

```
Arranque (logo que respira)
  └─ [si el disco está cifrado] Desbloquear disco
      └─ Primera vez: Bienvenida (onboarding)  ──►  Escritorio
      └─ Siempre después: Inicio de sesión  ──►  Escritorio (Aura saluda)
Escritorio ── inactividad / tecla del logo + L ──► Pantalla de bloqueo ──► Escritorio
```

### 2.2 Superficies y cómo se llega a cada una

| # | Superficie | Qué es para la persona | Se llega desde |
|---|---|---|---|
| 1 | **Arranque** | El logo de Borealis respirando mientras el PC prende. Si algo falla, ofrece "Iniciar la versión anterior". | Prender el PC |
| 2 | **Desbloquear disco** | Solo si eligió cifrar el disco: pide la clave del disco. | Arranque |
| 3 | **Inicio de sesión** | Elegir quién entra (avatar + nombre) y escribir su contraseña o PIN. | Arranque |
| 4 | **Pantalla de bloqueo** | Hora grande, fecha, fondo aurora, avatar. Mismo diseño que Inicio de sesión. | Inactividad, tecla del logo + L, cerrar la tapa |
| 5 | **Escritorio** | El fondo y los widgets (Reloj, Clima). | Al entrar |
| 6 | **Aura** | La píldora de Borealis. Ver sección 2.4. | Siempre visible (arriba o en la Barra), tecla del logo + N |
| 7 | **Barra** | Abajo, flotante. Logo (abre Todas las apps) + apps fijadas + "+". A la derecha: Aura cuando baja, y el Centro rápido. | Siempre visible |
| 8 | **Todas las apps** (+ búsqueda) | Pantalla completa con blur: arriba el campo de búsqueda, abajo la cuadrícula (primera fila = apps fijadas). Escribir ya busca apps, archivos y ajustes. | Logo de la Barra, tecla del logo |
| 9 | **Centro rápido** | Panel que crece desde la esquina de la Barra: wifi, Bluetooth, sonido, brillo, batería. Solo controles. | Esquina derecha de la Barra |
| 10 | **Ventanas y Vista general** | Ventanas con diseño Borealis. La Vista general muestra todas las ventanas abiertas y los Espacios. | Tecla del logo + Tab, gesto de 3 dedos arriba, esquina |
| 11 | **Archivos** | App propia: explorar carpetas, discos y la Papelera. | App fijada por defecto, Todas las apps |
| 12 | **Tienda** | App propia sobre Flathub: instalar y actualizar apps y recetas de programas de Windows. Cada ficha muestra permisos. | App fijada por defecto, Todas las apps |
| 13 | **Puente** | El lugar para abrir programas .exe: mis programas, abrir un .exe, permisos de cada programa. | Doble clic en un .exe, Tienda, Todas las apps |
| 14 | **Ajustes** | App propia, a pantalla completa con Enfoque (como el launcher), columna + panel. "Esc" vuelve. | Centro rápido (engrane), Todas las apps, clic derecho en el escritorio |
| 15 | **Bienvenida** | Onboarding del primer arranque. Se repite desde Ajustes › Sistema. | Primer arranque |
| 16 | **Modo TV** | *Lugar reservado.* Experiencia tipo launcher a pantalla completa. | (Más adelante) Todas las apps |

### 2.3 La Barra

```
[ ✦ logo ] [ app ][ app ][ app ][ + ] · [ abiertas sin fijar ]   [ Aura: 10:42 · mié 11 ] [ 📶 🔊 🔋 ]
   │            apps fijadas      │                                  └ solo cuando Aura baja   └ Centro rápido
   └ Todas las apps               └ Fijar apps (modo "Tus apps a la mano")
```
- Una app abierta muestra un **punto** debajo. Las abiertas sin fijar aparecen después de una línea fina y desaparecen al cerrarse.
- Clic derecho en una app: **Mover · Dejar de fijar · Ocultar** + "Cerrar ventana" si está abierta.
- **Posición:** el grupo logo + apps va a la izquierda por defecto; la persona puede elegir **centrado** en Ajustes › Escritorio y Barra. Al cambiarla, el grupo **viaja**. Centro rápido siempre al extremo derecho.
- **Comportamiento (D11):** Siempre visible (predeterminado: flota y las ventanas maximizadas llegan hasta su borde) · Se esconde sola (vuelve encima de la app al llevar el ratón al borde tras una pausa corta, mismo lugar y tamaño; línea aurora de 2 px como pista; también con la tecla del logo o deslizando desde el borde).
- **Borde de la pantalla (D11):** Abajo (predeterminado) · Arriba · Izquierda · Derecha. Arriba: Aura vive dentro de la Barra. Izquierda o derecha: Aura queda arriba y en la Barra se muestra apilada.
- **Fase 2:** "Barra de la app", con interruptor Tus apps · Esta app (nunca cambia sola).

### 2.4 Aura

**Qué es:** la píldora de Borealis. Cuenta lo que pasa en el PC.

**Dónde vive:**
- **Escritorio a la vista:** arriba a la izquierda (centrada si la Barra está centrada), completa: "10:42 · 24° Soleado · miércoles 11 de noviembre".
- **Ventana maximizada o Todas las apps:** viaja a la Barra, junto al Centro rápido, con **solo hora y fecha** ("10:42 · mié 11").
- **Ajustes (pantalla completa, sin Barra):** Aura se oculta como la Barra; la privacidad y lo urgente siguen saliendo por encima.
- **Video o juego a pantalla completa:** se esconde con la Barra; lo urgente y la privacidad salen igual por encima.

**Qué muestra:**
| Tipo | Contenido | Cuándo |
|---|---|---|
| Base (no depende de apps) | Hora, fecha, clima, Tu día (próximo evento, temporizador), No molestar, saludo al entrar | Siempre disponible |
| Temporal (lo activa una app) | Avisos · Privacidad (cámara, micrófono, pantalla compartida, ubicación) · Lo que suena · Tareas en curso · Tu TV cerca (reservado) | Solo mientras la app lo usa |

**Reglas:**
- Todo lo interactivo, los avisos y las operaciones **salen de Aura** (crecen desde ella), temporales o encima de la app.
- **Aro de progreso:** las tareas en curso llenan el borde de Aura con el degradado de Borealis.
- **Contador del aviso:** el borde de un aviso temporal se vacía en blanco durante el tiempo que dura (6 s por defecto). Pasar el ratón o el foco lo detiene. Al vaciarse, el aviso vuelve a Aura y queda en la lista. Alarma, batería crítica y llamadas no llevan contador. Con "Reducir movimiento" el borde no se anima.
- **Privacidad:** cápsula de color con el icono del sensor. Color por defecto Melon. Es la única excepción a "solo hora y fecha" en la Barra y también se ve sobre la pantalla completa. Un clic: qué app lo usa y lleva a esa app.
- **No molestar:** se activa desde Aura (30 min · 1 h · Hasta mañana). Aura cambia de tono y cuenta el tiempo; al terminar dice cuántos avisos llegaron.
- **Saludo:** "Buenos días, <nombre>" al primer inicio de sesión del día; luego se encoge a la hora.
- **Prioridad** cuando hay varias cosas: privacidad → aviso → tarea en curso → lo que suena → base.

**Aura ampliada** (clic o tecla del logo + N): crece desde la píldora. Hora grande + fecha · widgets (Clima, Tu día) · EN CURSO (tareas, música) · AVISOS (con Limpiar) · No molestar. El escritorio entra en Enfoque detrás.

---

## 3. Árbol de Ajustes

App propia de Borealis, a pantalla completa con Enfoque. **Columna de tarjetas** a la izquierda (grupo + subtítulo) y **panel** a la derecha con filas agrupadas por **secciones de color**, títulos en Gloock. En el PC las tarjetas miden 44 px, así caben 12.

| # | Tarjeta (subtítulo) | Secciones y filas del panel |
|---|---|---|
| 1 | **Mi perfil** (avatar, nombre y acceso) | Avatar y nombre (como el launcher) · ACCESO: Contraseña, PIN, Entrar sin contraseña (apagado por defecto) · OTRAS PERSONAS: Agregar persona, Invitado |
| 2 | **Conexiones** (wifi, Bluetooth y red) | WI-FI · BLUETOOTH · RED: Cable, VPN, Modo avión, Compartir conexión |
| 3 | **Apariencia** (fondos, sonidos y efectos) | PANTALLA: Fondo del escritorio, Fondo de bloqueo, Protector de pantalla · SONIDOS: Sonido de inicio, Clics, Sonidos de avisos · EFECTOS: Desenfoque, Animaciones (en Lite no existen) |
| 4 | **Escritorio y Barra** (Aura, apps fijadas y widgets) | BARRA: Comportamiento, Borde de la pantalla, Posición de las apps, Apps fijadas · AURA: La hora se muestra en, Mostrar el clima, Saludo al entrar, Mostrar segundos · TODAS LAS APPS: Iconos y distribución de las apps · VENTANAS: Acomodar al arrastrar a los bordes, Espacios · WIDGETS: Reloj, Clima, Ubicación del clima |
| 5 | **Pantalla y sonido** (resolución, brillo y audio) | PANTALLAS: Resolución, Tamaño del texto y la interfaz, Varias pantallas, Luz cálida · GRÁFICOS: Centro de gráficos (solo completo, solo si detecta NVIDIA/AMD) · SONIDO: Salida, Entrada (micrófono), Volumen por app |
| 6 | **Energía** (batería y suspensión) | BATERÍA: Porcentaje, Ahorro de energía, Cuidar la batería · SUSPENSIÓN: Apagar la pantalla, Suspender, Al cerrar la tapa |
| 7 | **Dispositivos** (teclado, ratón, táctil e impresoras) | Teclado y atajos · Ratón · Panel táctil y gestos · Pantalla táctil · Impresoras · Mandos de juego |
| 8 | **Apps** (instaladas, predeterminadas y al iniciar) | INSTALADAS (con su espacio y permisos) · PREDETERMINADAS: Navegador, Correo, Música, Video · AL INICIAR · AVISOS: qué apps pueden avisar y cuáles pasan No molestar · PROGRAMAS DE WINDOWS: abre Puente |
| 9 | **Privacidad y seguridad** (permisos, bloqueo y cifrado) | LO QUE BOREALIS NO HACE: tarjeta fija "Sin rastreadores · Sin telemetría · Sin cuentas obligatorias" · PERMISOS: Cámara, Micrófono, Ubicación, Archivos, Pantalla compartida · Color de los sensores en uso · BLOQUEO: Bloquear después de, Avisos en la pantalla de bloqueo · PROTECCIÓN: Disco cifrado, Arranque seguro, Cortafuegos |
| 10 | **Accesibilidad** (ver, oír y moverse) | VER: Texto grande, Alto contraste, Lupa, Lector de pantalla · OÍR: Subtítulos, Avisos visuales · MOVERSE: Teclas lentas, Teclas pegajosas, Puntero grande · Reducir movimiento · Tiempo de los avisos (Corto 4 s · Normal 6 s · Largo 10 s) |
| 11 | **Sistema** (idioma, hora y actualizaciones) | Idioma y región · Fecha y hora · Almacenamiento · ACTUALIZACIONES: Buscar actualizaciones, Actualizar solo, **Volver a la versión anterior** · Repetir bienvenida · **Acerca de Borealis OS** (créditos de cine) |
| — | *línea fina* | |
| 12 | **Apoya a Borealis** (patrocinar, aportar o donar) | Igual que el launcher |

Notas: "Volver a la versión anterior" es una ventaja real de la base Fedora Atomic. No hay tarjeta "Cuentas en línea". No molestar vive en Aura.

---

## 4. Navegación: ratón, teclado y táctil

| En el launcher (control) | Ratón | Teclado | Táctil |
|---|---|---|---|
| Flechas (mover el foco) | Mover el puntero | Flechas y Tab | Tocar directo |
| "OK" | Clic | "Enter" o "Espacio" | Tocar |
| "Atrás" | Botón atrás del ratón o clic fuera del panel | "Esc" | Deslizar desde el borde izquierdo o tocar fuera |
| Mantener "OK" (menú) | Clic derecho | Tecla de menú o "Shift" + "F10" | Mantener presionado |
| Botón Inicio | Clic en el logo de la Barra | Tecla del logo | Deslizar desde abajo |
| Desplazarse | Rueda | Re Pág / Av Pág | Deslizar |

- **Aro de foco:** solo aparece al usar el teclado. Con ratón, pasar por encima pinta el fondo `night-raised`, sin aro.
- **Enfocar = ver:** con teclado igual que el launcher. Con ratón, pasar por encima muestra la vista previa visual; **los sonidos solo suenan al hacer clic**.
- **Textos de botones:** por acción ("Aplicar", "Volver"); el atajo va aparte entre comillas ("Enter", "Esc").
- **Píldoras de atajos:** solo se muestran cuando la persona usa el teclado.
- **Tamaño táctil:** nada que se toque mide menos de 44 px.
- **Transición Enfoque:** en todas las superficies propias. Entre ventanas de apps de terceros no se aplica.

Atajos esenciales: Tecla del logo (Todas las apps / buscar) · Tecla del logo + N (Aura ampliada) · Tecla del logo + Tab (Vista general) · "Alt" + "Tab" (cambiar de ventana) · Tecla del logo + L (bloquear) · Tecla del logo + ← / → (media pantalla) · Tecla del logo + "T" (foco en la Barra, propuesto).

---

## 5. Lite y completo

Mismo mapa, mismos nombres, mismos Ajustes. Lite corre sobre **LXQt** y el completo sobre **KDE Plasma**.
- **Apps propias que sirven para las dos ediciones** (se hacen una vez): Ajustes, Archivos, Tienda, Bienvenida, Puente, Acerca de.
- **Piezas del escritorio que hay que hacer dos veces**: Barra, Aura, Todas las apps, Centro rápido, Vista general, bloqueo. En Lite van más simples (sin blur ni animaciones).

| | Borealis OS Lite | Borealis OS |
|---|---|---|
| Escritorio de base | LXQt | KDE Plasma |
| Desenfoque y animaciones | No (Enfoque = solo velo y fundido) | Completos |
| Aura | Misma lógica; sin viaje animado | Completa |
| Puente (.exe) | Básico | Completo, con recetas y burbujas |
| Modo Windows / Centro de gráficos / Modo TV | No | Sí |
| Privacidad, actualizaciones, volver atrás | Sí | Sí |

---

## 6. Glosario

| Cosa | Nombre | Evitamos |
|---|---|---|
| Píldora de hora, avisos y actividad | **Aura** | Dynamic Island, Centro de notificaciones |
| Barra de abajo | **Barra** | Barra de tareas, Dock |
| Menú de apps | **Todas las apps** | Inicio, Launchpad |
| Panel de wifi, sonido… | **Centro rápido** | Configuración rápida, Centro de control |
| Notificaciones | **Avisos** | Notificaciones |
| No molestar | **No molestar** | Asistente de concentración |
| Ver todas las ventanas | **Vista general** | Vista de tareas, Mission Control |
| Escritorios virtuales | **Espacios** | Escritorios, Spaces |
| Explorador | **Archivos** | Explorador, Finder |
| Tienda | **Tienda** | Microsoft Store, App Store |
| Centro de .exe | **Puente** ("Programas de Windows") | — |
| Máquina virtual de Windows | **Modo Windows** | — |
| Panel de la tarjeta gráfica | **Centro de gráficos** | — |
| Luz nocturna | **Luz cálida** | Night Shift |
| Tecla ⊞ / Super | **Tecla del logo** | Tecla Windows |
| Onboarding | **Bienvenida** | OOBE, Asistente |
| Ajustes | **Ajustes** | Configuración |
| Persona usuaria | **Mi perfil** | Cuenta |
| Captura de pantalla | **Captura** | Recortes |

---

## 7. Qué se puede construir (dificultad)

| Superficie | Pieza | Dificultad | Nota |
|---|---|---|---|
| Arranque y desbloquear disco | Plymouth (tema) | Fácil | Igual en las dos ediciones |
| Inicio de sesión | Gestor de inicio de sesión (tema en QML) | Media | |
| Pantalla de bloqueo | Bloqueo de Plasma (tema en QML) / LXQt | Media | |
| Escritorio y fondo aurora | Plugin de fondo | Fácil | Aurora animada solo en completo |
| Barra | Panel de Plasma flotante + piezas propias | Media | |
| Aura | Dos piezas propias + servicio de avisos, sensores y tareas | Difícil | |
| Todas las apps + búsqueda | Pieza propia a pantalla completa + KRunner | Media | |
| Centro rápido | Pieza propia | Media | |
| Ventanas / Vista general | KWin | Media | |
| Archivos | App propia (Qt/QML) | Difícil | v1 corta |
| Tienda | App propia sobre Flathub | Difícil | v1 corta |
| Ajustes | App propia que usa los motores del sistema | Difícil | v1 por tarjetas |
| Bienvenida | App propia | Media | |
| Puente | App propia sobre Wine/Proton | Difícil | |
| Modo TV | Plasma Bigscreen como base | — | Más adelante |

Límites: Enfoque y blur no llegan a las ventanas de apps de terceros.

---

## 8. Bienvenida (mapa)

Bienvenida (con "Accesibilidad") → Idioma y teclado → Conexión → Tu nombre y avatar → Protege tu PC → Tu privacidad → Tu escritorio (fondo y ciudad del clima) → Preparando tu PC → Conoce Borealis OS → Apoya a Borealis → Todo listo → Escritorio (Aura saluda). Detalle: `entregas/os-bienvenida.md`.
