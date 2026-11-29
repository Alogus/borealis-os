# Entrega a dev (Borealis OS): Parche de tipografía · v1 (2026-11-29)

**Estado:** lista para dev. Parche corto: solo cambia letras, nada de comportamiento.
**Decisión:** `claude/os-decisiones-diseno.md` › "Tipografía en el OS: opción B".

## La regla
- **Gloock** solo para la marca (el nombre "Borealis", Acerca de) y las pantallas de momento: Bienvenida, Preparando, Todo listo, arranque, inicio de sesión, bloqueo y Apagando.
- **Montserrat en todo lo que se usa a diario.** Montserrat es más ancha que Gloock: por eso los tamaños bajan un 20 %.

## Qué cambia
| Dónde | Antes | Ahora |
|---|---|---|
| Barra de título de toda ventana (nuestras apps también) | Gloock 18 | **Montserrat 600, 13** + icono de la app (22) |
| Ajustes: título del panel | Gloock 30 | **Montserrat 700, 24** |
| Ajustes: título del subpanel | Gloock 24 | **Montserrat 700, 19** |
| Archivos: carpeta actual en la ruta | Gloock 22 | **Montserrat 700, 18** |
| Todas las apps: "Todas las apps" y "Tus apps a la mano" | Gloock 34 | **Montserrat 700, 28** |
| Aura: saludo | Gloock 22 (Compacto 16) | **Montserrat 700, 18 (Compacto 14)** |
| Ventanas: "¿Qué ventana va aquí?" | Gloock 24 | **Montserrat 700, 20** |
| Avatar sin foto (letra) en Ajustes | Gloock | **Montserrat 700** |

**No cambia:** la firma "Borealis | OS" de Acerca de; Bienvenida; Entrar y salir (hora del bloqueo, nombre en el inicio de sesión, "Hasta pronto").

## Cómo
- Buscar en el código todos los usos de Gloock: `grep -rn "Gloock" .` y dejar solo los de la lista de arriba.
- Si hay un token o estilo de "título" con Gloock, crear uno de sistema en Montserrat y usarlo en estas piezas.

## Para validar
- Abrir Ajustes, Archivos y Todas las apps: ningún título en Gloock.
- Bienvenida, bloqueo y Acerca de siguen con Gloock.
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
