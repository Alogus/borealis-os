# Entrega a dev (Borealis OS): Fondo con imagen propia (2026-12-16)

**Aprobado por Andrés (2026-12-16).** Prototipo: https://claude.ai/artifact/F51UufArqxaFyDaTJp8L3U › Apariencia › Fondo del escritorio (la tarjeta "Tu imagen").
**Relacionadas:** `os-ajustes.md` § 7.1 (subpanel con miniaturas; esta ficha lo amplía), `os-fondos-pantalla.md` (los fondos de Borealis), `os-archivos-entrega-3.md` (menú de clic derecho), `os-aura.md` (avisos).
**Dónde va:** la parte de Ajustes, junto con los fondos; la de Archivos, dentro de la entrega 3 (menú de clic derecho).

## 1. Ajustes › Apariencia › Fondo del escritorio
### 1.1 La tarjeta "Tu imagen"
- Es **la primera** de la cuadrícula, antes de los fondos.
- Mismo tamaño que las demás miniaturas (§ 7.1), con la imagen reemplazada por un recuadro de 180 × 101 con **borde punteado de 2 px** (blanco al 30 %), fondo blanco al 3 %, un **"+"** de 22 y el texto "Agregar una imagen" (12/600). Debajo, el nombre **"Tu imagen"** y la línea pequeña "Desde tus archivos".
- **Clic o "Enter"** → abre el selector de archivos del sistema (el portal de archivos; con Archivos como selector cuando esté), **filtrado a imágenes** (JPG, PNG, WebP, HEIC si el sistema lo lee) y abierto en **Imágenes**.
- **Arrastrar** una imagen desde Archivos (o desde otra app) sobre el subpanel hace lo mismo. Mientras se arrastra encima, el subpanel muestra un borde punteado Lily de 2 px.
- La ayuda de arriba suma: "Pasa el ratón para verlo detrás de Ajustes · clic para elegirlo · **o arrastra aquí una imagen**".
- Si lo elegido no es una imagen: "Eso no es una imagen. Prueba con una foto JPG, PNG o WebP." Si no se puede abrir: "No pudimos abrir esa imagen. Prueba con otra."

### 1.2 Vista previa "Tu imagen" (subpanel)
Al elegir la imagen se abre un subpanel con título **"Tu imagen"** y "Volver". **La imagen ya se ve en el escritorio real**, detrás de Ajustes (enfocar = ver).
- Texto: "Así se ve en tu escritorio. Míralo también detrás de Ajustes."
- **Vista grande:** 16:9, todo el ancho del panel menos 40, alto 270, radio 16, borde 1 px blanco al 12 %, con la imagen tal como quedaría.
- **Fila "Cómo se acomoda"** con selector de 2 opciones:
  - **Llenar** (predeterminada): "Llena la pantalla; puede recortar un poco los bordes."
  - **Completa**: "Se ve completa; lo que sobra a los lados va en Night."
  - Cambiar la opción actualiza la vista grande y el escritorio al instante. En KDE: Llenar = "Recortar a escala" y Completa = "Ajustar a escala" con color de fondo Night #171519.
- **Imagen pequeña** (menor que la pantalla principal en ancho o en alto): franja Melon (fondo al 14 %, borde al 45 %, radio 16): "Esta imagen es pequeña para tu pantalla (<ancho> × <alto>) y puede verse borrosa. Puedes usarla igual." No bloquea.
- Línea pequeña (13/400, blanco 55 %): "<nombre> · <ancho> × <alto>. Borealis guarda una copia: puedes mover o borrar el archivo original."
- Botones: **Cancelar** · **Usar como fondo** (degradado de la mezcla).
  - **Usar como fondo:** se aplica, el subpanel vuelve a la cuadrícula y la imagen queda **primera después de "Tu imagen"**, elegida (check), con la línea pequeña **"Tuya"**.
  - **Cancelar**, "Volver" o "Esc": vuelve el fondo que estaba y no se guarda nada.

### 1.3 Tus imágenes en la cuadrícula
- Van después de "Tu imagen" y antes de los fondos de Borealis, **la más reciente primero**. Su miniatura respeta cómo se acomoda (Llenar o Completa).
- Pasar el ratón o enfocarlas: igual que los demás fondos (se ven en el escritorio).
- **Quitar:** al pasar el ratón o con el foco aparece una **"×"** en un círculo de 24 (Night al 85 %) **arriba a la izquierda** de la miniatura (el check está a la derecha). Etiqueta emergente: "Quitar de la lista". Quita la imagen de la lista y borra la copia; **el archivo original no se toca**. Si era el fondo actual, vuelve el predeterminado. Con teclado: "Suprimir" sobre la miniatura enfocada.
- Para cambiar cómo se acomoda una imagen ya guardada: clic derecho sobre ella › "Cómo se acomoda…" abre de nuevo la vista previa.

### 1.4 La copia
- Al usarla, Borealis **copia** la imagen a `~/.local/share/wallpapers/borealis-propias/` (nombre original + número si se repite). El fondo apunta a la copia, no al original.
- Se guardan hasta **12**. Al llegar a 13, se borra la más vieja que no esté en uso, sin preguntar.
- Fondo de bloqueo "Igual al escritorio" también usa la copia.

## 2. Archivos › clic derecho sobre una imagen
- Nueva opción **"Usar como fondo del escritorio"**, después de "Abrir con ▸" y antes de "Copiar". Solo aparece con **una** imagen elegida.
- Al elegirla, se aplica **de una vez** en modo **Llenar** (sin abrir Ajustes), con la misma copia del § 1.4. Queda primera en "tus imágenes" de Ajustes.
- **Aura** avisa (nivel 1 de `os-avisos-y-permisos.md`): icono de Archivos · "Listo, es tu fondo" · botones **Deshacer** (vuelve al fondo anterior y quita la copia) y **Ajustar** (abre Ajustes en la vista previa del § 1.2 con esa imagen, para elegir Completa).
- Si la imagen es pequeña para la pantalla, el aviso de Aura lo dice: "Listo, es tu fondo. Es pequeña para tu pantalla y puede verse borrosa", con los mismos botones.
- En Vista rápida de una imagen, el mismo "Usar como fondo del escritorio" va en su menú de "…".

## 3. Para validar
1. "Tu imagen" abre el selector en Imágenes y solo muestra imágenes. Al elegir una, el escritorio ya la muestra detrás de Ajustes.
2. Llenar / Completa cambia la vista grande y el escritorio al instante. Completa deja los bordes en Night.
3. Una imagen de 1200 × 675 en una pantalla de 1920 × 1080 muestra el aviso Melon, y se puede usar igual.
4. "Cancelar" vuelve al fondo anterior. "Usar como fondo" la deja primera con "Tuya".
5. Borrar el archivo original: el fondo sigue igual.
6. La "×" la quita de la lista. Si era el fondo actual, vuelve el predeterminado.
7. Arrastrar una imagen desde Archivos sobre el subpanel funciona igual que "Tu imagen".
8. En Archivos, clic derecho › "Usar como fondo del escritorio" la aplica. "Deshacer" en Aura vuelve al anterior, y "Ajustar" abre la vista previa en Ajustes.
9. Con teclado: llegar a "Tu imagen", "Enter" abre el selector, y "Suprimir" quita una imagen propia.
