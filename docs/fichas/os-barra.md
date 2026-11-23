# Entrega a dev (Borealis OS): La Barra · v2 (2026-11-15)

**Estado:** lista para dev. **Reemplaza a la v1 del 2026-11-11.** Lo que cambió está marcado con 🆕.
**Prototipo de referencia (manda sobre el texto si algo no cuadra):** https://claude.ai/artifact/6UEJNNgHq4SArj8sHrqESo
**Prototipos relacionados:** ventanas y grupos https://claude.ai/artifact/NDaQmzrDVoFdqyLK2DS3Ry · Todas las apps (fijar) https://claude.ai/artifact/TYiAyFS9NNbBqZJZSN5f4U · Centro rápido https://claude.ai/artifact/UmGQfmPcpiHueaBMbqYMXa
**Decisiones:** `claude/os-decisiones-diseno.md` (D3, D4, D11, Parte 1, Parte 4, Marco de las ventanas). Tamaños: `claude/entregas/os-parche-proporciones.md`.
**Medidas:** lienzo de 1280 × 720 en píxeles lógicos (escala 1). Curvas: entrada `cubic-bezier(0.22,1,0.36,1)`, salida `cubic-bezier(0.4,0,0.2,1)`.
**Base técnica:** Borealis OS = KDE Plasma 6 (Fedora Atomic). Lite = LXQt (§ 11).

**🆕 Marca (2026-11-22):** aplica el manual de marca nuevo (`claude/marca-manual.md`). Lo que cambia en esta ficha lo resume `claude/entregas/os-parche-marca.md`.

## ⚠️ Lenguaje
- **"Barra"**, nunca "barra de tareas" ni "dock". Verbo: **"fijar"** (nunca "anclar"). 🆕 Acciones: **"Fijar en la Barra"** y **"Quitar de la Barra"**.
- **"Ajustes"**, nunca "Configuración". Atajos entre comillas: "Esc", "Enter".

## 1. Qué es
La fila de apps fijadas del launcher hecha escritorio. Flota en un borde de la pantalla. De ella salen Todas las apps, las apps fijadas y abiertas, Aura (cuando baja) y el Centro rápido.

## 2. Anatomía (borde Abajo, apps a la Izquierda)
1. **Logo de Borealis** (🆕 el **isotipo Fusión**: las tres luces + Polaris, plano, sin degradado) → abre o cierra Todas las apps.
2. Separador.
3. **Apps fijadas**, en el orden guardado. 🆕 **Sin límite fijo**: caben las que entren (a 1280 en tamaño Normal, unas 14).
4. **"+"** punteado → abre Todas las apps en modo fijar "Tus apps a la mano". 🆕 **Cuando la Barra se llena, el "+" desaparece.**
5. Separador (solo si hay apps abiertas sin fijar).
6. **Apps abiertas sin fijar**: aparecen al abrirse y se van al cerrarse.
7. Espacio flexible.
8. **Aura en la Barra**, solo cuando Aura baja: ventana maximizada, 🆕 ventanas acomodadas en media pantalla, o Todas las apps abierta (detalle en la ficha de Aura).
9. **Centro rápido** (ficha propia).
- 🆕 **Todas las apps ya no tiene fila de apps fijadas.** La lista de fijadas vive solo en la Barra (una sola fuente de datos).

## 3. Medidas y estilos
🆕 Dos tamaños (Ajustes › Escritorio y Barra › BARRA › "Tamaño"; Normal por defecto; la Bienvenida sugiere Compacto en pantallas pequeñas):

| Pieza | Normal | Compacto | Estilo |
|---|---|---|---|
| Barra | alto 64; a 16 de los lados y 14 del borde | alto 52; a 12 de los lados y del borde | pastilla; fondo `rgba(23,21,25,0.72)` + desenfoque 14; borde 1 px blanco 14 %; sombra `0 20px 50px rgba(0,0,0,.45)` |
| Logo | 46 × 46, círculo, 🆕 isotipo Fusión de 30 | 38 × 38, isotipo de 24 | fondo blanco 8 %. Isotipo de `docs/marca/borealis-isotipo.svg`, a color; nunca menos de 20 px |
| App (fijada o abierta) | ficha 46 × 46, radio 14 | 38 × 38, radio 12 | fijada: blanco 9 %; abierta sin fijar: blanco 6 % |
| Punto de app abierta | 4 × 4 | 4 × 4 | blanco, 7 px bajo la ficha; **ventana al frente: raya de 16 × 4** |
| "+" | 46 × 46, radio 14 | 38 × 38 | borde punteado 1.5 px blanco 34 %; "+" de 20 en blanco 74 % |
| Centro rápido | alto 46 | alto 38 | fondo blanco 8 % |
- **Iconos:** nuestras apps usan iconos Borealis. **Las apps de terceros muestran siempre su propio icono, tal como viene, sin recolorear.**

## 4. Estados
| Estado | Cómo se ve |
|---|---|
| Normal | Como la tabla |
| 🆕 Ratón encima o foco de teclado | **Mismo aro para ratón y teclado** (regla del sistema de diseño): 3 px con el degradado, dibujado como borde real (mismo grosor en toda la vuelta), con 3 px de aire y radio de la pieza + 6. Fondo `#26212B` |
| Presionado | Escala 0.96, 100 ms |
| Logo con Todas las apps abierta | Aro degradado y fondo `#26212B` |

## 5. 🆕 Pasar el ratón: enfocar = ver
- **App cerrada** → a los **0,5 s** sale su nombre en la **etiqueta emergente Borealis**: píldora, fondo `#2A2430`, texto 13/600, relleno 8 × 15, borde 1 px del color de énfasis al 65 %, sombra `0 12px 32px rgba(0,0,0,.65)`, 8 px por encima.
- **App abierta** → sale la **miniatura de su ventana** (o de sus ventanas), 12 px por encima de la Barra. Clic en una miniatura la trae al frente. Se va **300 ms** después de que el ratón sale (si el ratón entra a la miniatura, se queda).
- **Ventana que está en un grupo** (dos ventanas acomodadas lado a lado) → salen **dos miniaturas: el grupo y la ventana sola**. Clic en el grupo trae las dos como estaban; clic en la sola trae solo esa, en su lado.

## 6. Lo que hace cada pieza
| Pieza | Clic | Clic derecho |
|---|---|---|
| Logo | Abre o cierra Todas las apps | — |
| App fijada cerrada | Abre la app: 🆕 **la ventana crece desde el icono** | Mover · **Quitar de la Barra** · Ocultar |
| App fijada abierta | Trae su ventana al frente; si ya está al frente, la minimiza | Mover · Quitar de la Barra · Ocultar · Cerrar ventana |
| App abierta sin fijar | Igual que arriba | **Fijar en la Barra** · Cerrar ventana |
| "+" | Abre "Tus apps a la mano" | — |
| Centro rápido | Abre el panel (crece desde la esquina) | — |
- 🆕 **Minimizar:** la ventana se encoge y **viaja hasta su icono en la Barra** (360 ms, curva de salida). Al volver hace el camino al revés (curva de entrada). La persona siempre ve a dónde fue.
- 🆕 **Varias ventanas de una app:** el clic muestra la lista de sus ventanas con miniaturas (200 de ancho, título debajo, "×" al pasar el ratón para cerrar esa ventana), 12 px por encima de la Barra.
- **Mover:** arrastrar con el ratón; con teclado, "Izquierda"/"Derecha" y "Enter" para soltar. La app que se mueve viaja; las demás se corren con 200 ms.

## 7. 🆕 Fijar apps
- **Desde el "+"** → Todas las apps en modo "Tus apps a la mano": la búsqueda **solo busca apps** (placeholder "Busca apps"); las fijadas llevan check. Clic en otra → **aparece en su lugar en la Barra, sin vuelo**. Clic en una con check → se quita.
- **Clic derecho › "Fijar en la Barra"** en Todas las apps o en una app abierta sin fijar: aparece en la Barra, igual que arriba.
- **Arrastrar** una app de Todas las apps a la Barra.
- **Barra llena:** el "+" desaparece y, si se intenta fijar otra, sale en Melon: **"La Barra está llena. Quita una app de la Barra para hacerle espacio a otra."**

## 8. Comportamiento (Ajustes › Escritorio y Barra › BARRA › "Comportamiento")
- **Siempre visible** (predeterminado): una ventana maximizada llega hasta el borde de la Barra, nunca debajo (reserva 64 + 14 + 12 = 90 px en Normal; 52 + 12 + 8 = 72 en Compacto).
- **Se esconde sola:** se va cuando una ventana la toca (baja 100 px y se desvanece, 260 ms); en el borde queda una **línea aurora** de 2 × 400 px con el degradado al 90 %. Vuelve al dejar el ratón **250 ms** en el borde (320 ms, curva de entrada), encima de la app, mismo lugar y tamaño. Se esconde 600 ms después de que el ratón sale (si no hay menú abierto). También aparece con la tecla del logo y deslizando desde el borde en táctil.

## 9. Borde de la pantalla y posición de las apps
- **Borde** (Abajo predeterminado · Arriba · Izquierda · Derecha), con subpanel de miniaturas en Ajustes. Arriba: Aura vive siempre dentro de la Barra. Izquierda/Derecha: piezas en columna; Aura apilada en la Barra (ancho 46, hora en dos líneas 15/700, fecha 11/500). Al cambiar, sale del borde viejo (260 ms) y entra al nuevo (320 ms).
- **Posición de las apps:** Izquierda (predeterminada) · Centrada (en bordes laterales: Arriba · Centrada). Al cambiar, el grupo viaja (420 ms).
- En Ajustes, **elegir una opción no recarga el panel**: solo cambia la selección y su check.

## 10. Teclado y lector de pantalla
| Acción | Ratón | Teclado | Táctil |
|---|---|---|---|
| Todas las apps | Clic en el logo | Tecla del logo | Tocar el logo |
| Llegar a la Barra | — | Tecla del logo + "T" (foco en la primera app) | — |
| Moverse | — | "Izquierda"/"Derecha" (laterales: "Arriba"/"Abajo"), Tab | — |
| Abrir / al frente | Clic | "Enter" o "Espacio" | Tocar |
| Menú de la app | Clic derecho | Tecla de menú o "Shift" + "F10" | Mantener presionado |
| Salir | Clic fuera | "Esc" | Tocar fuera |
- Con el foco de teclado en una app abierta, la miniatura sale igual que con el ratón.
- Nada que se toque mide menos de 44 px (Compacto: 38 de ficha, con 44 de zona de toque).
- Lector: "Barra". Logo: "Todas las apps". App: "<app>", más "abierta", "fijada" o "sin fijar". "+": "Fijar apps". Al fijar: "<app> fijada en la Barra"; al quitar: "<app> ya no está en la Barra".

## 11. Lite (LXQt)
- Mismas piezas, orden y medidas. Sin desenfoque (fondo `rgba(23,21,25,0.94)`) ni sombra. Sin recorridos: fundidos de 120 ms; minimizar es un fundido.
- **Pasar el ratón por una app abierta: solo el nombre** (LXQt no da miniaturas en vivo). Sin miniaturas de grupo: el clic trae el grupo.
- La línea aurora sí va.

## 12. Cómo se construye en Plasma (para dev)
- **Panel de Plasma 6** flotante, ocupando el borde; usar por debajo sus ajustes de borde, flotante, ocultar y esquivar ventanas. La interfaz de Ajustes es la de Borealis.
- **Una pieza propia en QML** ("Barra Borealis") que usa la librería de tareas de Plasma (la del gestor de tareas) para fijadas, abiertas, miniaturas (`PipeWire`/KWin) y la lista de ventanas.
- Minimizar hacia el icono: efecto de KWin (tipo "lámpara mágica"/"escalar" ajustado) que apunte a la geometría del icono que la Barra le informa.
- **Puntos a probar y traer a diseño si no salen igual:** la pausa de 250 ms del borde; la línea aurora (capa propia de 2 px); reservar el espacio con la Barra flotante; el desenfoque; las miniaturas de grupo (necesitan saber qué ventanas están acomodadas juntas: lo da la función de acomodar de KWin o una regla propia); el cálculo de "Barra llena" con cada tamaño y borde.

## Para validar en la máquina virtual
- Ninguna ventana maximizada tapada en "Siempre visible", en Normal y Compacto.
- "Se esconde sola" no salta al usar botones de la app pegados al borde.
- Fijar hasta llenar la Barra: el "+" desaparece y sale el aviso.
- Minimizar y volver: la ventana viaja a su icono y vuelve.
- Firefox y otras apps de terceros con **su propio icono**.
- Escala 125 % y 150 %.
Cualquier diferencia: anotarla y traerla al chat de diseño.
