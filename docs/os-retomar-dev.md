# Borealis OS · Dónde estamos y qué sigue (actualizado 2026-12-18)

Mapa único del flujo entre diseño y dev. Reemplaza la versión del 2026-11-30.
**Cómo se pasa algo a dev:** zip a Descargas → `cd ~/borealis-os && unzip -o /mnt/c/Users/andre/Downloads/<zip>` → pegar el mensaje → dev responde con un plan corto → "Adelante".
**Regla:** la ficha dice lo mismo que el prototipo. Si algo solo está en el prototipo, se escribe en la ficha (Andrés, 2026-12-16).

## 1. Ya construido (confirmar con dev lo marcado con ❓)
Barra · Aura · Centro rápido · Todas las apps · Ventanas y escritorio · Ajustes v3 · parche de tipografía · respuestas de Ventanas · Portal (renombre) e iconos de terceros · cabecera Borealis de 48 · iconos de la píldora.
- ❓ **Entrar y salir** (`os-entrar-y-salir.md`): estaba en curso el 2026-12-01.
- ❓ **Look nuevo de iconos** (familia 1 + tema Orbit): dev dijo el 2026-12-16 que el sistema solo tiene el fondo «Aurora», así que **Cortinas no está instalado**.
- ❓ **Archivos v1.2 + velocidad + grosor del texto**: se da por hecho, porque dev ya está en la entrega 3.

## 2. Fila de dev (en este orden, uno a la vez)
| # | Qué | Fichas / paquetes (en Descargas) | Por qué en este orden |
|---|---|---|---|
| 1 | **Archivos · entrega 3** (abrir con, énfasis, Aura, nube, Portal, nombre de discos) **+ avisos y permisos** (reemplaza su § 8) **+ "Usar como fondo del escritorio"** (clic derecho) | `borealis-archivos-entrega-3.zip` · `borealis-avisos-permisos.zip` · `borealis-glifos-permisos.zip` (solo los glifos de 16–24) · parte 2 de `borealis-fondo-propio.zip` | 🔨 **en curso**. Cierra Archivos de una vez |
| 2 | **Color de énfasis = 6 mezclas** (Borealis, Venus, Mars, Earth, Neptune, Moon) + selector flotante + **kit de carpetas** + **iconos nuevos de Ajustes y Portal** | `borealis-color-enfasis.zip` · `borealis-carpetas-kit-completo.zip` · parches `os-parche-icono-ajustes.md` y `os-parche-icono-portal.md` | Toca el tema Orbit y la pieza común de tema: mejor todo junto |
| 3 | **Tamaño Normal / Compacto** de la Barra y Aura | `os-parche-proporciones.md` (en `borealis-bienvenida-dependencias.zip`) | Corto. Lo necesitan Conoce Borealis (Tu Barra) y Ajustes |
| 4 | **Fondos:** los 32 nuevos + subpaneles con miniaturas + **fondo con imagen propia** (parte de Ajustes) | `borealis-fondos/` (ya descomprimido en Descargas) · `borealis-ajustes-subpaneles.zip` · `borealis-fondo-propio.zip` | Predeterminado provisional: **Borealis** |
| 5 | **Elegir archivos** (selector del sistema) | `borealis-selector-archivos.zip` | Reutiliza Archivos. Desde aquí, "Tu imagen" y todas las apps usan nuestra ventana |
| 6 | **Bienvenida v3 + app Conoce Borealis** (reemplaza la v2.1) + **icono de Conoce Borealis** | `borealis-bienvenida-v3.zip` · paquete del icono (`os-parche-icono-conoce.md`) · dependencias en `borealis-bienvenida-dependencias.zip` | Necesita 2, 3 y 4 hechos (Tu color, Tu Barra, Tu fondo). Del teclado en pantalla solo el ajuste. **Ya no usar `borealis-bienvenida-v2-1.zip`** |
| 7 | **Respuestas a las notas de Barra, Aura, Centro rápido y Todas las apps** (incluye "Conectaste «…»") | ✍️ **falta escribirla (diseño)** | Diseño la entrega antes de que dev llegue aquí |
| 8 | **Teclado en pantalla** (último) | `os-teclado-en-pantalla.md` + `docs/prototipos/teclado/` | Sigue siendo el último |

Después de la alfa 1: Tienda y Portal propios, búsqueda en todo el PC desde Archivos (entrega 4; hasta entonces, Dolphin oculto), selector de estilo de iconos, temas de iconos, instalador.

## 3. Pendientes de Andrés (decisiones)
1. **Fondo predeterminado:** Borealis o Borealis · Aurora (mientras tanto, Borealis).
2. **Paquete de Cortinas:** no está en Descargas. ¿Se regenera desde el chat de fondos o queda fuera?
3. **"Antes de apagar"** (apps que no cierran en 5 s): propuesta sin respuesta.

## 4. Pendientes de diseño
1. **Rediseño del selector para los 33 fondos** (escena + color, "Que combine con mi color"). Hasta entonces, cuadrícula.
2. **Ficha de respuestas** de la fila # 7.
3. **Novedades de Conoce Borealis:** se diseñan con la primera actualización que traiga algo que valga la pena contar (fuera de la alfa).
4. Menores: icono de Bienvenida con las tres luces; llevar al sistema de diseño la tipografía B, la etiqueta emergente y las mezclas.

## 5. Los tres tipos de iconos
- **Familia 1, de línea** (`docs/iconos/sistema/`): todo lo de 24 px o menos.
- **Orbit** (chat de iconos): apps, carpetas (6 mezclas), discos y tipos de archivo de 32 px o más.
- **Apps de terceros:** no se dibujan; reglas en `entregas/os-iconos-terceros.md`.
