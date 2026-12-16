# Parche · Icono de Ajustes v2 (2026-12-16)

**Aprobado por Andrés (2026-12-16).** El icono de Ajustes deja de ser el de las perillas (muy de Linux) y pasa a ser un **engranaje**, el símbolo que todo el mundo reconoce. Sigue el material Orbit: plata lunar, ventana de cielo nocturno con Polaris y un aro de aurora.

## Qué trae
- `Orbit/scalable/apps/borealis-ajustes.svg`: **reemplaza** al archivo con el mismo nombre en el tema `Orbit`. Es lo único que cambia.
- `vista-ajustes-v2.png`: cómo se ve en la Barra, en Todas las apps y en el escritorio.

## Instalar
```
cp Orbit/scalable/apps/borealis-ajustes.svg /usr/share/icons/Orbit/scalable/apps/
gtk-update-icon-cache -f /usr/share/icons/Orbit
```
Las apps abiertas y la Barra toman el icono nuevo al refrescar la caché (o al reiniciar la sesión). Los temas de mezcla (`Orbit-Venus`, etc.) heredan de `Orbit`, así que no hay que tocarlos.

## Reglas
- SVG Tiny 1.2, sin clip-path, sin mask, sin sombra de piso.
- El objeto llena el lienzo de 64 con su margen.
- Es cuadrado y está centrado.
- Se probó con QtSvg.

## Para validar
1. La Barra, junto a Archivos, Tienda y Portal: el engranaje debe verse centrado y del mismo tamaño visual que sus vecinos (normal y Compacto).
2. Todas las apps y el escritorio.
3. A 16, 22 y 24 px sigue el icono de línea de siempre (no cambia).
