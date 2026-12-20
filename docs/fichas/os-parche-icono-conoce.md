# Parche · Icono de Conoce Borealis (2026-12-18)

**Aprobado por Andrés (2026-12-18).** Es el icono de la app nueva **Conoce Borealis**, el lugar donde la persona personaliza su escritorio, conoce lo que hace distinto a Borealis y vuelve tras cada actualización para ver lo nuevo. La app vive en la Barra mientras falten pasos, con un **aro de avance** alrededor.

**Icono: una constelación.**
- Una ventana de cielo nocturno con borde de plata lunar.
- Adentro, cuatro estrellas unidas por un trazo de aurora llevan hasta **Polaris**.
- Cada estrella es un paso que ya diste y Polaris es a donde llegas. Por eso conversa con el aro de avance.

*(Antes se probaron una brújula y un faro. Andrés los descartó porque se alejaban del tema astronómico, y quedaron guardados para otro uso.)*

## Qué trae
| Archivo | Qué es |
|---|---|
| `Orbit/scalable/apps/borealis-conoce.svg` | Icono Orbit (32 a 512 px) |
| `Orbit/16/apps/`, `22/apps/`, `24/apps/` `borealis-conoce.svg` | Versión de línea (familia 1, `ColorScheme-Text`): el trazo con sus estrellas y Polaris |
| `Orbit/index.theme` | **Reemplaza al actual.** Suma las carpetas `16/apps`, `22/apps` y `24/apps`; lo demás es igual |
| `vista-conoce.png` | En la Barra junto a sus vecinos, con el aro de avance a 34 y a 28, y la línea a 16/22/24 |

En el `.desktop` de la app va `Icon=borealis-conoce`.

## Instalar
```
cp -r Orbit/* /usr/share/icons/Orbit/
gtk-update-icon-cache -f /usr/share/icons/Orbit
```
Los temas de mezcla (`Orbit-Venus`, etc.) heredan de `Orbit`, así que no hay que tocarlos.

## El aro de avance (lo dibuja la Barra, no va en el SVG)
- El icono es **redondo y deja 4 px de margen** en su lienzo de 64, como los otros iconos redondos (Bienvenida, Navegador). Así el aro tiene aire.
- Se probó a **34 y a 28 px** dentro de la ficha de 46, con un aro de 2 a 3 px a 3 px del borde del icono. El trazo y Polaris se leen en los dos tamaños.

## Reglas
SVG Tiny 1.2, sin clip-path, sin mask, sin sombra de piso, centrado. Se probó con QtSvg.

## Para validar
1. En la Barra, con el aro de avance en 0 %, a la mitad y casi lleno, en Normal y en Compacto.
2. El icono no se mueve ni cambia de tamaño cuando aparece o desaparece el aro.
3. En Todas las apps y en el escritorio, junto a sus vecinos.
4. A 16–24 px (menús y avisos de Aura), sale la versión de línea.
