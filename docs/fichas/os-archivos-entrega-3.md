# Entrega a dev (Borealis OS): Archivos · entrega 3 · v1.1 (2026-12-08)

**Base:** `os-archivos.md` v1.2 + `os-archivos-velocidad.md` + `os-parche-grosor-texto.md`. Esta ficha **no cambia el aspecto** de Archivos: suma lo que falta para cerrarlo.
**Aura:** `os-aura.md` § 7 (canal de tareas: nombre · % · tiempo, borde que se llena con el degradado, aviso al terminar).
**Decisiones:** `os-decisiones-diseno.md` › "Archivos · entrega 3".

## 0. Respuestas a dev (v1.1 de esta ficha, aprobadas por Andrés, 2026-12-08)
1. **Este PC:** "Este PC" en el lateral (y el icono del escritorio) abre la **vista de discos (Horizonte)**, como ya estaba decidido. **Entrar a la tarjeta del disco del sistema** sí abre la raíz del disco. Arriba, dentro del panel, va una franja fija: "Estos son archivos del sistema. Tus cosas están en Inicio" con el botón **Ir a Inicio**. La franja no se puede cerrar y solo sale en la raíz, no en sus subcarpetas.
2. **Tarjeta de nube sin cuota:** **solo el cielo** con estrellas, sin aurora, sin línea de luz y sin %. Lleva el nombre del servicio y el texto **"Se sincroniza con su app"**. Reemplaza el "icono grande sobre Night" de § 5.
3. **Horizonte:** el nombre del disco va en una línea, con "…" y el nombre completo en la etiqueta emergente. En medianos, ancho fijo. Todas las tarjetas son del mismo tamaño. Se quita la línea de arriba "Disco del sistema · … libres". **Se queda "247 GB libres de 924 GB"**.
4. **Vista rápida:** hasta el **86 % del ancho y el 78 % del alto** de la ventana, con una sombra más suave.
5. **Cancelar en Aura:** un botón redondo **"×"** a la derecha de cada tarea, en EN CURSO de la Aura abierta.
   - **Siempre visible**, no solo al pasar el ratón, para quien usa teclado.
   - Lleva la etiqueta emergente "Cancelar".
   - **No pide confirmación**, porque cancelar no deja nada a medias.
   - Aura dice: "Se copiaron 120 de 248. Cancelaste el resto".
   - **Pausar** queda solo en el detalle de la tarea.
6. **Copias instantáneas** (el mismo disco, o cualquier tarea de menos de 1 s): **no se muestra nada en Aura**. El archivo nuevo aparece ya elegido y con el tinte de 1,2 s de la ficha de velocidad. **Excepción:** si el destino no está a la vista (por ejemplo, al soltar sobre una carpeta o un disco del lateral), sale en Aura una línea corta **"Copiado en «Documentos»"**, que dura lo normal de un aviso.
7. **Nombre de los discos:** se queda como en § 4. Las memorias USB y los discos externos cambian su **nombre real**, guardado en el disco. Es lo que la persona espera viniendo de Windows, y el nombre la acompaña a otro PC o al televisor. Un nombre que solo recordara Borealis se perdería al conectar el disco en otro equipo. **"Este PC" se queda fijo** (se quita el apodo del disco del sistema). *Si dev ve un riesgo técnico real con udisks2, que lo diga antes de cambiar el enfoque.*
8. **Buscar en todo el equipo:** dejar Dolphin oculto para "Ver todos en Archivos" se acepta **como parche temporal**. Diseño lo convierte en la **entrega 4 de Archivos**: una píldora en la búsqueda para elegir entre "En esta carpeta" y "En todo el PC", con resultados en la misma vista. Cuando llegue, Dolphin se desinstala.
9. **"Conectaste «nombre»"** lo dice el sistema, no Archivos, con el botón **Abrir en Archivos**. Va en la ficha de respuestas de Barra, Aura, Centro rápido y Todas las apps. Archivos solo hace la animación de llegada de la tarjeta si Este PC está abierto.

## Orden sugerido (cada paso se puede probar solo)
1. Color de énfasis desde Ajustes (§ 1), porque es el más corto.
2. Abrir con (§ 2).
3. Copias, movidas y Papelera en Aura, con conflictos y Deshacer (§ 3).
4. Cambiar nombre de discos (§ 4).
5. Nube (§ 5).
6. Programas de Windows por Portal (§ 6).
7. Arrastrar entre apps y mensajes de error (§ 7 y § 8).

---

## 1. Color de énfasis desde Ajustes
- Archivos lee el color de Ajustes › Apariencia y **cambia en vivo**, sin reiniciar. Debe tardar menos de 200 ms y no debe parpadear.
- Se va el **Lily fijo** de los títulos del lateral (TUS CARPETAS, DISCOS), que era temporal (decisión 4 de dev).
- El color se aplica en:
  - carpetas;
  - el tinte de lo elegido;
  - el recuadro de selección;
  - checks;
  - el punto del menú Ver;
  - la línea del divisor;
  - el aro de disco del lateral;
  - la aurora **no** (siempre degradado Melon → Peach → Lily);
  - el brillo de llegada de un disco;
  - la etiqueta emergente (borde al 65 %).
- **No cambian:** el aro de foco (siempre degradado) y Nova (lleno o error).
- **Aurora verde:** como es un degradado, en carpetas y tintes se usa su color medio; el degradado completo se ve solo en botones principales.

## 2. Abrir con
- **Clic derecho › Abrir con ▸**: submenú con las apps que abren ese tipo de archivo. La predeterminada va primero con "(predeterminada)". **Cada app muestra su propio icono**, sea nuestra o de terceros.
  - Debajo, tras una línea: **"Elegir otra app…"**.
  - Con varios archivos elegidos del mismo tipo, el submenú aparece igual. Si son de tipos distintos, solo aparece "Abrir".
- **"Elegir otra app…"** abre una ventana Borealis pequeña (cabecera de 48, píldora con solo cerrar):
  - título "Abrir «informe.pdf» con";
  - lista de apps con icono y nombre: primero las recomendadas, luego "Otras apps" plegado;
  - casilla **"Usar siempre para archivos .pdf"**, apagada por defecto;
  - botones **Cancelar** y **Abrir** (este en degradado).
- **Si ninguna app lo abre:** "No hay ninguna app para abrir archivos .xyz" y un botón **"Buscar en la Tienda"** que abre la Tienda filtrada por ese tipo.
- **Detalles** (clic derecho › Detalles) muestra "Se abre con: <icono> <app>" y el enlace "Cambiar".
- Lo que se elija aquí es **lo mismo** que Ajustes › Apps › Apps predeterminadas: una sola fuente, no dos listas.
- **Cómo:** con `KApplicationTrader` / `KIO::OpenUrlJob` en Plasma y xdg-mime en Lite. "Usar siempre" escribe en `mimeapps.list`. Las apps Flatpak cuentan como cualquier otra.

## 3. Tareas largas en Aura
**Regla:** Archivos nunca abre una ventana de progreso. Si una tarea dura **más de 1 s**, su avance pasa a Aura; si dura menos, no se muestra nada.

| Tarea | Texto en Aura | Al terminar |
|---|---|---|
| Copiar | "Copiando 248 archivos a «USB de Andrés»" · 42 % · "faltan 3 min" | "Listo: 248 archivos en «USB de Andrés»" + **Abrir carpeta** |
| Mover | "Moviendo 12 archivos a «Documentos»" | "Listo: 12 archivos en «Documentos»" |
| Mover a la Papelera (muchos) | "Moviendo 1 300 archivos a la Papelera" | "Listo" + **Deshacer** |
| Vaciar la Papelera | "Vaciando la Papelera" | "La Papelera está vacía" |
| Expulsar | "Guardando lo pendiente en «USB»…" | "Ya puedes retirar «USB»" |

- **Clic en la tarea en Aura** muestra el detalle: archivo actual, velocidad en lenguaje humano ("38 MB por segundo"), y los botones **Pausar** y **Cancelar**.
  - Cancelar deja todo como estaba: borra el archivo a medias y **no** toca lo que ya llegó completo. Aura lo dice: "Se copiaron 120 de 248. Cancelaste el resto".
- **Varias tareas a la vez:** Aura las agrupa ("2 tareas · 61 %"). En el detalle aparece una fila por tarea.
- **Cerrar Archivos no cancela nada.** La tarea sigue en Aura.
- **Apagar con tareas en curso:** entra en el flujo "Antes de apagar" (pendiente de Andrés) como "Archivos está copiando 248 archivos".

### 3.1 Antes de empezar (evitar errores a mitad de camino)
- **No cabe:** si no hay espacio, no se empieza la copia y se avisa en Aura, en Nova: "No cabe en «USB»: faltan 3,2 GB".
- **Archivo de más de 4 GB hacia una memoria FAT32:** "«video.mkv» pesa más de 4 GB y «USB» no admite archivos tan grandes". El resto de la copia sigue. *(Este error lo sufre mucha gente en Windows sin entender por qué.)*
- **Sin permiso de escritura:** "No puedes guardar en «Sistema»" y no empieza.

### 3.2 Conflictos (ya existe un archivo con ese nombre)
- Se resuelve en una **ventana pequeña dentro de Archivos**, no en Aura, porque es una decisión. Mientras tanto, la tarea queda en pausa en Aura con el texto "Esperando tu respuesta".
- Contenido: título "«foto.jpg» ya existe en «Imágenes»", y las dos versiones lado a lado (miniatura, tamaño, fecha; **la más nueva marcada**).
- Botones:
  - **Reemplazar**;
  - **Conservar ambos** (en degradado): la nueva queda como "foto (2).jpg";
  - **Saltar**.
- Casilla "Hacer lo mismo con los 14 que faltan" (solo si hay más de uno).
- **Carpeta sobre carpeta con el mismo nombre:** se juntan, sin preguntar por la carpeta. Solo se pregunta por los archivos que choquen.

### 3.3 Deshacer
- **"Ctrl" + "Z"** deshace lo último: mover, cambiar nombre, mover a la Papelera, carpeta nueva o pegar.
- Aura ofrece **Deshacer** durante 6 s tras mover a la Papelera o mover archivos.
- No se puede deshacer vaciar la Papelera ni borrar en una memoria sin Papelera. Esos casos piden confirmar antes: "Esto los borra para siempre".
- **Cómo:** `KIO::FileUndoManager` cubre esto en Plasma. En Lite, una pila propia de las últimas 10 acciones.

## 4. Cambiar nombre de discos (🆕)
**La idea:** a una memoria USB o a un disco externo se le cambia el nombre **de verdad**, guardado en el propio disco, así se ve igual en otro PC, en Windows o en un televisor. **"Este PC" se queda fijo.**

### 4.1 Dónde
- Clic derecho sobre el disco, en el lateral o en su tarjeta de Este PC: **Abrir · Cambiar nombre · Expulsar · Detalles**.
- **"F2"** con el disco elegido.
- Se edita en el lugar del nombre, igual que con un archivo (§ 3 de v1.2): el campo crece con el texto, "Enter" guarda y "Esc" cancela.

### 4.2 Qué se puede, según el disco

| Disco | Qué cambia | Límite | Contraseña |
|---|---|---|---|
| Memoria USB, tarjeta SD, disco externo | Nombre real del disco (etiqueta) | Depende del formato (tabla 4.3) | No |
| Disco interno que no es del sistema | Nombre real | Depende del formato | Sí (pide la de administrador una vez) |
| **Disco del sistema ("Este PC")** | **No se puede**: "Cambiar nombre" no aparece en su menú | — | — |
| Carpeta de nube | No se puede: el nombre es del servicio | — | — |
| Disco de solo lectura (CD, DVD, memoria bloqueada) | No se puede: "Cambiar nombre" aparece apagado, con la etiqueta emergente "Este disco es de solo lectura" | — | — |

**Disco del sistema:** siempre se llama "Este PC". Tampoco se toca su etiqueta real (en Kinoite es `fedora`), porque el arranque y las actualizaciones pueden depender de ella.

### 4.3 Límites por formato (se avisan antes, no con un error después)

| Formato | Máximo | Qué pasa |
|---|---|---|
| FAT32 (casi todas las USB) | 11 caracteres, se guarda en **MAYÚSCULAS** | Mientras escribe, debajo del campo: "Se verá como «FOTOS 2026»" |
| exFAT | 15 | — |
| NTFS | 32 | — |
| ext4 | 16 | — |
| btrfs | 255 (se limita a 32 por diseño) | — |

- **Contador** discreto a la derecha del campo cuando quedan 5 o menos ("3"). Al llegar al límite no se puede escribir más: no hay que mostrar ningún error.
- **Caracteres no permitidos** (en FAT y exFAT: `* ? / \ | : " < > .` y similares): no se escriben, y aparece la etiqueta emergente "Este disco no admite «:»".
- **Las tildes y la ñ** en FAT32 pueden verse mal en otros equipos. Debajo del campo: "En otros equipos podría verse sin tildes". Es un aviso, no un bloqueo.
- **Nombre vacío** = vuelve al nombre de fábrica ("Memoria USB").

### 4.4 Si el disco está en uso
- Algunos formatos (NTFS, a veces FAT) necesitan **soltar el disco un instante** para cambiarle el nombre. Archivos lo hace solo: lo suelta, cambia el nombre y lo vuelve a conectar. La persona solo ve una espera corta en el nombre, con los tres puntos animados.
- **Si hay una copia en curso con ese disco:** "Cambiar nombre" queda apagado, con la etiqueta emergente "Espera a que termine la copia".
- **Si otra app lo tiene abierto:** "«Fotos» está usando «USB». Ciérrala y vuelve a intentarlo". Nombra la app, no un proceso.
- Al terminar, Aura: **"Ahora se llama «Viaje 2026»"**. Si la persona estaba dentro del disco, sigue dentro (la ruta cambia, pero Archivos la sigue).

### 4.5 Cómo (para dev)
- `udisks2`: `org.freedesktop.UDisks2.Filesystem.SetLabel`. Para formatos que no lo permiten montados: `Unmount` → `SetLabel` → `Mount`, y se sigue la nueva ruta de montaje (`/run/media/<usuario>/<etiqueta>`).
- Para los discos removibles alcanza con la regla de polkit para la persona activa. Los internos piden `auth_admin_keep`.
- En Lite: lo mismo vía udisks2 (está en LXQt).

## 5. Nube
Sigue la decisión de la alfa: **Borealis no conecta nubes por su cuenta**. Archivos muestra lo que la app oficial del servicio deja en el equipo.

- **Detección:** `~/Dropbox`, `~/Nextcloud`, `~/pCloudDrive`, `~/MEGA`, y además Google Drive vía `rclone`/Insync si existe la carpeta.
  - Se vigila la carpeta personal: si la persona instala Dropbox **con Archivos abierto**, la nube aparece sola en DISCOS con la animación de llegada de disco (v1.2).
- **En DISCOS y en Este PC:** icono de nube del servicio (su propio icono, regla de terceros), nombre del servicio y tipo "Carpeta de nube".
- **Tarjeta en Este PC:**
  - **Si la cuota se puede leer** (pCloud y MEGA se montan como disco y dan espacio libre): tarjeta Horizonte normal ("1,2 TB libres de 2 TB").
  - **Si no se puede leer** (Dropbox, Nextcloud, que son carpetas normales): **solo el cielo**, sin aurora, sin línea de luz y sin %, y el texto **"Se sincroniza con su app"**. Nunca se muestra una cifra inventada.
- **Si la app del servicio está cerrada:** el icono de nube va en gris, y en la tarjeta: "Abre Dropbox para sincronizar" + botón **Abrir Dropbox**.
- **Quitar de DISCOS:** clic derecho › "Ocultar de Discos". Se puede volver a mostrar desde Ajustes de Archivos. No borra nada.
- **Siguen fuera:** insignias de sincronización por archivo, columna Estado y "Tener siempre en este PC".

## 6. Programas de Windows por Portal
- **Doble clic en `.exe` o `.msi`:** Archivos no intenta abrirlo. Abre **Portal** en "Programas de Windows" con ese archivo ya cargado. Portal dice qué esperar antes de instalar (esa pantalla es de Portal y no se diseña aquí).
- **En la vista:** los `.exe` muestran el icono propio del programa si Portal lo puede extraer. Si no, el icono Orbit de "programa de Windows". Tipo en Detalles: "Programa de Windows".
- **Clic derecho:** la primera opción es **"Abrir con Portal"** (en lugar de "Abrir"). Abrir con ▸ también lista Portal como predeterminada.
- **Si Portal no está listo** (por ejemplo, Wine aún sin preparar): Portal lo dice con sus palabras ("Preparando Programas de Windows, tarda un par de minutos la primera vez"). Archivos no muestra ningún error.
- **Arrastrar un .exe sobre el icono de Portal** en la Barra también funciona.
- **Cómo:** se registra Portal en `mimeapps.list` para `application/x-ms-dos-executable`, `application/x-msi` y `application/x-msdownload`.

## 7. Arrastrar y soltar con otras apps
- Se puede arrastrar desde Archivos a cualquier app (adjuntar en el correo, subir en el navegador, insertar en un documento) y desde otras apps a Archivos (una imagen del navegador se guarda como archivo).
- **Al arrastrar entre discos distintos se copia, y en el mismo disco se mueve.** Mientras arrastra, junto al cursor aparece una píldora pequeña que dice **"Copiar"** o **"Mover"**. "Ctrl" fuerza copiar y "Shift" fuerza mover.
- Soltar sobre una carpeta: la carpeta se resalta con el tinte del énfasis tras 600 ms sobre ella, y si se espera 1 s más, se abre.
- Soltar sobre un disco del lateral copia a su raíz.

## 8. Mensajes de error (lenguaje humano, siempre con salida)
| Caso | Mensaje | Botón |
|---|---|---|
| Sin permiso para abrir | "No tienes permiso para abrir «x»" | **Detalles** (dice de quién es) |
| Archivo que ya no existe | "«x» ya no está. Puede que se haya movido o borrado" | **Actualizar** |
| Disco retirado sin expulsar | Aura: "Retiraste «USB» sin expulsarla. La próxima vez, expúlsala primero para no perder nada" | — |
| Disco con errores | "«USB» tiene errores y solo se puede leer" | **Abrir de todas formas** |
| Nombre no permitido en archivo | Al escribir `/`, no se escribe; etiqueta emergente "Los nombres no pueden llevar «/»" | — |

Los errores nunca van en una ventana que bloquee. Usan Aura, o la barra de estado del panel en Nova.

## 9. Fuera de esta entrega (no olvidar)
- Formatear discos: es tarea de Ajustes › Almacenamiento, no de Archivos.
- "Abrir en Terminal": la persona de Borealis no lo necesita. Se puede evaluar como opción avanzada más adelante.
- Pestañas, carpetas de red, comprimir y etiquetas (siguen en § 8 de v1.2).
- Insignias de nube por archivo.

## Para validar
1. Cambiar el color en Ajustes con Archivos abierto: cambia todo menos el aro de foco y Nova, sin parpadeo, y los títulos del lateral ya no son Lily.
2. Clic derecho en un PDF › Abrir con: salen las apps con su icono. "Elegir otra app…" con "Usar siempre" activado hace que el doble clic use la nueva, y Ajustes › Apps predeterminadas también la muestra.
3. Abrir un `.xyz` sin app: aparece "Buscar en la Tienda".
4. Copiar 5 GB a una USB: el avance va en Aura. Cerrar Archivos no corta la copia. Pausar y Cancelar funcionan, y cancelar no deja archivos a medias.
5. Copiar un archivo de 5 GB a una USB FAT32: aparece el aviso claro y el resto se copia.
6. Copiar sobre archivos que ya existen: ventana de conflicto con "Conservar ambos" → "foto (2).jpg", y "Hacer lo mismo con los demás" funciona.
7. Mover a la Papelera y luego "Ctrl" + "Z": vuelven a su sitio.
8. Cambiar nombre de una USB FAT32 escribiendo "fotos del viaje": el campo se detiene en 11, el contador baja y el aviso dice "Se verá como «FOTOS DEL V»". Al sacarla y conectarla en otro equipo, se llama igual.
9. Cambiar nombre de una USB NTFS mientras está abierta en Archivos: se suelta y vuelve sola, y la vista sigue dentro.
10. El disco del sistema no ofrece "Cambiar nombre". "Este PC" abre Horizonte. Al entrar a su tarjeta se ve la raíz con la franja "Tus cosas están en Inicio", e **Ir a Inicio** funciona.
11. Instalar Dropbox con Archivos abierto: la nube llega sola a DISCOS, la tarjeta muestra solo el cielo con "Se sincroniza con su app", y "Abre Dropbox" aparece si la app está cerrada.
12. Doble clic en un `.exe`: abre Portal con ese archivo.
13. Arrastrar un archivo a Firefox para subirlo: funciona, y la píldora del cursor dice "Copiar" o "Mover" según corresponda.
14. Cancelar con la "×" de Aura: no pide confirmación, y Aura dice cuántos se copiaron. Una copia instantánea a la carpeta abierta no muestra nada en Aura (el archivo aparece elegido). Soltar sobre una carpeta del lateral sí muestra "Copiado en «…»".
15. Vista rápida de una foto grande: ocupa como máximo el 86 % × 78 % de la ventana.
