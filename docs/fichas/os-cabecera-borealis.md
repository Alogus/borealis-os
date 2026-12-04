# Entrega a dev (Borealis OS): Cabecera Borealis y barra de título · v1.1 (2026-12-03)

**Estado:** aprobada por Andrés (propuesta de dev, reglas de diseño). **Una sola pieza, compartida por todas nuestras apps** (Archivos, Ajustes, Bienvenida, Tienda, Portal y las que vengan). Las apps de terceros siguen con la barra de título del sistema (`os-ventanas.md` § 2), que lleva la misma píldora.
**Prototipos donde se ve:** Archivos (`docs/prototipos/archivos/`) y Ajustes (`docs/prototipos/ajustes/`).

## 0. v1.1 · Un solo alto y una sola píldora para todas las ventanas (aprobado por Andrés, 2026-12-03)
Dev encontró tres barras distintas (Konsole/Firefox 44, Ajustes 44 con Gloock, Archivos 58 con la píldora pixelada). Queda así, **para todas las ventanas, nuestras y de terceros**:
- **Alto 48** (Compacto **40**). Reemplaza el 44/36 de `os-ventanas.md` § 2 y § 7 y el 56/48 de la v1 de esta ficha.
- **Una sola píldora, dibujada por una sola pieza de código** que usan la decoración del sistema (KWin) y la cabecera de nuestras apps. Base: la de Ajustes (nítida). Medidas sin cambio: 32 de alto (Compacto 28), botones 34 × 26 (Compacto 32 × 22). Centrada en el alto. 🆕 **Iconos de los botones más grandes** (Andrés, 2026-12-03, visto en su monitor 2K al 125 %: se sentían pequeños): **Minimizar y Cerrar 18, Maximizar y Restaurar 17** (antes 15 y 14), trazo 2; Compacto 16 y 15. La píldora y los botones no cambian de tamaño.
- **Nuestras apps: todo en una fila** (la distribución de Archivos); **Ajustes también** (icono + "Ajustes" en **Montserrat 13/600, nunca Gloock** · búsqueda al centro · píldora).
- **Fondo:** el mismo de la ventana, sin unión (`os-respuestas-ventanas.md` § 1); en nuestras apps, translúcido igual que su cuerpo.
- Dentro de la fila de 48: botones redondos de 36 (Compacto 32) y búsqueda de 36 de alto (Compacto 32); 6 de aire arriba y abajo.
- Terceros: barra del sistema con la misma píldora y el mismo alto; icono + título en Montserrat 13/600.

## 1. Qué es
Nuestras apps usan el marco de Borealis **sin barra de título** (radio 16, borde, sombra y bordes para estirar se conservan) y ponen arriba la **cabecera Borealis**: una pieza QML hecha una vez que ya trae lo que toda ventana necesita. Cada app solo llena sus tres espacios.

## 2. Medidas
- **Alto 48** (Compacto **40**). Relleno 0 10 a la derecha, 14 a la izquierda.
- **Fondo:** el mismo de la ventana, sin línea, sombra ni cambio de tono (`os-respuestas-ventanas.md` § 1).
- **Píldora de controles** (la pone la pieza, siempre al final de la derecha, centrada en el alto): exactamente la de `os-ventanas.md` § 2 — alto 32 (Compacto 28), radio 16, fondo blanco 9 %; botones 34 × 26 (Compacto 32 × 22), radio 13; icono blanco 80 %; ratón encima blanco 24 % e icono pleno; presionado 32 %; Cerrar con ratón encima en Nova e icono en Night; maximizada, Restaurar. Etiquetas emergentes Borealis.

## 3. Los tres espacios
| Espacio | Qué va | Reglas |
|---|---|---|
| **Izquierda** | La navegación de la app (Archivos: Atrás · Adelante · ruta). **Si la app no tiene navegación: su icono (22) + su nombre** en Montserrat 13/600, como la barra del sistema (Ajustes, Bienvenida). | Se corta con "…" antes de llegar al centro; nunca pasa por debajo de la búsqueda. |
| **Centro** | **Solo la búsqueda**, centrada en la **ventana** (no en el espacio libre): alto 36 (Compacto 32), radio 18, ancho **30 % de la ventana, entre 240 y 420**; fondo blanco 8 %, borde 1 px blanco 14 %; lupa; con foco, borde de 2 px con el degradado. | Si la app no busca, el centro queda vacío. |
| **Derecha** | Las acciones de la app (Archivos: Carpeta nueva · Vista · Detalles) y, al final, la píldora. | Botones de acción: círculos de 36, fondo blanco 8 %, 10 entre ellos; 8 antes de la píldora. |

## 4. Comportamiento (lo trae la pieza; ninguna app lo reescribe)
- **Arrastrar** el espacio libre mueve la ventana (arrastrar maximizada la restaura bajo el puntero).
- **Doble clic** en el espacio libre: maximizar / restaurar.
- **Clic derecho** en el espacio libre: **el mismo menú de ventana del sistema** (Minimizar · Maximizar o Restaurar · Acomodar a la izquierda · Acomodar a la derecha · Mitad y mitad si está en grupo · Siempre encima · Mover a otro Espacio · Cerrar).
- **Ventana inactiva:** todo lo de la cabecera al 50 % (como la barra del sistema).
- Maximizada: la cabecera no cambia de alto.
- Teclado: "Alt" + "F4", "Logo" + flechas y "Ctrl" + "F" (lleva el foco a la búsqueda, si hay) funcionan igual en todas nuestras apps.

## 5. Para validar
- Archivos y Ajustes uno al lado del otro, y junto a Firefox: misma píldora, mismo tamaño, misma nitidez a 100, 125 y 150 %.
- Clic derecho en la cabecera de Archivos y en la barra de Firefox: el mismo menú.
- Compacto: la cabecera baja a 40 y la píldora a 28.
- Konsole, Archivos y Ajustes uno detrás de otro: la barra no salta de alto y la píldora es idéntica.
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
