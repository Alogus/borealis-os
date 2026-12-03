# Entrega a dev (Borealis OS): Tema de iconos «Orbit» · v1.2 (2026-12-02)

**Estado:** lista para dev. Línea gráfica aprobada por Andrés el 2026-11-29.
**🆕 v1.2 (2026-12-02), respuesta al reporte de dev** («Orbit se ve distinto en el sistema»): **reemplazar el tema completo.**
- **Sin `clip-path` ni `mask` en ningún archivo** (antes 42 de 79). Lo que estaba recortado ahora son formas que ya caben en su lugar: el resplandor de las pantallas (Este PC, Modo TV, Bienvenida) es el relleno de la misma pantalla; la Papelera rellena su propio cuerpo de cristal; las franjas del Navegador salen de un degradado con cortes; la órbita del Navegador son dos trazos con el hueco del satélite; las cuñas del CD y los ventiladores ya caben solos.
- **Perfil SVG Tiny 1.2** (`version="1.2" baseProfile="tiny"`) en `scalable/`. Probado con QtSvg (el mismo motor de KDE): los 35 se dibujan completos.
- **Sin sombra de piso ni resplandor por fuera del objeto.**
- **El objeto llena el lienzo de 64 con 3 px de margen** (4 px en los redondos: CD, Navegador, Bienvenida, Red). **Las carpetas (y el comprimido), las dos papeleras y los tipos de archivo comparten escala entre sí**, para que una carpeta vacía y una llena midan lo mismo.
- La versión de línea (16/22/24) no cambia.
- La sombra del escritorio se queda como está por ahora (decisión de Andrés).

**v1.1 (2026-12-02):** `borealis-ajustes.svg` ahora es **cuadrado y centrado**. Antes medía 48 × 40 y el grosor lateral lo corría a la derecha, así que en la Barra se veía chato y fuera de centro. **Solo cambia ese archivo:** reemplazar `Orbit/scalable/apps/borealis-ajustes.svg` (o el tema completo) y volver a generar la caché (§ 3, paso 2).
**Lienzo (manda sobre el texto):** «Borealis OS · Kit de iconos (propuestas)» — https://claude.ai/artifact/Hjyk2bWyBqW4LrWRDE6Vvk (láminas Orbit, «Hoja de contacto» y «En uso»).
**Relacionadas:** `os-iconos-implementacion.md` (familia 1 de línea y familia 2 a color), `os-iconos-terceros.md` (apps de terceros), `os-fondo-cortinas.md` (fondo principal), `claude/os-kit-iconos.md` (decisiones).

## 1. Qué es
Orbit es el tema de iconos por defecto de Borealis OS para **lugares, dispositivos, tipos de archivo y nuestras apps**. Son objetos con volumen, como hardware que flota en el espacio: cuerpo plateado lunar, pantallas y etiquetas de cielo nocturno, y las tres luces de Borealis.
- **No reemplaza a la familia 1** (iconos de línea de la Barra, Aura, Centro rápido, menús y Ajustes): esos siguen empaquetados en nuestras piezas (qrc), como hoy.
- **Prisma** (el estilo alternativo) todavía no está completo: **en la alfa no hay selector de estilo de iconos** (igual que dice `os-iconos-terceros.md` § 4).

## 2. Qué trae este paquete
| Archivo | Qué es |
|---|---|
| `Orbit/` | **Tema de iconos freedesktop** listo para instalar: `index.theme`, `scalable/` (Orbit, de 32 a 512 px) y `16/`, `22/`, `24/` (versión de línea). |
| `orbit-hoja-de-contacto.png` | Los 35 iconos con su nombre, para revisar de un vistazo. |
| `vista-previa.html` | Abrir en el navegador: todos los iconos sobre fondo oscuro, en Orbit (80 y 32 px) y en su versión de línea (24 px). |
| `LEEME-dev.md` | Esta ficha. |

35 iconos, 277 archivos contando los alias (copias con otro nombre para que KDE y las apps los encuentren).

## 3. Instalar
1. Copiar `Orbit/` a `/usr/share/icons/Orbit/`.
2. Generar la caché para las apps GTK: `gtk-update-icon-cache -f -t /usr/share/icons/Orbit`.
3. **Ponerlo por defecto:**
   - Plasma: en el paquete de aspecto de Borealis, `contents/defaults` → `[kdeglobals][Icons] Theme=Orbit`. Si aún no hay paquete de aspecto, el mismo mecanismo que se use para el fondo inicial.
   - Lite (LXQt): `lxqt.conf` → `icon_theme=Orbit`.
4. **Hereda de** `breeze-dark`, `breeze` y `hicolor`: todo lo que Orbit no trae (tipos de archivo poco comunes, impresoras, iconos internos de apps de KDE) sale de Breeze oscuro.

## 4. Nombres
| Grupo | Nombre (alias) | Icono |
|---|---|---|
| Lugares | `computer` | Este PC (monitor con el logo en un cielo con estrellas) |
| | `user-home` (`folder-home`) · `borealis-user-home-empty` | Mi carpeta, con contenido · vacía |
| | `folder` · `borealis-folder-empty` | Carpeta, con contenido · vacía |
| | `user-desktop` (`folder-desktop`), `folder-documents`, `folder-download` (`folder-downloads`), `folder-pictures` (`folder-images`), `folder-music` (`folder-sound`), `folder-videos` (`folder-video`) | Carpetas del sistema con su insignia |
| | `user-trash` (`trash-empty`) · `user-trash-full` (`trash-full`) | Papelera de cristal: vacía (reciclaje) · con archivos (tapa levantada) |
| | `folder-cloud` (`folder-network-cloud`) | Nube |
| | `network-workgroup` (`folder-network`, `folder-remote`) | Red (constelación) |
| Dispositivos | `drive-harddisk` (`drive-harddisk-root`) | Disco del equipo |
| | `drive-removable-media` (`drive-harddisk-usb`) | Disco externo (luz verde = conectado) |
| | `drive-removable-media-usb` (`drive-removable-media-usb-pendrive`, `media-flash`) | Memoria USB |
| | `media-optical` (`drive-optical`, `media-optical-cd`, `media-optical-dvd`) | CD / DVD |
| Tipos de archivo | `unknown` (`application-octet-stream`) | Archivo sin tipo |
| | `x-office-document` (`text-x-generic`, `text-plain`, `application-pdf`, `application-vnd.oasis.opendocument.text`) | Documento |
| | `image-x-generic` (`image-png`, `image-jpeg`, `image-webp`) | Imagen |
| | `audio-x-generic` (`audio-mpeg`, `audio-flac`, `audio-x-wav`) | Audio |
| | `video-x-generic` (`video-mp4`, `video-x-matroska`, `video-webm`) | Video |
| | `text-x-script` (`text-html`, `text-x-python`, `application-javascript`, `text-css`, `application-json`) | Código |
| | `application-x-ms-dos-executable` (`application-x-msdownload`, `application-x-msi`) | Programa de Windows (abre Portal) |
| | `package-x-generic` (`application-zip`, `application-x-tar`, `application-x-compressed-tar`, `application-x-7z-compressed`, `application-x-rar`) | Comprimido (carpeta con cierre) |
| Apps | `borealis-archivos`, `borealis-ajustes`, `borealis-tienda`, `borealis-portal`, `borealis-bienvenida`, `borealis-centro-de-graficos`, `borealis-modo-tv`, `borealis-navegador` (reservado) | Nuestras apps |

- Los `.desktop` de nuestras apps ya apuntan a `Icon=borealis-<app>` (`os-iconos-implementacion.md` § 3): con Orbit activo se ven en Orbit, sin tocar los `.desktop`. Los iconos planos de la familia 2 siguen en `hicolor` como respaldo.
- **Puente ahora se llama Portal:** si algún `.desktop` o código todavía dice `borealis-puente`, cambiarlo a `borealis-portal`.

## 5. Tamaños
- **32 px o más: Orbit.** Dibujados en una cuadrícula de 64, en SVG Tiny 1.2; se ven nítidos a cualquier escala. Medidas en pantalla (escala 100 %): Barra 38 en ficha de 46 (Compacto 32 en 38) · Todas las apps 56 en 64 (Amplia 63 en 72, Compacta 49 en 56) · escritorio 52.
- **16, 22 y 24 px: versión de línea** (la misma de la familia 1, trazo 1.7). Usan la clase `ColorScheme-Text`, así Plasma les pone el color del texto del tema. Vienen en blanco (`#fcfcfc`) para el tema oscuro: **abiertos solos en un navegador, sobre fondo blanco, no se ven**; es normal (para revisarlos, usar `vista-previa.html`). Así el lateral de Archivos, los diálogos y los menús siguen limpios: a esos tamaños el volumen de Orbit no se lee.
- **Todo icono de app es cuadrado y está centrado en su cuadrícula de 64** (incluida su sombra). Si alguno se ve corrido en la Barra, es un error de diseño: avisar.

## 6. Comportamientos
- **Carpeta vacía o con contenido** (solo en **Archivos**, nuestra app): una carpeta sin elementos visibles (sin contar los ocultos) usa `borealis-folder-empty`; Mi carpeta vacía usa `borealis-user-home-empty`. Al agregar o quitar el último elemento, el icono cambia solo. En el escritorio de Plasma y en las apps de KDE siempre se ve la versión con contenido: es una limitación aceptada.
- **Papelera:** KDE cambia solo entre `user-trash` y `user-trash-full`.
- **Sombra sobre el fondo de pantalla** (pedido de Andrés, para que los iconos no pierdan contraste con fondos claros): los iconos del **escritorio** llevan una sombra al dibujarlos, en sintonía con la sombra que ya tiene el texto de sus nombres. **No va dentro del SVG.**
  - Valor de diseño (CSS): `drop-shadow(0 1px 2px rgba(0,0,0,.55)) drop-shadow(0 2px 6px rgba(0,0,0,.35))`.
  - En QML: `MultiEffect` en el delegado del icono del escritorio (`shadowEnabled: true`, color negro, opacidad ≈ 0.55, desplazamiento vertical 1–2, desenfoque bajo). Si el escritorio de Plasma no deja tocar ese delegado, avisar a diseño antes de buscar un rodeo.
  - En ventanas, la Barra y los paneles **no** lleva sombra: ahí el fondo ya es oscuro.
- **Apps de terceros:** siempre su propio icono (`os-iconos-terceros.md`).

## 7. Para validar y traer a diseño
- Capturas del **escritorio** (Este PC, Mi carpeta, Papelera vacía y llena, una USB conectada) con el fondo «Cortinas» **y con un fondo claro**, para revisar la sombra.
- **Archivos** en cuadrícula, con una carpeta vacía, una con contenido y un archivo de cada tipo; y el lateral (debe verse en línea).
- La **Barra** y **Todas las apps** con nuestras apps junto a Firefox y otra app de terceros. **Ajustes debe verse cuadrado y centrado** en su ficha, como sus vecinos.
- Escalas 100 %, 125 % y 150 %.
- Una app GTK (por ejemplo, el diálogo de abrir archivo de Firefox): debe tomar Orbit.
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
