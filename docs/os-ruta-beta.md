# Borealis OS · Ruta a la beta (2026-11-11)

Cómo pasamos de diseño y fichas a un sistema que se puede instalar y probar. Cada etapa termina con algo que Andrés **prueba con sus manos**. Nombres de versión: **Alfa** (solo Andrés) → **Beta cerrada** (invitados) → Beta pública → 1.0.

## Cómo funciona por dentro (lo que cambia frente al launcher)
- Borealis OS es una **imagen propia** construida sobre Fedora Kinoite (imagen atómica / bootc), como hacen Bazzite o Bluefin.
- La receta de la imagen vive en este **repositorio de GitHub** (`alogus/borealis-os`, privado). Cada cambio aprobado → GitHub la construye sola y la **firma**.
- La máquina virtual de prueba **se actualiza a la nueva imagen** y, si algo falla, se vuelve a la anterior al reiniciar. Es el equivalente a `./ship.sh` + `adb install` del launcher.
- Regla de siempre: **un parche = un tema** (una ficha). Si algo falla, se sabe qué fue.

## Etapa 0 · Preparar el taller (una sola vez)
1. ✅ **Hecho 2026-11-11.** VirtualBox + Fedora Kinoite 45 en la máquina virtual "Borealis OS Test" del ROG (6 GB RAM, 4 núcleos, 64 GB, EFI, sin cifrado). Hostname `borealis-test`, usuario `alogus`.
   - ✅ Prueba de la fase 1: **actualizar y volver atrás** (45.1.4 ⇄ 45.20261111.0 con `rpm-ostree rollback`). Firmas GPG de Fedora válidas.
   - ✅ Prueba de la fase 1: **abrir un .exe** — Notepad++ 8.9.8.1 instalado y corriendo con Bottles (Flathub), botella "Prueba" (entorno Aplicación). Instalación manual = lo que Puente automatizará.
   - Notas de la máquina virtual: gráficos por software (`llvmpipe`, sin 3D); VirtualBox se pausa si su ventana no está activa (Windows le baja la prioridad; WSL/Hyper-V activo puede influir). Mejorable más adelante (aceleración 3D).
   - Observación de diseño: la ventana de un programa de Windows trae su propio estilo; Enfoque y blur no llegan ahí, como ya estaba previsto.
2. ✅ **Hecho 2026-11-11.** Repositorio `alogus/borealis-os` en GitHub (privado, con README, sin licencia todavía).
3. ✅ Claude Code instalado en WSL (Ubuntu) del ROG. Modelo para dev: **Fable 5.2**.
**Lista cuando:** Claude Code trabaja en el repositorio clonado y puede subir cambios a GitHub. ✅ **Lista 2026-11-12** (carpeta conectada, documentos subidos, llave de firma guardada en GitHub).

## Etapa 1 · Alfa 0.1 "Hola, Borealis" (primer producto propio)
La imagen mínima con identidad: nombre Borealis OS, logo en el arranque, fondo aurora, Gloock y Montserrat, colores del sistema de diseño, sin marcas de Fedora (Fedora lo exige en derivados), cero telemetría. Construcción automática y firmada en GitHub.
**Prueba de Andrés:** pasar la máquina virtual a la imagen Borealis, ver el arranque con el logo, actualizar y volver atrás.
✅ **Probada 2026-11-12** en "Borealis OS Test", versión `0.1.20261112.2`:
- Imagen construida, publicada (privada) y firmada en GitHub. La máquina virtual la descarga con una clave de solo lectura (`/etc/ostree/auth.json`) y ya solo acepta imágenes firmadas (`ostree-image-signed`).
- Logo que respira en el arranque, escritorio oscuro, fondo Aurora en el inicio de sesión. En el escritorio Aurora aparece en la lista (el usuario `alogus` ya tenía su fondo de antes; una persona nueva lo recibe solo). Se ve suave y con los tres colores.
- Actualizar: probado (0.1 build 1 → build 2). Volver atrás: probado en la Etapa 0; con imágenes Borealis se prueba en la próxima alfa.

## Etapa 2 · Alfas 0.2 a 0.6: la ola 1 de diseño, ficha por ficha
Una ficha = un parche = una alfa, en este orden:
1. `entregas/os-barra.md` → 0.2 ✅ **Probada 2026-11-12** (con piezas provisionales y diferencias anotadas en `notas-para-diseno.md`)
2. `entregas/os-aura.md` → 0.3 ⏸️ **En pausa 2026-11-13** (partes 1 y 2 probadas, parte 3 construida sin probar; la ficha se rediseña)
3. `entregas/os-todas-las-apps.md` → 0.4
4. `entregas/os-ajustes.md` (Ajustes v1) → 0.5
5. `entregas/os-bienvenida.md` → 0.6
**Prueba de Andrés en cada una:** actualizar la máquina virtual, revisar contra el lienzo, anotar diferencias y llevarlas a diseño.

## Etapa 3 · Alfa 0.7: instalador
Una ISO de Borealis OS para instalar desde cero (no actualizando un Kinoite), con la Bienvenida al primer arranque.
**Prueba:** máquina virtual nueva → instalar desde la ISO → llegar al escritorio sin tocar la terminal.

## Etapa 4 · Alfa 0.8: hardware real
USB en vivo y luego un segundo disco en el ROG (Windows no se toca). Driver de NVIDIA (RTX 4060), suspensión, batería, wifi, pantalla externa, panel táctil.
**Prueba:** una semana usando Borealis OS en el ROG para el día a día.

## Etapa 5 · Alfa 0.9: lo mínimo para vivir en él
- Navegador: Firefox o Brave desde Flathub mientras llega el navegador propio.
- **Archivos v1** y **Tienda v1** (D7). Punto a decidir: si la beta espera por ellas o usa temporalmente las de KDE con tema Borealis.
- **Puente básico:** abrir un .exe sencillo con doble clic.
- Actualizaciones automáticas y "Volver a la versión anterior" en Ajustes.

## Etapa 6 · Beta cerrada 0.10
- Entrada solo si: instala desde la ISO, se actualiza y vuelve atrás bien, y Andrés lo usó una semana sin bloqueos.
- 5 a 10 probadores invitados, con hardware variado (incluido uno viejo para pensar en Lite).
- Canal de actualizaciones "beta" aparte del estable.
- Reportes de fallos **a mano** (formulario o GitHub), porque Borealis no tiene telemetría.
- **Construcción limpia** (2026-12-04): la beta, la estable y la imagen para instalar en disco se construyen siempre **desde cero**, sin reusar pasos guardados de construcciones anteriores. En GitHub: Actions › Construir Borealis OS › Run workflow › marcar "Construcción limpia". La del domingo ya es limpia.
- **Sin modo prueba** (2026-12-04): se construyen con `MODO_PRUEBA=OFF`; Archivos y Ajustes se compilan sin él y `borealis-prueba` no viene en la imagen. El modo prueba es solo para las alfa.

## Retomada 2026-11-15: fichas v2 con prototipos
Diseño aprobó los prototipos (`docs/prototipos/`). Las fichas nuevas van en `docs/fichas/`, una a la vez; una ficha = una alfa. Orden: Barra v2 → Aura → Centro rápido → Todas las apps → Ventanas → Ajustes → Archivos → Entrar y salir → Bienvenida.
- **Barra v2 (0.4):** entregas 1 (piezas y estados) y 2 (miniaturas) hechas. **Abierta:** entrega 3 y los pendientes listados en `notas-para-diseno.md` (2026-11-16). Se retoma junto con otro avance.

## Después de la beta
Ola 2 (arranque, bloqueo, ventanas, Vista general), ola 3 (Puente completo, Centro de gráficos), navegador propio, Borealis OS Lite (LXQt) y Modo TV.
