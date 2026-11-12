# Borealis OS · Guía para Claude Code

Este repositorio construye **Borealis OS**: una imagen propia de sistema operativo sobre Fedora Atomic (Kinoite, KDE Plasma 6), con la experiencia de Borealis encima. Es gratis, ético y sin rastreadores.

## Con quién trabajas
- **Andrés** es el diseñador de experiencias y dueño del proyecto. **No programa.** Tú escribes el código y explicas **simple y por pasos, uno a la vez** (Andrés tiene mente TDAH). Cuando necesites que él haga algo, dale un solo paso, espera su confirmación y luego el siguiente.
- Responde siempre en **español**.

## Cómo trabajamos (igual que en el launcher Borealis TV)
- **Chat de diseño decide. Este repositorio (dev) construye.** No se cambia el diseño desde aquí.
- **Fuente de verdad del diseño:** `docs/os-decisiones-diseno.md` + el lienzo "Borealis OS · Pantallas clave" (https://claude.ai/artifact/WG5R1eLFXLxQhptQZn5wWr). Lo que no esté ahí no está decidido.
- **Un parche = un tema (una ficha de `docs/entregas/`).** Si algo falla, se sabe qué fue.
- Si algo no se puede hacer como dice la ficha, o se ve distinto al probar, **anótalo en `docs/notas-para-diseno.md`** para que Andrés lo lleve al chat de diseño.
- Andrés prueba cada versión en la máquina virtual "Borealis OS Test" (VirtualBox en su ROG Strix G16; Fedora Kinoite 45; usuario `alogus`; hostname `borealis-test`).

## Qué leer, en este orden
1. `docs/mision-y-principios.md`
2. `docs/borealis-os.md`
3. `docs/os-ruta-beta.md` — etapas; empezamos por terminar la **Etapa 0** y luego la **Alfa 0.1**.
4. `docs/os-arquitectura-informacion.md`
5. `docs/os-decisiones-diseno.md`
6. `docs/sistema-de-diseno/README.md` y `docs/sistema-de-diseno/tokens.json` (colores, tipografías, medidas, curvas)
7. Fichas en orden de construcción: `docs/entregas/os-barra.md` → `os-aura.md` → `os-todas-las-apps.md` → `os-ajustes.md` → `os-bienvenida.md`

## Reglas que no se rompen
- **Cero telemetría.** Nada de lo que hace la persona sale del PC. Apagar todo lo que consulte internet sin que la persona lo pida.
- **Seguridad:** nada de saltarse firmas ni abrir brechas. Imágenes firmadas. Sin código de Windows.
- **Sin marcas de Fedora** en la imagen (Fedora lo exige en derivados): nombre, logo y textos de Borealis OS.
- **Lenguaje de la interfaz:** "Ajustes" (nunca "Configuración"), "apps fijadas"/"fijar" (nunca "anclar"), "Barra", "Aura", "Todas las apps", "avisos". Tutear, frases cortas.
- La imagen se publica como `ghcr.io/alogus/borealis-os` (nombres en minúsculas).
