# Entrega a dev (Borealis OS): Parche de marca · v1 (2026-11-22)

**Estado:** lista para dev. Parche corto: **no cambia cómo funciona nada**, solo el logo, dos nombres de color y algunos textos.
**Fuente:** el manual de marca nuevo (`claude/marca-manual.md`; lienzo https://claude.ai/artifact/FmqN2BqGkSBKdPkRV2ZGTg).
**Archivos de la marca:** `docs/marca/` (ver § 1). **Nunca dibujes el logo a mano:** usa siempre estos archivos.
**Prototipos ya actualizados (mandan sobre el texto):** Barra, Centro rápido, Todas las apps, Aura, Ajustes (Sistema › Acerca de), Bienvenida (paso 1 y Preparando), Entrar y salir (Arranque, Apagando), Archivos (color de énfasis). Están en `docs/prototipos/`.
**Curvas:** entrada `cubic-bezier(0.22,1,0.36,1)`, salida `cubic-bezier(0.4,0,0.2,1)`.

## Resumen (lo que dev cambia)
1. Copiar los archivos de la marca a `docs/marca/` y a los recursos del sistema.
2. Renombrar dos colores en el código: **glaciar → neptune** y **brasa → nova**.
3. Cambiar el logo viejo (ondas) por el **isotipo Fusión** en todos lados.
4. Animación nueva del logo en el arranque, Preparando y Apagando.
5. Firma nueva en Ajustes › Sistema › Acerca de.
6. Promesa nueva en la Bienvenida.

## 1. Los archivos (en `docs/marca/`)
| Archivo | Qué es | Dónde se usa |
|---|---|---|
| `borealis-isotipo.svg` | Las tres luces (Lily, Peach, Melon) + Polaris blanca. La versión principal | Barra, Bienvenida, arranque, Acerca de, icono del sistema |
| `borealis-isotipo-favicon.svg` | Las tres luces **sin Polaris** | Todo lo que mida **menos de 20 px** (iconos de 16) |
| `borealis-isotipo-blanco.svg` | Todo en blanco (una tinta clara) | Sobre fotos o fondos de color: el avatar de Invitado y los avatares de color |
| `borealis-isotipo-night.svg` | Todo en Night `#171519` (una tinta oscura) | Sobre fondos claros, o encima del degradado |
| `borealis-cortinas.svg` | Las tres luces sin Polaris, para usar en gigante | Supergráfico «cortinas» (§ 7) |
- Cuadrícula de 120 × 120. **Siempre plano:** sin degradados, brillos ni sombras en el logo.
- **Tamaño mínimo** del isotipo: 20 px. Debajo de eso, la versión favicon.
- **Área libre alrededor:** 2 veces el diámetro de Polaris (Polaris mide 12 de 120 → 24 de cada 120).

## 2. Renombrar colores (tokens)
Los valores **no cambian**, solo el nombre:
| Antes | Ahora | Valor |
|---|---|---|
| `glaciar` | **`neptune`** | `#7DB8FF` |
| `brasa` | **`nova`** | `#FF6F6F` |
- Buscar en todo el repo: `grep -rniE "glaciar|brasa" .` y cambiar nombres de variables, propiedades QML, comentarios y textos que vea la persona.
- **Textos que ve la persona:** en Ajustes › Apariencia › Color de énfasis la opción se llama **"Neptune"**. Los fondos de pantalla "Glaciar" y "Brasa" pasan a llamarse **"Neptune"** y **"Nova"**.
- Dónde se usan: Bluetooth, Modo avión y Ahorro encendidos (neptune); batería al 10 %, el hover de "Cerrar" en la ventana, errores (nova). `aurora-verde` no cambia.

## 3. El logo en cada lugar
| Lugar | Qué va | Medida |
|---|---|---|
| **Barra** (botón de Todas las apps) | `borealis-isotipo.svg` a color, dentro del círculo de siempre (fondo blanco 8 %) | Normal: botón 46, isotipo **30**. Compacto: botón 38, isotipo **24** |
| **Icono del sistema** | El isotipo como logo de la distribución: `os-release` (`LOGO=borealis`), iconos `distributor-logo` y `start-here` del tema, Centro de información de KDE | Los tamaños de 16 usan la versión favicon |
| **Arranque (Plymouth)** | Isotipo de 150 al centro, con la animación de espera (§ 4) | Fondo Night `#171519`. Sin textos |
| **Desbloquear disco · Arranque con falla** | Isotipo quieto de 96 | — |
| **Inicio de sesión y bloqueo** | Avatar de Invitado: `borealis-isotipo-blanco.svg` sobre su círculo de color | — |
| **Apagando** | Isotipo de 130 con la animación de espera + "Hasta pronto, <nombre>" | — |
| **Bienvenida › paso 1** | Isotipo de 150 con la animación de entrada (una vez) | — |
| **Bienvenida › Preparando tu PC** | Isotipo de 130 con la animación de espera | — |
| **Bienvenida › avatares de color y Conoce** | Avatares de color: isotipo blanco. Barras en miniatura de Conoce: isotipo a color en el lugar del logo | — |
| **Ajustes › Sistema › Acerca de** | Firma horizontal (§ 5) | — |
- **Tecla del logo:** se sigue llamando así en todos los textos. Si en algún lugar se dibuja la tecla, lleva el isotipo.
- En todos lados se quitan las "ondas" viejas y el círculo con degradado que estaba de relleno.

## 4. La animación del logo (manual, sección 13)
**Entrada (una vez):**
- Las tres luces **suben desde el horizonte**, una tras otra: cada una aparece de abajo hacia arriba (como un recorte que se abre hacia arriba) en **480 ms con la curva de entrada**. Lily empieza en 0 ms, Peach en **120 ms**, Melon en **240 ms**.
- **Polaris** aparece a los **500 ms** con **un solo brillo**: crece de 0.4 a 1.35 y vuelve a 1 mientras aparece (700 ms). Un solo brillo, nunca parpadea.
**Espera (arranque, Preparando, Apagando):** el mismo gesto en bucle, cada **2,8 s**: las luces suben (escalonadas 120 ms), Polaris brilla una vez, todo se queda quieto y al final se desvanece para volver a empezar.
**Reducir movimiento:** sin recortes ni crecimiento: el logo aparece con un **fundido de 400 ms** y se queda quieto.
- Así se reemplaza el "logo que respira" de las fichas de Bienvenida y de Entrar y salir.
- **Plymouth:** hacerlo con un tema de script de Plymouth (secuencia de imágenes PNG renderizadas desde el SVG, unas 30 por segundo) o el tema `two-step` con animación. Si Plymouth no deja el recorte, una secuencia de cuadros sirve igual. Traer captura a diseño.

## 5. Firma en Acerca de
- **Firma horizontal de la familia:** isotipo · **"Borealis"** en Gloock · línea fina · **"OS"**.
  - Isotipo de 80; "Borealis" Gloock 46 (espaciado −0.01 em), blanco; línea de 1 px, alto 34, blanco al 28 %; "OS" en **Montserrat 700, mayúsculas, espaciado 0.14 em, a 16 px, en Peach `#E99794`** (el color de Borealis OS).
  - En Lite: "OS" + "LITE" (Montserrat 600, 16, espaciado 0.14 em, blanco al 74 %).
- El isotipo hace la animación de entrada al abrir el subpanel.
- Debajo: **"Tu computador, bajo una nueva luz."** (15/500, blanco 78 %) y la versión ("Versión 0.7 · Alfa", 14, blanco 70 %). Luego los créditos de cine, como ya estaban.

## 6. Textos
- **Bienvenida, paso 1:** el subtítulo pasa a ser **"Tu computador, bajo una nueva luz."** (antes: "Un sistema ligero y bonito para darle una nueva luz a tu PC.").
- Colores renombrados en Ajustes (§ 2).

## 7. Cortinas (opcional, no es para esta entrega)
Supergráfico del manual: las tres luces sin Polaris, en gigante, recortadas por el borde, al 10–22 % de opacidad. Se reserva para piezas de marca (fondos de pantalla nuevos, la Tienda, la web). Si dev lo quiere usar en algún lugar del OS, primero se trae a diseño.

## 8. Lite (LXQt)
- Mismo logo y nombres. Animación: solo el fundido (como "Reducir movimiento").

## Para validar
- `grep -rniE "glaciar|brasa"` no devuelve nada en el código (salvo el historial).
- La Barra muestra el isotipo nítido a escala 100 %, 125 % y 150 %, en Normal y Compacto.
- Arranque en la máquina virtual con la animación nueva, sin textos técnicos.
- Ajustes › Sistema › Acerca de con la firma nueva.
- Ajustes › Apariencia › Color de énfasis dice "Neptune".
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
