# Entrega a dev (Borealis OS): Parche de proporciones · Tamaño Normal y Compacto (decidido 2026-11-13)

**Estado:** lista para dev, **pero dev está en pausa** hasta que el inventario de UI (`claude/os-inventario-ui.md`) quede completo en el lienzo. Se toma al retomar, junto con las demás fichas actualizadas.
**Diseño de referencia:** lienzo "Borealis OS · Pantallas clave", página **"Proporciones PC"**: frame "Hoy · según las fichas" (= Normal) y "Propuesta · densidad PC" (= Compacto).
**Corrige:** `entregas/os-barra.md` § medidas y § 7, `entregas/os-aura.md` § 3.

## 1. Qué cambia
- **Dos tamaños para la Barra y Aura, que elige la persona** (decisión de Andrés: los dos funcionan; depende de la persona y de su monitor).
- **Dónde:** Ajustes › Escritorio y Barra › BARRA › **"Tamaño"** · selector de 2 opciones: **Normal · Compacto**. Cambia la Barra y Aura juntas. Patrón "enfocar = ver": al pasar el ratón por una opción, la Barra real se muestra así; el clic la aplica y la guarda al instante.
- **Predeterminado: Normal.** En pantallas pequeñas (alto lógico de 800 o menos, p. ej. portátiles de 13–14") la Bienvenida, en el paso "Tu escritorio", **sugiere** Compacto con una línea: "Tu pantalla es pequeña: el tamaño Compacto te deja más espacio." La persona decide; nunca cambia solo.

## 2. Medidas
| Pieza | Normal (hoy) | Compacto |
|---|---|---|
| Barra · alto | 64 | **52** |
| Barra · margen al borde | 16 a los lados, 14 abajo | **12 en todos los lados** |
| Barra · radio | 22 | **18** |
| Fichas de apps | 48, radio 14, separación 8 | **40, radio 12, separación 6** |
| Iconos de apps | 26–30 | **22–26** |
| Centro rápido · iconos | 22, separación 16 | **19, separación 14** |
| Espacio reservado para ventanas maximizadas (Siempre visible) | 90 | **76** |
| Aura arriba · alto | 52, relleno 0 24 | **40, relleno 0 16** |
| Aura arriba · hora / texto | 22/700 · 16 | **16/700 · 13** |
| Aura arriba · posición | (64, 28) | **(12, 12)**, alineada con el borde de la Barra |
| Aura en la Barra · alto | 46, hora 17, fecha 15 | **38, hora 15, fecha 13** |
- Con la Barra a la izquierda o a la derecha, Compacto usa 52 de ancho y el mismo margen de 12.
- Aura ampliada, los avisos y Ajustes **no cambian** con el tamaño.

## 3. Corrección que aplica en los dos tamaños (visto en dev, 2026-11-13)
- **Aura arriba no va pegada al borde izquierdo.** Normal: (64, 28). Compacto: (12, 12).
- **La Barra respeta su margen.** Normal: 16 a los lados y 14 abajo. Compacto: 12. Hoy queda casi pegada a los bordes.
- Revisar a escala 100 %, 125 % y 150 %: las medidas son en píxeles lógicos y escalan con la pantalla.

## 4. Lector de pantalla
- Selector: "Tamaño, selector, Normal" / "Compacto". Al cambiar: "Tamaño: Compacto".

## 5. Lite (LXQt)
- Mismos dos tamaños y mismas medidas.

## Para validar en la máquina virtual
- Cambiar entre Normal y Compacto y ver que la Barra y Aura cambian juntas, sin saltos.
- Ventana maximizada en los dos tamaños: llega justo al borde de la Barra, nada queda tapado.
- Aura y la Barra con su margen en 100 %, 125 % y 150 %.
Cualquier diferencia: anotarla y traerla al chat de diseño.
