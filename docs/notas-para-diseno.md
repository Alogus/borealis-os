# Notas para el chat de diseño

Aquí dev anota lo que no se pudo hacer como dice una ficha, o lo que se ve distinto al probar. Andrés lo lleva al chat de diseño. Una entrada por tema, con fecha y ficha.


## 2026-11-12 · Alfa 0.1 "Hola, Borealis"
1. **Aviso de actualizaciones apagado.** El aviso de Plasma (Discover) consultaba internet solo. Lo apagamos por la regla de cero telemetría. Hoy el sistema **no busca actualizaciones por su cuenta**. Falta decidir el valor por defecto de "Actualizar solo" (Ajustes › Sistema), porque las correcciones de seguridad importan.
2. **Prueba de conexión apagada.** Fedora llamaba a fedoraproject.org cada pocos minutos para saber si hay internet. Al apagarla, el sistema **ya no detecta solo** las redes wifi que piden iniciar sesión (hotel, aeropuerto). Hay que decidir si se activa con un servidor propio o desde Ajustes.
3. **La hora sí se sigue sincronizando por internet** (servidores públicos de hora). Sin eso fallan las páginas seguras. Hay que decidir si se avisa en "Lo que Borealis no hace" o en Privacidad.
4. **Por dentro el sistema todavía dice "fedora"** (el identificador técnico). Lo usan herramientas como toolbox y Discover. En pantalla se ve "Borealis OS".
5. **Algunos paquetes de Fedora siguen instalados** (fondos y aspectos) porque Plasma depende de ellos. Se borraron sus imágenes, así que no se ven.
6. **Fondo Aurora:** se genera con la misma fórmula del sistema de diseño (tres resplandores sobre `night-ground`). Lleva un ruido muy leve para que el degradado no se vea en escalones.
7. **Arranque:** el logo respira con la medida de "Preparando tu PC" (opacidad 0,75 ↔ 1, escala 1 ↔ 1,04, 2,6 s), centrado sobre `night`, a un 14 % del ancho de la pantalla. "Iniciar la versión anterior" todavía no aparece en el arranque; hoy se hace desde el menú de GRUB.
8. **Apps:** se apagó el repositorio de apps de Fedora y queda Flathub (lo que usará la Tienda).
9. **Firefox** viene con Fedora; le apagamos la telemetría, los estudios, Pocket y los patrocinados, y la página de inicio de Fedora.
