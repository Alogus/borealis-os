# Entrega a dev (Borealis OS): Ventanas y escritorio · v1 (2026-11-21)

**Estado:** lista para dev. Ficha nueva.
**Prototipo (manda sobre el texto):** `docs/prototipos/ventanas/prototipo.html` · https://claude.ai/artifact/NDaQmzrDVoFdqyLK2DS3Ry
**Decisiones:** `claude/os-decisiones-diseno.md` › "Marco de las ventanas e iconos del escritorio". Relacionadas: `os-barra.md` v2 (minimizar, miniaturas de grupo), `os-aura.md` v2 (Aura baja a la Barra).
**🆕 Marca (2026-11-22):** el color Brasa ahora se llama **Nova** (token `nova`, mismo valor #FF6F6F).
**Medidas:** píxeles lógicos (lienzo 1280 × 720). Curvas: entrada `cubic-bezier(0.22,1,0.36,1)`, salida `cubic-bezier(0.4,0,0.2,1)`.

## 1. Qué cubre
El marco de las ventanas (decoración de KWin), acomodar ventanas, grupos de dos ventanas e iconos del escritorio.

## 2. El marco
- **Radio 16** en las cuatro esquinas. Fondo de la app; borde 1 px blanco 12 %; sombra `0 18px 44px rgba(0,0,0,.45)`.
- **Ventana activa:** sombra `0 30px 80px rgba(0,0,0,.62)` y borde blanco 20 %. **Inactiva:** el contenido de la barra de título al 50 %.
- **Barra de título:** alto **44** (Compacto: **36**), relleno 0 10 0 14.
  - 🆕 (2026-11-29) **Todas las apps, nuestras y de terceros, igual:** **su icono** (22) + título de la ventana en **Montserrat 13/600**, con "…" si no cabe. Ya no se usa Gloock en la barra de título (Andrés: "el título de la ventana usa fuentes normales, como las otras ventanas del sistema").
- **Controles: una píldora** a la derecha (alto 32, radio 16, fondo blanco 9 %, relleno 0 3) con **Minimizar · Maximizar · Cerrar** (cada botón 34 × 26, radio 13; iconos 15–16, trazo 2). 🆕 (2026-11-29) Iconos en reposo en blanco 80 %. **Ratón encima: fondo blanco 24 % e icono en blanco pleno**; presionado, blanco 32 % (el `#3C3448` de antes casi no se veía). **"Cerrar" en Nova (#FF6F6F)** con su icono en Night. Maximizada: el segundo botón pasa a **Restaurar**. Cada botón tiene su **etiqueta emergente Borealis** (píldora, ver `os-barra.md` v2 § 5).
- **Maximizada:** sin radio y sin borde; llega hasta el borde de la Barra; Aura baja a la Barra.

## 3. Comportamiento
- **Mover:** arrastrar por la barra de título. Arrastrar una ventana maximizada o acomodada la restaura a su tamaño anterior, centrada bajo el puntero.
- **Doble clic en la barra:** maximizar / restaurar.
- **Estirar:** desde los cuatro bordes y las esquinas. **Mínimo 320 × 200** (cada app puede pedir más).
- **Abrir:** la ventana **crece desde su icono de la Barra**. **Minimizar:** viaja a su icono (360 ms). **Cerrar:** se encoge a 0.94 y se desvanece (200 ms).
- **Clic derecho en la barra de título:** Minimizar · Maximizar (o Restaurar) · Acomodar a la izquierda ("Logo" + "←") · Acomodar a la derecha ("Logo" + "→") · Siempre encima · Mover a otro Espacio · Cerrar ("Alt" + "F4").

## 4. Acomodar ventanas
- Arrastrar al **borde izquierdo o derecho** → media pantalla; al **borde de arriba** → maximizar. Antes de soltar, **vista previa**: recuadro con radio 16, borde 2 px del color de énfasis, relleno del color de énfasis al 18 % con desenfoque.
- Media pantalla: margen **8** a todos los lados, hasta el borde de la Barra. Aura baja a la Barra.
- **Ayuda para llenar el otro lado:** al acomodar una ventana, la otra mitad muestra **las demás ventanas abiertas, también las minimizadas**, en miniatura (tarjeta 190 de ancho: icono propio de la app + nombre arriba, contenido abajo; "· minimizada" si lo está), con el título **"¿Qué ventana va aquí?"** (**Montserrat 700, 20** 🆕 (tipografía, 2026-11-29)) y "Clic afuera o "Esc" deja este lado libre". Fondo de esa mitad: Night 55 % + desenfoque, borde punteado blanco 25 %, radio 16.
  - Clic en una → llena esa mitad. Clic afuera o "Esc" → el lado queda libre. **Las no elegidas quedan exactamente como estaban.**

## 5. Grupos de dos ventanas
- Dos ventanas acomodadas lado a lado forman un **grupo**.
- **Línea del medio:** zona de 16 px entre las dos; al pasar el ratón aparece una línea de 4 px del color de énfasis que se alarga. Arrastrarla **cambia el tamaño de las dos a la vez**; cada una conserva al menos **320** de ancho. Doble clic → mitad y mitad.
- Al hacer clic en una del grupo, **la otra sube con ella**.
- El grupo **se deshace** si se arrastra, maximiza o cierra una de las dos.
- En la Barra: pasar el ratón por el icono de una ventana agrupada muestra **el grupo y la ventana sola** (ver `os-barra.md` v2 § 5). Ahora que existen los grupos, esa parte de la Barra se completa en esta ficha.

## 6. Iconos del escritorio
- Ajustes › Escritorio y Barra › ICONOS DEL ESCRITORIO: **Papelera** (encendido) · **Este PC** · **Mi carpeta** (apagados).
- **Columna a la derecha** (Aura queda libre arriba a la izquierda), a 20 px del borde y desde y 20, cada 104 px.
- Cada icono: zona de 92 de ancho, radio 16. Cuadro de **56** con vidrio oscuro (Night 62 % + desenfoque) e icono de línea de 30 en el **color de énfasis**; nombre 13/600 con sombra de texto para leerse sobre cualquier fondo.
- **Ratón encima:** fondo **gris translúcido (blanco 14 %)** + aro del sistema. **Elegido:** tinte del color de énfasis. Clic elige; **doble clic abre en Archivos**; clic en el escritorio vacío quita la elección.
- La Papelera muestra su estado (vacía / con cosas) con su icono.

## 7. Tamaños
| | Normal | Compacto |
|---|---|---|
| Barra de título | 44 | 36 |
| Píldora de controles | 32 | 28 |

## 8. Teclado y lector
- "Logo" + "←" / "→": acomodar a un lado (abre la ayuda del otro lado). "Logo" + "↑": maximizar; "Logo" + "↓": restaurar o minimizar. "Alt" + "F4": cerrar. "Alt" + "Tab": cambiar de ventana.
- En la ayuda de acomodar: flechas entre miniaturas, "Enter" elige, "Esc" deja el lado libre.
- Lector: botones "Minimizar", "Maximizar", "Restaurar", "Cerrar"; al acomodar: "¿Qué ventana va aquí? <n> ventanas".

## 9. Lite (LXQt)
- Mismo marco y botones (tema de Openbox/xfwm con nuestras medidas), sin sombra fuerte ni desenfoque. Acomodar a los bordes sí; **sin ayuda para el otro lado ni grupos**. Sin recorridos: fundidos de 120 ms.

## 10. Cómo se construye (para dev)
- **Decoración de KWin propia** (Aurorae o decoración en C++/QML) con estas medidas y la píldora.
- **Acomodar y vista previa:** la función de acomodar de KWin (quick tile) con su contorno estilizado. **Ayuda del otro lado y grupos:** script o efecto propio de KWin (KWin ya tiene "asistente de acomodar" en algunas versiones: revisar y estilizar antes de escribir uno nuevo).
- Abrir/minimizar hacia el icono: geometría del icono que informa la Barra.
- Iconos del escritorio: la vista de carpeta del escritorio de Plasma con nuestro estilo, o una capa propia si no se logra el aspecto.
- **Apps que dibujan su propia barra** (muchas de GNOME, navegadores): no usan nuestro marco. Pedirles el orden de botones y el tema; no se puede la píldora exacta. Anotar cuáles.
- **Puntos a probar y traer a diseño:** esquinas redondas abajo según la versión de Plasma; fluidez de la línea del medio en la máquina virtual; que el grupo sepa qué dos ventanas lo forman (lo necesita la Barra).

## Para validar
- Acomodar Archivos a la izquierda, elegir Firefox para la derecha, mover la línea del medio, abrir otra ventana encima y volver al grupo desde la Barra.
- Minimizar y volver: viaja al icono.
- Firefox con su propio icono en la barra de título.
- Papelera en el escritorio; encender Este PC y Mi carpeta.
Cualquier diferencia: anotarla en `notas-para-diseno.md`.
