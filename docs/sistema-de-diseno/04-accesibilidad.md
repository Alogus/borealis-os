# Accesibilidad

Borealis tiene que funcionar para quien no ve bien la pantalla, para quien está a 3 metros y para quien usa lector de pantalla (TalkBack en la TV, Orca en Borealis OS).

## Contraste

- Texto principal en `ink` sobre `night` o `night-raised`.
- Texto secundario en `ink-muted` (74 %): nunca por debajo de 12 px.
- `ink-faint` (60 %) solo para iconos, flechas o texto de 15 px o más.
- Texto sobre el degradado: siempre `night`.
- El foco nunca depende solo del color: el aro de 3 px cambia la forma de la pieza.

## Lector de pantalla

- Cada pieza dice qué es y en qué estado está: "Fondo de pantalla, Vesper", "Distribución 8 por 5, equilibrada, aplicada".
- Al entrar a una pantalla se anuncia su título.
- El foco cae en una zona lógica (la tarjeta seleccionada, la primera app sin fijar), no en la primera pieza del árbol.
- Las listas son circulares: "Izquierda" desde la primera va a la última.
- Lo que avanza solo (Conoce Borealis) se detiene con el lector activo.
- Al fijar: "<app> fijada, <n> de <cupo> lugares".

## Distancia

- Texto de lectura de 15 px o más en el lienzo (22.5 en la TV).
- La distribución compacta (10 × 6) se valida a unos 3 m antes de aprobarla.

## Movimiento

Respetar "reducir movimiento": cambiar desplazamientos y desenfoques por fundidos simples (ver Movimiento).
