# Borealis OS · Decisiones de diseño

Fuente de verdad del diseño del OS (junto al lienzo). Lo que no esté aquí no está decidido.
Chat de diseño: decide. Dev (este repositorio): construye a partir de las fichas en `entregas/os-<tema>.md`.
**Lienzo:** "Borealis OS · Pantallas clave" — https://claude.ai/artifact/WG5R1eLFXLxQhptQZn5wWr (páginas "Baja fidelidad" y "Alta fidelidad").
**Arquitectura de información:** `os-arquitectura-informacion.md`.

## Reglas de trabajo (Andrés, 2026-11-11)
- Se hereda del launcher todo lo que aplique (transición Enfoque, Ajustes en columna + panel, apps fijadas con el "+", enfocar = ver, las cosas viajan); solo se adapta lo que exige el PC.
- No se copian la apariencia ni los nombres de Windows o macOS.
- Se diseña dentro de lo que KDE Plasma permite construir; lo difícil se dice.
- Privacidad visible: permisos claros y nada de telemetría.
- Todo con los tokens y componentes de "Borealis · Sistema de diseño" (`sistema-de-diseno/`).

## Arquitectura de información (APROBADA, 2026-11-11)
- **D1 · Búsqueda:** vive dentro de Todas las apps. Escribir ya busca apps, archivos y ajustes.
- **D2 · Avisos:** viven en **Aura**. El **Centro rápido** queda solo con controles (wifi, Bluetooth, sonido, brillo, batería). Tecla del logo + N abre Aura ampliada.
- **D3 · Apps abiertas:** en la Barra junto a las fijadas, con un punto debajo; las abiertas sin fijar tras una línea fina.
- **D4 · Posición de la Barra:** abajo, flotante, apps **a la izquierda por defecto**; opción **Centrada** en Ajustes › Escritorio y Barra. Centro rápido siempre al extremo derecho.
- **D5 · Nombres:** Barra, Todas las apps, Centro rápido, Avisos, Vista general, Espacios, Archivos, Tienda, Puente ("Programas de Windows"), Modo Windows, Centro de gráficos, Luz cálida, Tecla del logo, Bienvenida, Ajustes, Mi perfil, Captura, **Aura**, **No molestar**.
- **D6 · Ajustes:** app **propia** desde el inicio, a pantalla completa con Enfoque, columna + panel, títulos en Gloock.
- **D7 · Archivos y Tienda:** apps **propias** desde el inicio (Tienda sobre Flathub). Cada una con una v1 corta que crece por parches.
- **D8 · Enfocar = ver con ratón:** pasar el ratón muestra la vista previa visual; el sonido suena solo al hacer clic.
- **D9 · Lite:** corre sobre **LXQt**. Mismo mapa y nombres; apps propias compartidas; Barra, Aura, Todas las apps, Centro rápido, Vista general y bloqueo en versión LXQt, sin blur ni animaciones.

## D10 · Aura (APROBADA, 2026-11-11)
La píldora del Home del launcher llevada al escritorio. Detalle en `entregas/os-aura.md`.
- **Nombre: Aura** ("Aurora" ya es el sonido de clic predeterminado y el nombre de un fondo).
- **Base** = lo que no depende de una app (hora, fecha, clima, Tu día, No molestar, saludo). **Lo que depende de una app es temporal.**
- **Arriba a la izquierda** con el escritorio a la vista; **viaja a la Barra con solo hora y fecha** con ventana maximizada o Todas las apps; en Ajustes se oculta con la Barra; se esconde con video o juego a pantalla completa. La privacidad y lo urgente salen igual por encima.
- Todo lo interactivo, los avisos y las operaciones **salen de Aura**.
- **Aro de progreso** (degradado) para tareas; **contador del aviso** (se vacía en blanco, 6 s por defecto; Corto 4 · Normal 6 · Largo 10 en Accesibilidad; el ratón o el foco lo detienen; al vaciarse vuelve a Aura; alarma, batería crítica y llamadas sin contador; con Reducir movimiento no se anima).
- **Privacidad:** cápsula con icono + color (Melon por defecto; Lily o Amarillo de alto contraste en Ajustes; no se apaga). Es sobre todo un **aviso**; su desplegable muestra la app que usa el sensor y **un clic lleva a esa app**. Apagar el sensor desde ahí **no va por ahora**.
- **No molestar** vive en Aura (30 min · 1 h · Hasta mañana).
- **Aura ampliada** con microinteracción cuidada (detalle en la ficha).
- **Espacio de estado:** en la Aura de arriba, lo que está en curso reemplaza al clima mientras dura. Prioridad: llamada → temporizador → cronómetro → música/video → clima. En la Barra no cambia.
- **Hora:** por defecto en Aura (widget Reloj apagado); la persona puede elegir "Widget Reloj". En la Barra Aura siempre muestra hora y fecha.
- **En pantalla completa** solo salen avisos de personas, alarmas, batería crítica y privacidad. Más de 3 avisos en espera se juntan en "Llegaron <n> avisos · Ver".
- **Visión a futuro:** Aura como asistente personal (no se diseña todavía; local primero, opcional, sin contraseñas de terceros, transparente).

## D11 · Comportamiento y posición de la Barra (APROBADO, 2026-11-11)
- "Comportamiento": **Siempre visible** (predeterminado; las ventanas maximizadas llegan hasta su borde) · **Se esconde sola** (vuelve encima de la app al llevar el ratón al borde tras una pausa corta; línea aurora de 2 px como pista). No hay "siempre encima tapando la app".
- "Borde de la pantalla": Abajo (predeterminado) · Arriba · Izquierda · Derecha.
- "Barra de la app": fase 2.

## Alta fidelidad (APROBADA, 2026-11-11)
- Los componentes del sistema de diseño están a escala de TV; para el PC hace falta una variante de densidad (filas de 44-48 en vez de 56-60).
- Frames del lienzo: 1 Escritorio con Aura y la Barra · 2 Todas las apps · 3 Ajustes › Escritorio y Barra · 4 Bienvenida 1 · 5 Aura ampliada (prototipo) · 6 La Barra: comportamiento y posición.

## Fichas para dev (las 5 aprobadas por Andrés, 2026-11-11)
1. `entregas/os-barra.md`
2. `entregas/os-aura.md`
3. `entregas/os-todas-las-apps.md` — búsqueda 100 % local; fila de apps fijadas quieta arriba; Distribución Amplia (6) · Equilibrada (8) · Compacta (10); Forma Cuadrada · Circular (sin Rectangular).
4. `entregas/os-ajustes.md` — clic en la tarjeta cambia el panel (pasar el ratón no); v1 con 7 tarjetas; las demás con "Esta sección llega en una próxima versión" + "Abrir herramientas avanzadas".
5. `entregas/os-bienvenida.md` — 7 pasos con puntos; los pasos 1-5 no se pueden saltar.

## Pendientes de diseño
- Lista de ventanas cuando una app tiene varias.
- Lite: requisito mínimo de hardware (solo 64 bits).
