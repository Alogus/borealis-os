# Entrega a dev (Borealis OS): Archivos · v1.1 (2026-12-03)

**Estado:** lista para dev. **App propia desde la alfa 1** (reemplaza a Dolphin como gestor de archivos). **v1.1 (2026-12-03):** cabecera con la búsqueda centrada y la píldora de controles, y el área de archivos en un panel como el de Ajustes (ver § 0). Va junto con `os-archivos-velocidad.md` y usa los iconos de `os-iconos-orbit.md`.
**Prototipo (manda sobre el texto):** `docs/prototipos/archivos/prototipo.html` · https://claude.ai/artifact/1pv9pTY2dddPNFit2h4PU2
**Decisiones:** `claude/os-decisiones-diseno.md` › "Parte 8" (Archivos v1, nube, etiqueta emergente). Marco de ventana: `os-ventanas.md`.
**🆕 Marca (2026-11-22):** la opción de énfasis Glaciar ahora se llama **Neptune** (mismo valor #7DB8FF).
**Medidas:** píxeles lógicos. Curvas: entrada `cubic-bezier(0.22,1,0.36,1)`, salida `cubic-bezier(0.4,0,0.2,1)`.

## 0. Qué cambió en la v1.1 (pedido de Andrés, 2026-12-03)
1. **El área de archivos es un panel, como el de Ajustes:** donde están las carpetas y los archivos va un cajón con **radio 22, fondo blanco 4 %, sin borde ni sombra**, separado **6** del lateral y **12** del borde derecho y de abajo de la ventana. Se quita la línea vertical que separaba el lateral. La barra de estado ("<n> elementos") y la franja de confirmar van **dentro** del panel. El panel de detalles (si está abierto) queda a la derecha, fuera del cajón. Así Ajustes y Archivos se leen igual: navegación sobre el fondo de la ventana y el contenido en su panel.
2. **"Buscar aquí" centrado en la ventana** (no al lado de los botones): ancho **30 % de la ventana, entre 240 y 420**, alto 36. La ruta en pastillas no pasa por debajo: se corta con "…" antes de llegar a la búsqueda.
3. **Controles de la ventana en la píldora del sistema** (`os-ventanas.md` § 2), no en círculos sueltos: alto 32, radio 16, fondo blanco 9 %; botones 34 × 26, radio 13, icono blanco 80 %; ratón encima blanco 24 % e icono pleno; presionado 32 %; Cerrar con ratón encima en **Nova** con el icono en Night. Maximizada: Restaurar.
4. **Maximizar, minimizar y cerrar funcionan como cualquier ventana:** maximizada, sin radio ni borde, hasta el borde de la Barra, fondo 97 % y Aura baja a la Barra; doble clic en el espacio libre de la cabecera maximiza o restaura; minimizar viaja al icono de la Barra.
5. **Iconos:** en el panel, las carpetas y los tipos de archivo son **Orbit** (con su versión vacía y con contenido); en el lateral siguen los de línea.

**Cómo se construye la cabecera:** Archivos no lleva la barra de título de KWin encima (como pasó con Ajustes, la búsqueda centrada no cabe en ella). Usar el marco de Borealis **sin barra de título** (conserva radio 16, borde, sombra y bordes para estirar, como se hizo en Ajustes v2.1) y que la app dibuje su cabecera de 58. **La píldora debe ser exactamente la del marco** (mismas medidas, iconos y grosores; con líneas simples, nítida a 125 %): si se nota distinta de la de otras ventanas, avisar a diseño antes de seguir.

## ⚠️ Lenguaje
- **"Archivos"** (nunca "Explorador" ni "Finder"), **"Papelera"**, **"Este PC"**, **"Carpeta nueva"**, **"Vista rápida"**, **"Mover a la Papelera"**.

## 1. Estructura de la ventana
- Marco de Borealis sin barra de título (§ 0). **Cabecera** (alto 58): a la izquierda **Atrás · Adelante** (círculos de 36) y la **ruta en pastillas** (la carpeta actual en **Montserrat 700, 18**, las anteriores en 15/600; clic en una va ahí; el aro no se corta) · al **centro de la ventana** **"Buscar aquí"** (busca dentro de la carpeta actual) · a la derecha **Carpeta nueva** · **Cuadrícula / Lista** · **Detalles** · **píldora de controles**. El resto de la cabecera se arrastra para mover la ventana.
- **Panel izquierdo** (ancho 206):
  - **TUS CARPETAS:** Inicio, Documentos, Descargas, Imágenes, Música, Videos, Escritorio.
  - **DISCOS:** Este PC (con barra de espacio libre), memorias USB (con botón **Expulsar**) y las **carpetas de nube detectadas** (§ 7).
  - línea · **Papelera** (con el número de elementos).
  - Filas de **30 de alto con 8 px entre ellas**, para que el aro de una no se monte sobre la vecina ni sobre la carpeta abierta. **Nombres largos en una línea con "…"**; el nombre completo en la etiqueta emergente. La carpeta abierta: icono y nombre en el **color de énfasis**.
  - **Ancho ajustable:** arrastrar la línea divisoria (al pasar el ratón se resalta en el color de énfasis). **Mínimo 170, máximo 360**; doble clic vuelve a 206; se recuerda.
- **Panel de archivos** (§ 0.1) con la **barra de estado** arriba, dentro del panel: "<n> elementos" (o "<n> resultados de «x» en <carpeta>"); en Este PC, espacio libre; en la Papelera, botón **"Vaciar la Papelera"**.
- **Panel de detalles** (opcional, 230 a la derecha): vista previa, tipo, tamaño, "Contiene" (carpetas), cambiado, dónde está; con varios elegidos: "<n> elementos elegidos" + acción.

## 2. Vistas
- **Cuadrícula:** celdas de 112, miniatura 72 × 56; imágenes y videos con su miniatura real.
- **Lista:** filas de 44 (radio completo) con **títulos de columna**. Por defecto **Nombre · Tamaño · Cambiado**; botón al final de los títulos para **elegir columnas**: se suman **Tipo** y **Creado**; el Nombre siempre se queda. Clic en un título ordena por esa columna; otro clic invierte.
- **Carpetas:** en el **color de énfasis**; **rellenas si tienen contenido, en contorno si están vacías**.
- Elegido: tinte del color de énfasis. Ratón encima: `#26212B`. **El aro solo va en el elemento con el foco**; los demás elegidos llevan solo el tinte.
- Vacío: icono grande tenue + "Esta carpeta está vacía" + "Arrastra archivos aquí o crea una carpeta con el botón de arriba." (Papelera: "La Papelera está vacía · Lo que borres llega aquí y se puede recuperar.")

## 3. Elegir y actuar
- **Clic** elige uno; **"Shift" + clic** un rango; **"Ctrl" + clic** suma o quita; **"Shift" + flechas**; **"Ctrl" + "A"**; **arrastrar en un espacio vacío dibuja un recuadro** (borde 2 px del color de énfasis, relleno al 18 %).
- **Doble clic / "Enter"** abre (carpeta → entra; archivo → su app predeterminada, que muestra su propio icono). **Un .exe abre Portal (la app), "Programas de Windows"**, que dice qué esperar antes de instalarlo. **"Espacio" = Vista rápida**: el archivo grande sobre velo con desenfoque, sin abrir ninguna app; "Espacio" o "Esc" cierran.
- **Clic derecho** sobre uno: Abrir · Vista rápida · Copiar · Cortar · Cambiar nombre · Mover a la Papelera · Detalles. Sobre varios: Copiar <n> · Cortar <n> · Mover <n> a la Papelera. En vacío: Carpeta nueva · Pegar · Elegir todo · Ver como lista/cuadrícula.
- **Cambiar nombre ("F2"):** campo en el lugar del nombre, con el nombre elegido sin la extensión; **el campo crece y se encoge en vivo con el texto**; "Enter" guarda, "Esc" cancela.
- **Carpeta nueva:** nace con el nombre listo para escribir.
- **Arrastrar** a una carpeta (del contenido o del panel izquierdo) mueve; a otro disco, copia. A la Papelera del panel, la manda allá.
- **Copias largas:** el avance va en **Aura** con su aro de progreso (nunca una ventana aparte).
- **Papelera:** Restaurar · Eliminar para siempre · Vaciar. **Lo que no tiene vuelta atrás se confirma en una franja** arriba de los archivos (Melon), con el foco en "Cancelar". En memorias USB, "Mover a la Papelera" avisa que se borra para siempre.
- **Expulsar:** Aura dice "Ya puedes retirar «<nombre>»".
- "Retroceso" sube un nivel. Atajos estándar de copiar, cortar y pegar.

## 4. Color de énfasis
Archivos usa el color de énfasis de Ajustes › Apariencia (Lily por defecto · Peach · Melon · Neptune · Aurora verde) en carpetas, elegidos, checks, vista previa de soltar y la línea del panel. **El aro de foco siempre es el degradado.**

## 5. Etiqueta emergente Borealis
En todos los botones, nombres cortados e insignias: píldora `#2A2430`, texto 13/600, relleno 8 × 15, borde 1 px del color de énfasis al 65 %, sombra `0 12px 32px rgba(0,0,0,.65)`; a los 350 ms, encima (debajo si no cabe); se va al hacer clic.

## 6. Escritorio
Los iconos del escritorio (Papelera, Este PC, Mi carpeta) abren aquí (ver `os-ventanas.md` § 6).

## 7. Nube en la alfa 1 (decisión de Andrés, 2026-11-15)
- **Borealis no conecta servicios de nube por su cuenta en la alfa.** La persona instala la app oficial de su servicio (Dropbox, Nextcloud, pCloud, MEGA) desde la tienda, y **Archivos detecta la carpeta que esa app crea y la muestra sola en DISCOS** con el icono de nube y el nombre del servicio.
- Las insignias de estado, la columna "Estado" y "Tener siempre en este PC" del prototipo **quedan para después** (diseño guardado; no se construye ahora).

## 8. Fuera de la v1
Pestañas, carpetas de red, comprimir, etiquetas, conexión propia a nubes.

## 9. Lite (LXQt)
La misma app. Sin desenfoque en la Vista rápida (velo 94 %); sin recorridos (fundidos de 120 ms). Búsqueda solo por nombre.

## 10. Cómo se construye (para dev)
- **App propia en Qt 6 / QML** sobre KIO (o GIO en Lite si KIO pesa), la misma en Plasma y LXQt. Miniaturas con el servicio de miniaturas del sistema. Abrir con la app predeterminada por xdg.
- Registrarla como **gestor de archivos predeterminado** (incluidos los diálogos "Abrir carpeta" que lo pidan).
- Papelera estándar de freedesktop (compatible con la del sistema).
- Detección de nubes: carpetas conocidas de esas apps en la carpeta personal (`~/Dropbox`, `~/Nextcloud`, `~/pCloudDrive`, `~/MEGA`…).
- **Puntos a probar y traer a diseño:** que no se congele con carpetas grandes o lentas; miniaturas de video en la máquina virtual; arrastrar desde Archivos a otras apps.

## Para validar
- Elegir varios con "Shift", "Ctrl" y recuadro; moverlos a otra carpeta y a la Papelera; restaurarlos.
- Cambiar un nombre por uno más largo (el campo crece).
- Lista: sumar Tipo y Creado; ordenar.
- Ajustar el ancho del panel; nombres largos con "…".
- Copiar un archivo grande: avance en Aura.
- Cambiar el color de énfasis en Ajustes y ver Archivos cambiar.
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
