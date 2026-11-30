# Entrega a dev (Borealis OS): Respuestas de diseño · Ventanas y escritorio (2026-11-30)

**Estado:** aprobada por Andrés. Responde las preguntas de `notas-para-diseno.md` (Ventanas, entregas 1 a 4, y otras sueltas). Complementa a `os-ventanas.md`; donde choquen, manda esta.
**Cuándo:** después del parche de tipografía y antes de los iconos del sistema (o junto con ellos, si es más fácil).

## 1. La barra de título y el fondo son una sola pieza (pedido de Andrés)
Andrés: "más que el color de la barra de título, que se mantenga igual la transparencia, que parezca un mismo elemento con el fondo de la ventana".
- **La barra de título copia el fondo de su ventana**: mismo color, misma transparencia, mismo desenfoque. **Sin línea, sombra ni cambio de tono** entre la barra y el contenido.
- **Nuestras apps** (Ajustes, Archivos…): barra y cuerpo con **un solo fondo** `rgba(23,21,25,0.92)` + desenfoque 14. Maximizada: 97 %. Sin desenfoque: 100 %. El desenfoque cubre la ventana entera, no dos piezas.
- **Apps de terceros** (su contenido es opaco): la barra va **opaca, en el mismo color que el fondo de ventana del esquema de colores**, para que empalme con su contenido.
- **Un solo valor de color:** el esquema "Borealis Oscuro" y nuestras apps usan el mismo fondo de ventana, **#171519** (hoy el marco usa #1B1720 y nuestras apps #171519: por eso se puede notar la unión). Si dev ve una razón para quedarse con #1B1720, que sea ese en los dos lados; lo importante es que sea el mismo.
- Ventana inactiva: el fondo no cambia; solo lo de la barra baja al 50 % (como ya está).

## 2. Respuestas (todas aprobadas)
| # | Pregunta de dev | Respuesta |
|---|---|---|
| 1 | Firefox dibuja su propia barra | **Dejarlo con su barra.** No forzar nuestro marco (duplica la barra y quita 44 de alto). |
| 2 | Color de la barra | Ver § 1. |
| 3 | Píldora en Compacto | **28 de alto, botones 32 × 22.** Aprobado. |
| 4 | El menú del clic derecho no tiene sombra | Misma sombra que las etiquetas emergentes: `0 12px 32px rgba(0,0,0,.65)`. |
| 5 | "¿Qué ventana va aquí?" muestra el título de la ventana | **Nombre de la app** 14/700 y, debajo, **el título de la ventana** 12/500 blanco 60 %, solo si es distinto del nombre (con "…" si no cabe). |
| 6 | Se perdió el doble clic → mitad y mitad | Fila **"Mitad y mitad"** en el menú de la barra de título, **solo cuando la ventana está en un grupo** (debajo de "Acomodar a la derecha"). |
| 7 | El clic en la Barra con la ayuda abierta solo la cierra | Aceptado. |
| 8 | Papelera con dos estados | Aprobado. Usar los iconos de la Papelera del set de iconos del sistema (vacía / con cosas). |
| 9 | Este PC abre "/" | Debe abrir **Archivos en "Este PC"** (discos y USB, `os-archivos.md`). Mientras no exista Archivos, "/" en Dolphin está bien. |
| 10 | Vidrio de los iconos del escritorio sin desenfoque | Aceptado por ahora; agregarlo cuando la capa lo permita. |
| 11 | El desenfoque se sale en las esquinas redondas | Traer captura del portátil. Si no se nota, se deja. |
| 12 | "Preferencias del sistema" de Plasma aparece en Todas las apps | **Ocultarla.** Las herramientas avanzadas se abren solo desde Ajustes ("Abrir herramientas avanzadas"). |
| 13 | Controlador de NVIDIA y luces del teclado ROG | **Fuera de la alfa.** Con la GPU en modo Estándar el brillo funciona. Se revisa antes de la beta. |
| 14 | Flujo de primer uso (cuenta, Wi-Fi, idioma) | Lo cubre `os-bienvenida.md` v2; el instalador viene después. |

**Sigue siendo de dev:** las miniaturas en vivo de la Barra no salen en el portátil (diagnosticar).

## Para validar
- Una ventana nuestra y una de terceros, normales y maximizadas: no se ve unión entre la barra de título y el contenido.
- Dos ventanas de Firefox en "¿Qué ventana va aquí?": se distinguen por su título.
- Grupo de dos ventanas → clic derecho en la barra → "Mitad y mitad".
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
