# Patrones de interacción

Patrones probados en el launcher. Cada pantalla nueva arranca de uno de estos.

## Enfocar = ver, "OK" = aplicar

En los selectores (fondos, sonidos, iconos y distribución), enfocar una opción ya muestra o hace sonar el resultado. "OK" lo aplica y lo guarda al instante, con la insignia de check. "Atrás" vuelve sin aplicar lo enfocado.

## Columna + panel (Ajustes)

- A la izquierda, una columna de tarjetas de grupo (380 px). Mi perfil va primero; Apoya a Borealis va al final, tras una línea fina.
- A la derecha, un panel (736 × 624) con el título en Gloock y filas agrupadas por secciones de color.
- Enfocar una tarjeta cambia el panel sin abrir otra pantalla.

## Secciones dentro de un panel

Las filas se agrupan con un encabezado de sección (Montserrat 13/700, mayúsculas, espaciado 0.08em) en un color de marca, separadas por una línea fina. Ejemplo: Apariencia = PANTALLA (peach) + SONIDOS (lily).

## Fila de apps fijadas

- Es la primera fila de la cuadrícula de Todas las apps: mismas columnas y celdas.
- Caben tantas apps como columnas (6, 8 o 10).
- El "+" punteado ocupa el siguiente lugar libre. Debajo dice "Fijar apps" al enfocarlo.
- Las apps se llenan en orden, sin huecos.

## Modo fijar ("Tus apps a la mano")

La fila de apps fijadas **viaja** del Home a la cabecera; debajo aparece Todas las apps con check en las ya fijadas. "OK" fija o quita. Sin lugares: aviso en melon por 1.8 s.

## Editor a pantalla completa

Título en Gloock 34, instrucción, dos miniaturas en vivo arriba y opciones en tarjetas abajo. Pie con pastillas de atajos.

## Pastillas de atajos

Al pie de un modo o editor: `"OK" · Aplicar`, `"Atrás" · Volver`. Muestran solo lo que hace cada botón en esa pantalla.

## Onboarding

Ventana centrada (960 × 608) sobre el fondo aurora, indicador de pasos arriba, título en Gloock, subtítulo y botones al pie. El orden: configurar → mostrar lo que puede hacer → pedir apoyo → celebrar.

## Avisos breves

Una línea en el color que corresponde (melon para límites), centrada sobre el pie, por 1.8 s. Sin ventanas emergentes para lo que se puede decir en una línea.
