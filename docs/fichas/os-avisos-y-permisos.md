# Entrega a dev (Borealis OS): niveles de aviso, permisos y "Confirma que eres tú" (2026-12-11)

**Aprobado por Andrés (2026-12-11):** "Lo veo bien, enviémoslo así… y la iteramos sobre el uso real de la beta si es necesario."
**Lámina:** https://claude.ai/artifact/2WGPQ6Fo9t4UPxEFVMJU6P · **Prototipo interactivo:** https://claude.ai/artifact/HnQPoq2YijYF88THCYMTcK
**Cuándo:** ahora, **dentro de la entrega 3 de Archivos**. Reemplaza su § 8 ("Mensajes de error") y se hace en su paso 7. La ventana "Confirma que eres tú" (§ 5) también la necesita el cambio de nombre de discos internos (entrega 3 § 4).
**Por qué:** en dev, los avisos de carpetas restringidas salían en una franja delgada arriba de la ventana y no se leían.

## 1. La regla: cada aviso va a un solo lugar
Hay que responder dos preguntas: **¿la persona puede ver lo que buscaba?** y **¿le pide hacer algo?**

| Nivel | Cuándo | Dónde |
|---|---|---|
| **1 · Aura** | Ya pasó y no pide nada | Línea dentro de Aura; la tarjeta solo si hace clic |
| **2 · Franja del panel** | Se puede ver el lugar, pero tiene una condición que hay que tener presente | Arriba del contenido, dentro del panel |
| **3 · Estado del panel** | No se puede ver nada del lugar | El panel completo |
| **4 · "Confirma que eres tú"** | Hace falta la contraseña para seguir | Ventana que tapa solo la ventana que la pidió |

**Nunca** una ventana emergente para algo en lo que no hay nada que hacer. **Nunca** una franja delgada de una línea.

## 2. Nivel 1 · Aura
Sigue `os-aura-concepto.md`: una línea (icono · quién · mensaje con "…"), el borde blanco se vacía en 6 s, y un clic abre la tarjeta. Con la ventana maximizada, la línea pasa a la Aura de la Barra.
- **Icono:** el de la app que avisa (Archivos), con un **emblema pequeño encima** (círculo de 17 en el color base del énfasis, con el candado en Night) cuando el aviso es de permisos.
- **Errores:** el icono puede ir en Nova; el texto nunca va en rojo.
- **Ejemplos:**
  - "No se copió «servidor.conf»: es del sistema". Tarjeta: "No se copió 1 archivo. «servidor.conf» es del sistema y no se puede copiar sin tu contraseña. Los otros 47 sí se copiaron a «Documentos»", con **Ver dónde está** y **Copiar con tu contraseña** (en degradado; solo para cuentas administradoras).
  - "Saliste del modo administradora".
  - Cuenta estándar que abre un archivo restringido: "No puedes abrir «nomina.pdf». Solo quien administra este PC".

## 3. Nivel 2 · Franja del panel
- **Medidas:**
  - alto mínimo 52, radio 18, relleno 8 · 8 · 8 · 12, 14 de separación con el contenido;
  - fondo de su color al 15 % sobre el panel, borde de 1 px de su color al 35 %;
  - icono en un círculo de 32 de su color, con el glifo en Night;
  - título 14/700 y texto 13/400 (sigue el grosor del texto);
  - **un botón como máximo**, a la derecha.
- **Comportamiento:**
  - se queda mientras la persona esté en ese lugar y **no se puede cerrar**, porque describe el lugar y no un momento;
  - entra bajando 6 px en 320 ms, con la curva de entrada; con "Reducir movimiento", solo un fundido;
  - el lector de pantalla la lee al entrar.
- **Colores por tipo:**

| Tipo | Color | Glifo | Título | Texto | Botón |
|---|---|---|---|---|---|
| Viendo como administradora | Color base del énfasis | escudo | "Estás viendo esta carpeta como administradora" | "Lo que cambies aquí afecta a todo el equipo." | **Salir** |
| Solo lectura | Neptune | ojo | "Esta memoria está protegida contra escritura" | "Puedes ver y copiar lo que tiene, pero no cambiar ni guardar nada aquí." | **¿Cómo la desbloqueo?** (cambia el botón por el texto "Muchas memorias tienen un interruptor pequeño al costado. Muévelo y vuelve a conectarla.") |
| Raíz del disco del sistema (entrega 3 § 0) | Blanco al 85 % | info | "Estos son archivos del sistema" | "Tus cosas están en Inicio. Mejor no cambies nada aquí." | **Ir a Inicio** |
| Disco con errores | Nova | aviso | "«USB de Andrés» tiene errores" | "Solo se puede leer para no dañar más lo que tiene. Copia lo importante a otro lugar." | **Copiar todo a Documentos** |

- **En solo lectura**, "Carpeta nueva", "Pegar", "Cambiar nombre" y "Mover a la Papelera" quedan apagados, con la etiqueta emergente "Esta memoria es de solo lectura". No hay que esperar a que fallen.

## 4. Nivel 3 · Estado del panel
El panel entero lo explica. El lateral, la búsqueda y "Atrás" siguen funcionando. Es **el mismo molde** que "Esta carpeta está vacía" y "Sin resultados".
- **Medidas:**
  - dibujo de 96: círculo de fondo blanco al 4 % y trazo de 4 con el degradado de la mezcla; gris al 45 % si no hay nada que hacer;
  - título 19/700, texto 13,5/400, máximo 2 líneas y 440 de ancho;
  - botones con 10 de separación; el principal en degradado, solo si hay algo que hacer; nota opcional de 12;
  - todo centrado en el panel; el foco va al botón principal (o a "Volver");
  - entra con fundido y 6 px de subida en 360 ms.
- **Casos:**

| Caso | Dibujo | Título | Texto | Botones |
|---|---|---|---|---|
| Carpeta del sistema, cuenta administradora | candado (degradado) | "Esta carpeta es del sistema" | "Para verla, confirma que eres tú. Ten cuidado: cambiar algo aquí puede afectar a Borealis." | Volver · **Abrir con tu contraseña** |
| Carpeta de otra cuenta, cuenta administradora | candado | "Esta carpeta es de otra persona" | "«Laura» es la carpeta personal de otra cuenta. Puedes abrirla porque administras este PC, pero confirma que eres tú." | Volver · **Abrir con tu contraseña** |
| Carpeta del sistema o de otra cuenta, **cuenta estándar** | prohibido (gris) | "Esta carpeta es del sistema" / "…de otra persona" | "Solo quien administra este PC puede abrirla." | Volver. Nota: "Si crees que deberías verla, pídeselo a quien administra este PC." |
| La carpeta ya no existe | carpeta punteada | "«Facturas 2025» ya no está" | "Puede que se haya movido, cambiado de nombre o borrado. Revisa la Papelera." | Volver · **Abrir la Papelera** |

- **Archivos (no carpetas) restringidos:** no tienen estado de panel. Con cuenta administradora, doble clic abre directo la ventana del § 5. Con cuenta estándar, aviso en Aura (§ 2).

## 5. Nivel 4 · "Confirma que eres tú"
**La misma ventana para todo Borealis:** Archivos, Ajustes (crear cuentas, cambiar la hora del sistema…), Tienda, Portal y actualizaciones. Es **nuestro agente de polkit** y reemplaza a `polkit-kde-agent-1`. La persona aprende a reconocerla.
- **Medidas:**
  - ancho 400–440, radio 24, fondo #221f26, borde blanco al 8 %, sombra `0 24px 60px rgba(0,0,0,.6)`;
  - entra con escala .96 → 1 y 8 px de subida en 320 ms;
  - **cabecera:** icono de la app que la pide (44, radio 14), con el emblema de candado en el color base del énfasis (22, borde de 3 en el color de la ventana), y el título **"Confirma que eres tú"** en 19/700;
  - **qué y quién:** "<App> quiere <acción en palabras> «<nombre>», que es del sistema." (13,5/400, con el nombre en negrita). Nunca nombres técnicos de la acción en este texto;
  - **persona:** avatar de 30 y nombre. Si hay varias cuentas administradoras, el nombre es una lista desplegable;
  - **campo:** alto 44, ya enfocado, borde de 2 px del énfasis al 70 % con el foco, botón **Mostrar / Ocultar**;
  - **error:** el campo se sacude y aparece "Esa no es. Inténtalo otra vez." en Melon, igual que el inicio de sesión. Usa la misma espera creciente: 3 fallos = 30 s, 5 = 5 min…;
  - **"Detalles ▾"** plegado: acción de polkit, lugar, app que la pide y "Durante 5 minutos no te la volverá a pedir";
  - **botones:** **Cancelar** · **Confirmar** (en degradado). "Enter" confirma y "Esc" cancela.
- **Qué tapa:** si se sabe qué ventana la pidió, va centrada sobre esa ventana, que queda atenuada (Night al 62 %) y desenfocada. El resto del escritorio sigue usable. Si no se sabe (acciones del sistema), va centrada en la pantalla, con todo atenuado.
- **Después de confirmar en Archivos:**
  - la cabecera muestra una etiqueta **"Administradora"** (alto 24, en degradado, con escudo, a la derecha de la ruta);
  - el panel muestra la franja "Estás viendo esta carpeta como administradora" con **Salir**;
  - al salir de esa carpeta, o con "Salir", termina el modo y Aura dice "Saliste del modo administradora".
- **Cómo (para dev):** en Archivos, abrir como administradora usa el worker de KIO `admin:/` (kio-admin), que ya pasa por polkit. Los 5 minutos son `auth_admin_keep`. El agente se hace con PolkitQt1 en QML, con la pieza común de tema (énfasis y grosor del texto).

## 6. Emblemas en los iconos
Avisan **antes** de entrar. **Los dibuja Archivos** (no el tema de iconos), porque llevan el color de énfasis y dependen del tipo de cuenta. Los glifos vienen del chat de iconos (§ 8).

| Emblema | Cuándo | Círculo | Glifo | Icono | Etiqueta emergente |
|---|---|---|---|---|---|
| **Pide tu contraseña** | Del sistema o de otra cuenta, y la persona administra el PC | Color base del énfasis | candado en Night | normal | "Pide tu contraseña para abrirla" |
| **Sin acceso** | Lo mismo, con cuenta estándar | #4a4550 | prohibido en blanco | **al 45 %** (también el nombre) | "Solo quien administra este PC puede abrirla" |
| **Solo lectura** | **Solo el disco** (lateral y tarjeta de Este PC), nunca cada archivo | #4a4550 | ojo en blanco | normal | "Solo lectura: puedes ver y copiar" |

- **Posición:** abajo a la derecha, desbordando 4 px, con un borde de 2,5 del color del fondo para que se despegue.
- **Tamaño del círculo según el icono:** 96 → 30 · 64 → 24 · 48 → 20 · 32 → 16 · lateral y lista (16–18) → 16 (desborda 5), con el glifo al 55 % del círculo.
- **Mientras se está en modo administradora**, los emblemas de candado de esa carpeta no se muestran.
- **Cómo se decide:** si la persona no tiene permiso de lectura (o de entrar, en carpetas), Archivos mira si su cuenta está en `wheel`. Si está, es "Pide tu contraseña"; si no, "Sin acceso". Se calcula con lo que ya trae el listado (dueño y permisos), **sin preguntar a polkit por cada archivo**, para no romper la meta de velocidad.

## 7. Cambios en la entrega 3
- **§ 8 "Mensajes de error"** se reemplaza por esta ficha. "Sin permiso para abrir" pasa a los niveles 3 y 4; "Disco con errores" pasa a la franja Nova; "Archivo que ya no existe" pasa al estado del panel.
- **§ 0.1** (franja de la raíz del disco) usa la franja blanca de esta ficha.
- **§ 4** (cambiar el nombre de discos internos con contraseña) usa la ventana del § 5.

## 8. Para el chat de iconos (encargo aparte)
Glifos de línea, trazo 2,6–2,8, redondeados, SVG Tiny, legibles a 10 px:
- `borealis-glyph-candado`;
- `borealis-glyph-prohibido`;
- `borealis-glyph-ojo`;
- `borealis-glyph-escudo`;
- `borealis-glyph-info`;
- `borealis-glyph-aviso`.

Más 3 dibujos de 96 para el estado del panel: candado, prohibido y carpeta punteada, con el degradado de la mezcla como `currentColor` o una variante por mezcla.

## Para validar
1. Con una cuenta administradora: la carpeta `/etc` muestra el emblema de candado; al entrar sale el estado del panel; "Abrir con tu contraseña" abre la ventana; con una contraseña equivocada, el campo se sacude; con la correcta se ven el contenido, la etiqueta "Administradora" y la franja; "Salir" muestra el aviso en Aura.
2. Con una cuenta estándar: la misma carpeta aparece al 45 % con el emblema de prohibido; al entrar sale el estado sin botón principal; un archivo restringido muestra el aviso en Aura.
3. Una USB con el seguro de escritura puesto: el emblema de ojo en el lateral, la franja Neptune, y "Carpeta nueva" apagado con su etiqueta emergente.
4. Crear una cuenta en Ajustes abre **la misma ventana**, con el icono de Ajustes.
5. Una carpeta con 100.000 archivos y permisos mezclados se sigue pintando en menos de 300 ms.
6. El lector de pantalla lee la franja al entrar y el título del estado del panel.
