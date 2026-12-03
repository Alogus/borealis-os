# Entrega a dev (Borealis OS): Parche · Grosor del texto (2026-12-03)

**Estado:** aprobado por Andrés. Andrés: "siento que las letras están todas en bold… y solo debería ser así si el usuario selecciona la opción en accesibilidad". Vale para **todas nuestras piezas** (Barra, Aura, Centro rápido, Todas las apps, Ajustes, Archivos, Bienvenida, menús y etiquetas emergentes). Complementa `os-parche-tipografia.md` (Montserrat en lo diario, Gloock en la marca).
**Prototipo de referencia:** Archivos (`docs/prototipos/archivos/prototipo.html`), con el selector "Grosor del texto" arriba para comparar.

## 1. La regla (con Regular, el predeterminado)
| Qué | Grosor Montserrat |
|---|---|
| Contenido: nombres de apps, archivos y carpetas, filas, lateral, ruta, valores, descripciones | **400** |
| Botones y etiquetas cortas (pastillas, "Expulsar", "Mantener") | **600** |
| Títulos: de ventana o panel, de sección, la carpeta actual, la hora de Aura | **700** |
- **Lo elegido no cambia de grosor**: se marca con su color y su tinte (regla "elegido ≠ foco"). Así el texto no se ensancha ni "salta" al elegir.
- Todo lo que hoy está en 600 o 700 y es contenido (p. ej. tarjetas de la columna de Ajustes 15/600, nombres de Todas las apps 14/700, filas de los menús) baja a **400**.

## 2. Ajustes › Accesibilidad › "Grosor del texto"
Fila nueva con selector de 3 opciones (primera fila de una sección nueva **TEXTO**):
| Opción | Contenido | Títulos |
|---|---|---|
| **Ligero** | 300 | 600 |
| **Regular** (predeterminado) | 400 | 700 |
| **Negrita** | 700 | 800 |
- Se aplica al instante en todo el sistema. Los botones siguen la columna de Títulos menos 100 (Ligero 500 · Regular 600 · Negrita 700).
- Cargar Montserrat 300, 400, 500, 600, 700 y 800.
- Lite (LXQt): las mismas tres opciones.

## 3. Títulos de sección en el color de énfasis
- En Archivos, los títulos del lateral (TUS CARPETAS, DISCOS) van en el **color de énfasis** (antes Lily y Peach fijos).

## Para validar
- Las tres opciones en Ajustes, Archivos y Todas las apps: el contenido se lee liviano en Regular y nada salta al elegir.
- Con Negrita, todo el texto en 700 sin cortes nuevos (revisar nombres largos con "…").
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
