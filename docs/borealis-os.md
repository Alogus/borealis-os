# Borealis OS (idea, 2026-11-10)

Plan completo en el doc "Borealis OS: plan para un sistema compatible con Windows" (https://claude.ai/artifact/KCBi74FTjB4E3jdoCz3TEA).
Sistema de diseño compartido: "Borealis · Sistema de diseño" (https://claude.ai/artifact/QiZFLEp2YybwQBYRJQvBxn). Copia en `docs/sistema-de-diseno/`.

## Dos ediciones (pedido de Andrés, 2026-11-11)
- **Borealis OS Lite:** rescatar computadores con arquitectura "vieja" y devolverles la vida. Ligero, sin blur ni efectos pesados (mismo criterio que Borealis Lite para TV), pocos recursos. Corre sobre **LXQt** (decisión D9).
- **Borealis OS (completo):** más robusto, con funciones avanzadas (capa .exe completa, Modo Windows, Centro de gráficos NVIDIA, Modo TV, etc.). Corre sobre **KDE Plasma**.
- Por decidir: requisito mínimo de Lite (solo 64 bits).

## Requisito anotado por Andrés (2026-11-10): Modo TV
El OS debe tener un **Modo TV**: una experiencia tipo launcher Borealis (pantalla de 10 pies, control/teclado/mando) desde la que se puedan abrir apps de streaming. **Se trabaja más adelante**, no ahora. Ojo con el DRM: streaming en HD en un PC Linux depende de Widevine (licencia de Google) o de usar los navegadores/apps que ya lo traen.

## Equipo de desarrollo de Andrés
ASUS ROG Strix G16: Ryzen 9 7845HX, 16 GB de RAM, 1 TB, NVIDIA RTX 4060 (Ada; la soportan los módulos abiertos de NVIDIA). Es su PC principal con Windows (usa WSL/Ubuntu): el prototipo va en máquina virtual. Para la fase de hardware real conviene un segundo disco o una partición aparte, no reemplazar Windows.

## Punto de partida
Las bases del launcher Borealis 4 (Android TV). Se hereda el diseño y la lógica de experiencia, no el código (Java/Android → QML/KDE): colores y fuentes, blur y transición Enfoque, Ajustes (columna + panel, Mi perfil), apps fijadas y el "+", Todas las apps + iconos y distribución, patrones (enfocar = ver, las cosas viajan, subpanel que crece), onboarding (Preparando / Conoce Borealis), sonidos, guía de textos, Acerca de / Apoya, accesibilidad. Las reglas del control remoto se adaptan a ratón, teclado y táctil.

## Base técnica
- No se usa código de Windows. Base: Linux inmutable — **Fedora Kinoite 45** (KDE Plasma 6) — + interfaz Borealis encima, como **imagen propia** (bootc / imagen atómica), al estilo de Bazzite o Bluefin.
- .exe con Wine/Proton, cada app en su propia burbuja, recetas por programa (app propia **Puente**).
- Drivers de Windows (.sys) no cargan: usar drivers de Linux + módulos abiertos de NVIDIA. Panel propio "Centro de gráficos".
- Adobe: Photoshop (2021 estable, 2025 inestable) y Lightroom funcionan con parches de Wine (2026). Resto por probar.
- Anti-trampas a nivel kernel: no se puede; se informa claro en la Tienda.
- "Modo Windows" opcional en VM con licencia del usuario para lo que falle.
- Navegador propio a futuro: fork automatizado de Chromium (parches ungoogled-chromium). Netflix/DRM requiere licencia Widevine de Google; mientras tanto, Firefox/Brave desde Flathub. No usar reemplazos no oficiales de Widevine.
- Principios: cero telemetría, Secure Boot, disco cifrado, apps aisladas, sin contraseñas de terceros.
