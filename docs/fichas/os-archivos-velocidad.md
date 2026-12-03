# Entrega a dev (Borealis OS): Archivos · Velocidad (2026-12-01, con decisiones de diseño)

**Complementa** `entregas/os-archivos.md` (v1). Fija **qué tan rápido** debe ser Archivos, cómo se logra y cómo se ve mientras carga.
**Cuándo:** se construye **junto con Archivos** (paso 7 de la fila de dev, después de los iconos).
**Inspiración:** RustyFiles (Windows), que abre una carpeta de 100.000 archivos en ~281 ms, contra 2,3 s del Explorador de Windows en el mismo PC. Copiamos la idea, no el código (el suyo es para Windows).
**Estado:** § 3 y § 4 aprobados por diseño (2026-12-01).

## 1. La meta (medida en hardware real, no en la máquina virtual)
| Prueba | Meta |
|---|---|
| Carpeta local de 100.000 archivos: pintada completa y ya ordenada | **menos de 300 ms** |
| Abrir Archivos en frío | **menos de 500 ms** |
| Volver con "Atrás" a una carpeta reciente | **instantáneo** (desde memoria) |
| Desplazarse rápido por 100.000 elementos | sin saltos (60 cuadros por segundo) |
| Carpeta lenta (USB, red, disco que despierta) | "Atrás" y cerrar **siempre responden** |

Nota: la primera versión pedía "primeros elementos en menos de 100 ms". Se quita: diseño prefiere que una carpeta local se pinte **una sola vez, ya ordenada** (§ 3.1), así que la meta es la de 300 ms.

## 2. Cómo se logra (5 reglas técnicas)
1. **Leer en segundo plano y por tandas.** La carpeta se lee fuera de la interfaz. La ventana nunca espera al disco.
2. **Dibujar solo lo que se ve.** Vistas virtualizadas de QML con un modelo en C++ o Rust: solo existen los elementos visibles.
3. **Primero lo mínimo.** Al leer: solo nombre y tipo. Tamaño, fechas y si una carpeta está vacía se piden después, **primero para lo visible** y luego para el resto.
4. **Miniaturas perezosas y guardadas.** Solo para lo visible, en segundo plano, con la caché estándar de miniaturas del sistema.
5. **Motor directo para carpetas locales.** Las carpetas del propio disco se leen directo (sin KIO); KIO queda para la Papelera, USB y lo que no sea local. Núcleo en **Rust** (con cxx-qt) o C++: dev elige y lo justifica.

## 3. Cómo se ve mientras carga (aprobado por diseño)
1. **Nada salta.**
   - Carpeta que termina en menos de 300 ms: la vista se pinta **una sola vez, ya ordenada**.
   - Si tarda más (USB, red, carpeta local enorme): lo que llega se **agrega al final, en el orden en que llega**. Al terminar se ordena **una vez**, con fundido de 120 ms.
   - Si la persona ya se desplazó, eligió algo o tiene el foco en un elemento, **ese elemento no se mueve de su lugar en pantalla** (la vista se ajusta alrededor de él).
   - Mientras carga se puede abrir, elegir y **escribir para saltar a un nombre** con lo que ya llegó.
2. **Sin indicador si tarda menos de 300 ms.** Pasados los 300 ms: la barra de estado dice **"Cargando… 12.400"** (el número sube) y debajo de la ruta corre una **línea de 2 px con el degradado** de Borealis, quieta en su lugar. Sin ruedas.
3. **Contador honesto:** "100.000 elementos" solo cuando terminó la lectura.

## 4. Cinco casos más (aprobado por diseño)
4. **"Esta carpeta está vacía"** solo cuando de verdad terminó de leer. Nunca mientras carga.
5. **Las carpetas nacen "llenas".** Se dibujan rellenas (o con el icono Orbit de carpeta con contenido) desde el inicio; solo pasan a contorno (o a la carpeta Orbit vacía) las que resultan vacías. Se comprueba en segundo plano, primero lo visible.
6. **Nada cambia de tamaño al llegar los datos.** Icono del tipo y miniatura ocupan la misma celda; la miniatura entra con fundido de 120 ms. En la lista, Tamaño y Cambiado tienen su **ancho reservado** y aparecen con fundido; sin "—".
7. **Ordenar por Tamaño o Cambiado en una carpeta enorme:** se mantiene el orden actual y la barra de estado dice **"Ordenando…"** hasta tener los datos; luego se aplica una vez, con la regla de § 3.1.
8. **Volver es instantáneo y lo nuevo no empuja.**
   - "Atrás" devuelve la carpeta anterior al instante, con la misma posición y lo mismo elegido (las últimas carpetas quedan en memoria).
   - Un archivo que llega mientras miras (p. ej. una descarga) aparece en su lugar con un **tinte suave del color de énfasis que se apaga en 1,2 s**, sin mover lo que estás viendo.

**Regla de fondo:** "Atrás" y cerrar siempre responden, aunque una USB lenta no conteste. A los **10 s sin respuesta**, el área de archivos dice **"Esta carpeta tarda en responder"** con **"Seguir esperando"** y **"Volver"**.
**Reducir movimiento:** todos los fundidos pasan a ser cambios instantáneos.

## 5. Notas técnicas de dev
- **Carpetas en memoria (§ 4.8):** con un límite para no gastar RAM: las últimas 5 carpetas o hasta ~200.000 elementos en total, lo que llegue primero. En Lite, la mitad. Si una carpeta en memoria cambió mientras no se veía, se actualiza al volver sin mover lo visible.
- **Archivos nuevos (§ 4.8):** se detectan con el aviso de cambios del sistema (inotify), sin volver a leer la carpeta.
- **"Seguir esperando" / "Volver" (regla de fondo):** la lectura lenta sigue en segundo plano; "Volver" la cancela sin bloquear la ventana.

## 6. Para validar
- Dev incluye un script que crea carpetas de prueba (100.000 archivos; 10.000 imágenes) y mide los tiempos de § 1.
- Andrés lo prueba en el PC de pruebas (no en la máquina virtual) y compara con Dolphin.
- Revisar a ojo: nada salta, nada cambia de tamaño, el vacío nunca aparece de mentira, "Atrás" instantáneo, una USB lenta no congela la ventana.
- Lo que no llegue a la meta: anotarlo en `notas-para-diseno.md` con el tiempo medido.

## Mensaje para pegar en el chat de dev (Claude Code)
> Te dejo `docs/fichas/os-archivos-velocidad.md`, que complementa la ficha de Archivos. **No la construyas todavía:** va junto con Archivos, en el paso 7 de la fila (después de los iconos). Diseño ya aprobó cómo se ve mientras carga (§ 3 y § 4). La meta: una carpeta local de 100.000 archivos pintada completa y ordenada en menos de 300 ms, y que "Atrás" y cerrar respondan siempre. Cuando llegues a Archivos, dame un plan corto que cubra las dos fichas: qué motor usarás para leer carpetas (Rust con cxx-qt o C++), cómo cumples § 2 a § 4 y cómo vas a medir.
