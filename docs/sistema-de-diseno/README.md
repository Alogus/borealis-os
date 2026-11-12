# Borealis

Borealis es una familia de productos tecnológicos gratis, éticos y sin rastreadores. Empezó como un launcher para Google TV (Borealis 4) y crecerá a otros dispositivos y a un sistema operativo (Borealis OS). Este sistema de diseño es la fuente de verdad que comparten todos.

Todo lo que hay aquí sale del launcher: del lienzo de diseño "Borealis Home simplificado" y de las decisiones de diseño del proyecto. Si algo no está aquí ni en esas decisiones, todavía no está decidido.

## Principios

1. **Cálido, no técnico.** Borealis invita en vez de instruir. "Tus apps a la mano", no "Gestión de accesos directos".
2. **Las cosas viajan, no aparecen.** Cuando algo cambia de lugar se anima su recorrido. Lo que no cambia de lugar no se mueve.
3. **Enfocar es ver.** En un selector, enfocar una opción ya la muestra o la hace sonar. Confirmar la aplica y la guarda al instante.
4. **Nunca un cuadro negro.** Toda pantalla nueva se abre sobre la pantalla de origen desenfocada. Ni un solo cuadro oscuro sólido.
5. **Respeto por la persona.** Sin rastreadores, sin cuentas, sin contraseñas de otros servicios. Gratis y voluntario.
6. **Para todos.** Cada pantalla funciona con lector de pantalla y se lee a 3 metros de distancia.

## Cómo está organizado

Es un sistema atómico:

- **Fundamentos (tokens):** colores, tipografía, espacios, radios, sombras, degradados, efectos, duraciones y curvas.
- **Átomos:** piezas que no se dividen: Boton, Interruptor, AroFoco, Avatar, InsigniaCheck, EtiquetaSeccion, BarraProgreso, IndicadorPasos, PildoraAtajo.
- **Moléculas:** átomos juntos con un trabajo: FilaAjuste, TarjetaGrupo, FichaApp, TarjetaContinuar, VolumenPasos, TarjetaOpcion, PildoraEstado.
- **Organismos:** secciones completas de una pantalla: PanelAjustes, FilaAppsFijadas, VentanaOnboarding.
- **Secciones de guía:** Movimiento, Patrones de interacción, Voz y textos, Accesibilidad y Plataformas (TV, PC y Borealis OS).

Los componentes están en `components/bundle.js` como `window.Borealis` y usan React 18. Los estilos están en `components/bundle.css` y leen solo tokens.

## Color

Borealis vive en la noche. Hay un solo tema, **Oscuro**, y es el definitivo; un tema claro queda para después de la versión 1.0.

- **Marca:** `lily` (#B79CFE), `peach` (#E99794) y `melon` (#FE9565). Juntos forman el degradado Borealis (`gradient-brand`), siempre en ese orden y de izquierda a derecha.
- **Fondo:** `night` (#171519) es la base de todo. `night-raised` (#26212B) rellena lo enfocado o aplicado.
- **Texto:** `ink` (blanco) para lo principal, `ink-muted` (74 %) para lo secundario, `ink-soft` (84 %) para descripciones largas.
- **Melon también avisa.** El punto de notificación, el contador lleno y los avisos de límite van en `melon`. No hay rojo de error.
- **Cada grupo tiene su color:** los encabezados de sección e iconos rotan lily, peach y melon (Apariencia lila, Pantalla principal durazno, Preferencias melón).
- **Texto sobre el degradado** va siempre en `night`, nunca en blanco.

### El fondo aurora

El fondo del Home y del onboarding es `night-ground` con tres resplandores radiales: `aurora-lily` arriba a la izquierda (18 % 12 %, se apaga al 46 %), `aurora-peach` arriba a la derecha (88 % 22 %, al 42 %) y `aurora-melon` abajo (70 % 95 %, al 42 %).

```css
background:
  radial-gradient(circle at 18% 12%, var(--aurora-lily), transparent 46%),
  radial-gradient(circle at 88% 22%, var(--aurora-peach), transparent 42%),
  radial-gradient(circle at 70% 95%, var(--aurora-melon), transparent 42%),
  var(--night-ground);
```

## Tipografía

Dos familias, las dos de Google Fonts con licencia SIL OFL:

- **Gloock** (peso normal) para títulos de pantalla, de panel, todo el onboarding y el nombre Borealis.
- **Montserrat** (500, 600 y 700) para todo lo demás: descripciones, botones, filas y etiquetas.

Regla: un título por pantalla en Gloock; nunca Gloock en botones ni en filas. Los encabezados de sección van en Montserrat 13/700, mayúsculas y espaciado 0.08em.

## Superficies

Las capas de cualquier pantalla que se abre, de abajo hacia arriba:

1. La pantalla de origen, nítida.
2. La misma pantalla desenfocada (`blur-backdrop`, 14 px) y escalada (`scale-backdrop`, 1.04). Se captura una vez al abrir, nunca en vivo.
3. Un velo de `night` con la opacidad que toca: `scrim-settings` (0.74) en Ajustes y transiciones, `scrim-sheet` (0.66) en Todas las apps, `scrim-light` (0.62) en el teclado, `scrim-editor` (0.80) en editores.
4. El contenido. Los paneles usan `scrim-panel` (0.9), borde de 1 px `line`, radio `radius-panel` y `shadow-panel`.

Excepción: el onboarding usa siempre el fondo aurora, no la pantalla de origen.

## Forma y medidas

- Todo se diseña en un **lienzo de 1280 × 720**. En la TV se multiplica por 1.5 (1920 × 1080). En las fichas de entrega va primero el valor del lienzo y entre paréntesis el de la TV.
- **Margen de pantalla:** 64 px (`space-margin`).
- **Esquinas redondeadas siempre.** Más grande la pieza, más grande el radio: ficha de app 14, fila 16, tarjeta 20, panel 28, pastillas completas.
- **Foco:** aro con el degradado Borealis, 3 px de grosor, con 4 px de aire alrededor de la pieza y su mismo radio más 7.

## Iconografía

Iconos de trazo, en una cuadrícula de 24 × 24, con trazo de 1.6 a 1.7 y terminaciones redondeadas. Sin relleno, salvo el corazón de Apoya. Cada icono toma un color de marca según su grupo; en reposo sobre `fill-tile` y en blanco cuando su pieza está enfocada. Los archivos están en el grupo de recursos Icons, dibujados en lily.

## Logo

El logo son tres ondas de aurora que suben con el degradado Borealis y se desvanecen hacia arriba, más una estrella de cuatro puntas en melon. Debajo va el nombre "Borealis" en Gloock. El archivo está en Logos; el nombre se compone con la fuente, no como imagen. El sistema de marca completo (logo horizontal, isotipo, variantes) está pendiente.

## Créditos

Diseñado y desarrollado por Alogus Tov. Basado en Free My TV. Tipografías Gloock y Montserrat (SIL OFL).
