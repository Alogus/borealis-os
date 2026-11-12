# Sistema de diseño Borealis

Artefacto: "Borealis · Sistema de diseño" — https://claude.ai/artifact/QiZFLEp2YybwQBYRJQvBxn
Copia local en `docs/sistema-de-diseno/`: `README.md` (libro de marca), `tokens.json` (colores, tipografías, espacios, radios, sombras, degradados, efectos, duraciones y curvas), guías `01-movimiento.md` a `05-plataformas.md`, `borealis-logo.svg` y `iconos/`.

- **Tokens clave:** Lily #B79CFE · Peach #E99794 · Melon #FE9565 · Night #171519 · night-raised #26212B · tile-focus #3C3448. Degradado Borealis: linear-gradient(90deg, #B79CFE, #E99794 55%, #FE9565). Blur 14 px, escala 1.04. Curvas: entrada cubic-bezier(0.22, 1, 0.36, 1) · salida cubic-bezier(0.4, 0, 0.2, 1).
- **Tipografías:** Gloock (títulos, peso normal) y Montserrat 500/600/700 (todo lo demás), ambas de Google Fonts con licencia SIL OFL.
- **Componentes (referencia visual, en React en el artefacto):** Boton, Interruptor, AroFoco, Avatar, InsigniaCheck, EtiquetaSeccion, BarraProgreso, IndicadorPasos, PildoraAtajo, Icono, FilaAjuste, TarjetaGrupo, FichaApp, TarjetaContinuar, VolumenPasos, TarjetaOpcion, PildoraEstado, PanelAjustes, FilaAppsFijadas, VentanaOnboarding. En el OS se reconstruyen en QML.
- **Pendiente:** variante de densidad para PC (filas de 44-48 px), sistema de marca completo (logo horizontal, isotipo, una tinta).
