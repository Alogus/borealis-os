# Movimiento

El movimiento explica de dónde viene y a dónde va cada cosa. Nunca decora.

## Curvas

| Token | Curva | Cuándo |
| --- | --- | --- |
| `ease-enter` | cubic-bezier(0.22, 1, 0.36, 1) | Todo lo que aparece o llega: arranca rápido y se posa. |
| `ease-exit` | cubic-bezier(0.4, 0, 0.2, 1) | Todo lo que se va. Con la curva de entrada, el velo desaparecía en 40 ms. |

## Transición "Enfoque" (por defecto)

Se usa en **todo** cambio de pantalla. Excepción: Todas las apps conserva su apertura propia con resorte.

**Entrada, 380 ms (`dur-enter`), curva de entrada:**

| Capa | Qué cambia | Duración | Retraso |
| --- | --- | --- | --- |
| Pantalla de origen (nítida y desenfocada) | escala 1 → 1.04 | 380 ms | 0 |
| Pantalla desenfocada | opacidad 0 → 1 | 380 ms | 0 |
| Velo | opacidad 0 → 1 | 380 ms | 0 |
| Contenido nuevo | opacidad 0 → 1 y sube 12 px | 247 ms | 133 ms |

**Salida, 260 ms (`dur-exit`), curva de salida:**

| Capa | Qué cambia | Duración | Retraso |
| --- | --- | --- | --- |
| Contenido | opacidad 1 → 0 y baja 12 px | 156 ms | 0 |
| Desenfoque y velo | opacidad 1 → 0 | 208 ms | 52 ms |
| Pantalla de origen | escala 1.04 → 1 | 208 ms | 52 ms |

Reglas: "Atrás" se acepta en cualquier momento e invierte desde donde va. Las demás teclas esperan a que termine la entrada. El sonido suena al pulsar, no al terminar.

## Subpanel que crece desde su origen

Cuando una fila abre más opciones, no se cambia de pantalla:

1. El contenido del panel se desvanece: opacidad 1 → 0 y escala 0.94, 200 ms.
2. El subpanel crece desde la pieza que lo abrió: opacidad 0 → 1 y escala 0.55 → 1, 320 ms.
3. Al cerrar, vuelve hacia esa pieza.

Se usa en la lista de avatares (Mi perfil) y en el sonido de los clics.

## Vuelo al fijar

1. "OK" reserva el lugar al instante; la app se agrega invisible y el "+" salta al siguiente lugar libre.
2. Una copia (escala 1.06, aro lily de 3 px, `shadow-lift`) vuela a su lugar en 420 ms con la curva de entrada.
3. A los 450 ms la app real aparece (200 ms) y a los 620 ms se retira la copia.
4. Nada en la fila se desplaza. Mientras vuela, se ignoran nuevos "OK".

## Vistas previas en vivo

Al cambiar de opción en un editor, las fichas cambian de tamaño, posición y radio en 260 ms con la curva de entrada.

## Sin animación

Con "reducir movimiento" o en Borealis Lite: sin desenfoque ni desplazamientos; solo fundidos de 240 ms al entrar y 200 ms al salir.
