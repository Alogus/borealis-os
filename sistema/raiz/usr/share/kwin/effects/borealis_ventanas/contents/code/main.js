/*
 * Borealis OS · Movimiento de las ventanas (ficha os-barra v2 § 6 y § 12).
 * - Minimizar: la ventana se encoge y viaja hasta su icono en la Barra (360 ms, curva de salida).
 * - Volver: el camino al revés (360 ms, curva de entrada).
 * - Abrir: la ventana crece desde su icono (si Plasma ya sabe dónde está) o desde la Barra.
 * - Cerrar: se encoge un poco y se desvanece (como el efecto "Escalar" de Plasma).
 * Si la Barra no informó dónde está el icono, la ventana viaja al centro de la Barra.
 * Basado en los efectos "Aplastar" (squash) y "Escalar" (scale) de KWin, GPL-2.0-or-later.
 */
"use strict";

const lista_negra = {
    "ksmserver ksmserver": [],
    "ksmserver-logout-greeter ksmserver-logout-greeter": [],
    "ksplashqml ksplashqml": [],
    "spectacle org.kde.spectacle": ["region-editor"],
};

class BorealisVentanas {
    constructor() {
        effect.configChanged.connect(this.leerAjustes.bind(this));
        effect.animationEnded.connect(this.limpiar.bind(this));
        effects.windowAdded.connect(this.alAbrir.bind(this));
        effects.windowClosed.connect(this.alCerrar.bind(this));
        effects.windowAdded.connect(this.escucharMinimizar.bind(this));
        for (const w of effects.stackingOrder)
            this.escucharMinimizar(w);
        this.leerAjustes();
    }

    leerAjustes() {
        this.viaje = animationTime(360);
        this.cierre = animationTime(200);
    }

    static esVentanaDeApp(w) {
        if (w.windowClass == "plasmashell plasmashell" || w.windowClass == "plasmashell org.kde.plasmashell")
            return w.hasDecoration;
        const etiquetas = lista_negra[w.windowClass];
        if (etiquetas && (etiquetas.length === 0 || etiquetas.includes(w.tag)))
            return false;
        if (w.hasDecoration)
            return true;
        if (w.popupWindow || w.lockScreen || w.outline || !w.managed)
            return false;
        return w.normalWindow || w.dialog;
    }

    // Dónde está el icono de la ventana; si no se sabe, el centro de la Barra (abajo)
    static destino(w) {
        const icono = w.iconGeometry;
        if (icono.width > 0 && icono.height > 0)
            return icono;
        let area = null;
        try { area = w.screen.geometry; } catch (e) { area = null; }
        if (!area || !area.width)
            area = { x: 0, y: 0, width: 1920, height: 1080 };
        return { x: area.x + area.width / 2 - 23, y: area.y + area.height - 14 - 55, width: 46, height: 46 };
    }

    static desplazamiento(w, icono) {
        const g = w.geometry;
        return {
            value1: icono.x - g.x - (g.width - icono.width) / 2,
            value2: icono.y - g.y - (g.height - icono.height) / 2
        };
    }

    forzar(w) {
        w.setData(Effect.WindowForceBackgroundContrastRole, true);
        w.setData(Effect.WindowForceBlurRole, true);
    }
    limpiar(w) {
        w.setData(Effect.WindowForceBackgroundContrastRole, null);
        w.setData(Effect.WindowForceBlurRole, null);
    }

    escucharMinimizar(w) {
        w.minimizedChanged.connect(() => {
            if (w.minimized)
                this.alMinimizar(w);
            else
                this.alVolver(w);
        });
    }

    alMinimizar(w) {
        if (effects.hasActiveFullScreenEffect)
            return;
        if (w.vueltaAnim) {
            if (redirect(w.vueltaAnim, Effect.Backward))
                return;
            cancel(w.vueltaAnim);
            delete w.vueltaAnim;
        }
        if (w.idaAnim) {
            if (redirect(w.idaAnim, Effect.Forward))
                return;
            cancel(w.idaAnim);
        }
        const icono = BorealisVentanas.destino(w);
        const g = w.geometry;
        this.forzar(w);
        w.idaAnim = animate({
            window: w,
            curve: QEasingCurve.InOutCubic,
            duration: this.viaje,
            keepAlive: false,
            animations: [
                { type: Effect.Size, from: { value1: g.width, value2: g.height }, to: { value1: icono.width, value2: icono.height } },
                { type: Effect.Translation, from: { value1: 0, value2: 0 }, to: BorealisVentanas.desplazamiento(w, icono) },
                { type: Effect.Opacity, from: 1.0, to: 0.0 }
            ]
        });
    }

    alVolver(w) {
        if (effects.hasActiveFullScreenEffect)
            return;
        if (w.idaAnim) {
            if (redirect(w.idaAnim, Effect.Backward))
                return;
            cancel(w.idaAnim);
            delete w.idaAnim;
        }
        if (w.vueltaAnim) {
            if (redirect(w.vueltaAnim, Effect.Forward))
                return;
            cancel(w.vueltaAnim);
        }
        const icono = BorealisVentanas.destino(w);
        const g = w.geometry;
        this.forzar(w);
        w.vueltaAnim = animate({
            window: w,
            curve: QEasingCurve.OutQuint,
            duration: this.viaje,
            keepAlive: false,
            animations: [
                { type: Effect.Size, from: { value1: icono.width, value2: icono.height }, to: { value1: g.width, value2: g.height } },
                { type: Effect.Translation, from: BorealisVentanas.desplazamiento(w, icono), to: { value1: 0, value2: 0 } },
                { type: Effect.Opacity, from: 0.0, to: 1.0 }
            ]
        });
    }

    // Abrir: las ventanas de app crecen desde su icono (o desde la Barra); los diálogos, en su lugar
    alAbrir(w) {
        if (effects.hasActiveFullScreenEffect || !BorealisVentanas.esVentanaDeApp(w) || !w.visible)
            return;
        if (effect.isGrabbed(w, Effect.WindowAddedGrabRole))
            return;
        this.forzar(w);
        if (w.normalWindow) {
            const icono = BorealisVentanas.destino(w);
            const g = w.geometry;
            w.abrirAnim = animate({
                window: w,
                curve: QEasingCurve.OutQuint,
                duration: this.viaje,
                animations: [
                    { type: Effect.Size, from: { value1: icono.width, value2: icono.height }, to: { value1: g.width, value2: g.height } },
                    { type: Effect.Translation, from: BorealisVentanas.desplazamiento(w, icono), to: { value1: 0, value2: 0 } },
                    { type: Effect.Opacity, from: 0.0, to: 1.0 }
                ]
            });
        } else {
            w.abrirAnim = animate({
                window: w,
                curve: QEasingCurve.OutCubic,
                duration: this.cierre,
                animations: [
                    { type: Effect.Scale, from: 0.9 },
                    { type: Effect.Opacity, from: 0 }
                ]
            });
        }
    }

    alCerrar(w) {
        if (effects.hasActiveFullScreenEffect || !BorealisVentanas.esVentanaDeApp(w))
            return;
        if (!w.visible || w.skipsCloseAnimation)
            return;
        if (effect.isGrabbed(w, Effect.WindowClosedGrabRole))
            return;
        if (w.abrirAnim) {
            cancel(w.abrirAnim);
            delete w.abrirAnim;
        }
        this.forzar(w);
        w.cerrarAnim = animate({
            window: w,
            curve: QEasingCurve.InCubic,
            duration: this.cierre,
            animations: [
                { type: Effect.Scale, to: 0.9 },
                { type: Effect.Opacity, to: 0 }
            ]
        });
    }
}

new BorealisVentanas();
