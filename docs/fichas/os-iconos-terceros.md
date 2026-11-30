# Entrega a dev (Borealis OS): Iconos de apps de terceros · v1 (2026-11-29)

**Estado:** lista para dev. Decidido por Andrés el 2026-11-29.
**Relacionadas:** `os-iconos-implementacion.md` (nuestros iconos), `os-kit-iconos.md` (Orbit: nuestras apps van como objeto libre, sin caja), `os-barra.md`, `os-todas-las-apps.md`.
**Regla de siempre:** las apps de terceros (Firefox, Spotify y cualquier otra que no sea de Borealis) muestran **su propio icono, tal como viene**. Nunca se recolorea, ni se recorta con nuestra forma, ni se le pone nada encima del dibujo.

## 1. La caja: solo cuando hace falta
- **Por defecto, sin caja:** el icono va grande, directo sobre la Barra o Todas las apps, igual que nuestras apps Orbit.
  - Todas las apps (ficha de 64): icono de **56**. Barra (ficha de 46; Compacto 38): icono de **38** (Compacto 32).
- **Al pasar el ratón o con el foco del teclado:** aparece la caja (blanco 9 %, radio de la ficha) con el aro del sistema, como hoy.
- **La caja se queda siempre puesta** (blanco 9 %) **solo en estos casos**, que el sistema detecta solo:
  1. **Icono oscuro:** su brillo medio (de los píxeles que no son transparentes) es menor al 25 %; sobre Night se perdería. En ese caso la caja va en **blanco 14 %**.
  2. **Icono pequeño o borroso:** el tamaño más grande que trae es menor que el que necesitamos. **Nunca se agranda más del doble**; se muestra a su tamaño, centrado en la caja. Pasa mucho con programas de Windows de Portal (la app), que traen iconos de 32 o 48.
  3. **Sin icono** (§ 3).

## 2. Que se vean del mismo tamaño
- **De dónde sale:** del tema de iconos del sistema (los `.desktop`) o del paquete de la app (Flatpak); siempre **el más grande disponible, mejor si es SVG**. Programas de Windows: el icono que trae el `.exe`, el más grande.
- **Recortar el aire transparente** que traen algunos iconos alrededor del dibujo (se calcula una vez al instalar y se guarda).
- **Compensación óptica:** un icono redondo se ve más chico que uno cuadrado del mismo tamaño. Si el dibujo es casi un círculo, va **un 6 % más grande**.

## 3. Apps sin icono
- **Su inicial** (Montserrat 700, blanco, 45 % del tamaño de la ficha) sobre un color de la paleta (Lily, Peach, Melon, Neptune, aurora-verde) **elegido por el nombre de la app**, así cada app tiene siempre el mismo color. Ficha con el radio de siempre.
- Si la app no trae ni nombre: "Aviso" o "App" con el icono `apps` de la familia 1, nunca un nombre técnico.

## 4. Temas de iconos
- **En la alfa no se puede elegir otro tema de iconos** (Papirus, etc.). Se ve en Ajustes › Apariencia **después de la alfa**, cuando Orbit esté probado.

## 5. Lite (LXQt)
- Mismas reglas. Si calcular el brillo o el recorte pesa, se hace una vez al instalar la app.

## Para validar
- Firefox, Spotify y un programa de Windows de Portal juntos en la Barra y en Todas las apps: se ven del mismo tamaño, sin caja salvo el que la necesite.
- Una app con icono oscuro (por ejemplo, de terminal): lleva la caja clara.
- Una app sin icono: inicial sobre su color.
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
