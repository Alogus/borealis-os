/*
 * Borealis OS · Maximizar y restaurar (pedido de Andrés, 2026-11-30): la animación de maximizar se
 * sentía mucho más rápida y fuerte que la de restaurar. Ahora maximizar tiene el ritmo suave de
 * restaurar: como la ventana recorre más espacio al crecer, se le da más tiempo (360 ms frente a 250).
 * Basado en el efecto "Estirar" (maximize) de KWin.
 * SPDX-FileCopyrightText: 2012 Martin Gräßlin <mgraesslin@kde.org>
 * SPDX-License-Identifier: GPL-2.0-or-later
 */

"use strict";

class MaximizeEffect {
    constructor() {
        effect.configChanged.connect(this.loadConfig.bind(this));
        effect.animationEnded.connect(this.restoreForceBlurState.bind(this));

        effects.windowAdded.connect(this.manage.bind(this));
        for (const window of effects.stackingOrder) {
            this.manage(window);
        }

        this.loadConfig();
    }

    loadConfig() {
        this.duration = animationTime(250);          // restaurar (el ritmo que le gustó a Andrés)
        this.durationGrow = animationTime(360);      // maximizar: más espacio, más tiempo
    }

    manage(window) {
        window.windowFrameGeometryChanged.connect(this.onWindowFrameGeometryChanged.bind(this));
        window.windowMaximizedStateChanged.connect(this.onWindowMaximizedStateChanged.bind(this));
        window.windowMaximizedStateAboutToChange.connect(this.onWindowMaximizedStateAboutToChange.bind(this));
    }

    onWindowMaximizedStateAboutToChange(window) {
        if (!window.visible) {
            return;
        }

        window.oldGeometry = Object.assign({}, window.geometry);

        if (window.maximizeAnimation1) {
            cancel(window.maximizeAnimation1);
            delete window.maximizeAnimation1;
        }
        let couldRetarget = false;
        if (window.maximizeAnimation2) {
            couldRetarget = retarget(window.maximizeAnimation2, 1.0, this.duration);
        }
        if (!couldRetarget) {
            window.maximizeAnimation2 = animate({
                window: window,
                duration: this.duration,
                animations: [{
                    type: Effect.CrossFadePrevious,
                    to: 1.0,
                    from: 0.0,
                    curve: QEasingCurve.OutCubic
                }]
            });
        }
    }

    onWindowMaximizedStateChanged(window) {
        if (!window.visible || !window.oldGeometry) {
            return;
        }
        // Borealis: muchas apps tardan un momento en tomar su tamaño nuevo (Konsole es inmediata).
        // Si todavía no cambió, la animación espera a que cambie; así todas se animan igual que Konsole.
        if (window.geometry.width === window.oldGeometry.width && window.geometry.height === window.oldGeometry.height) {
            window.maximizePending = true;
            return;
        }
        this.startAnimation(window);
    }

    startAnimation(window) {
        window.maximizePending = false;
        window.setData(Effect.WindowForceBlurRole, true);
        const oldGeometry = window.oldGeometry;
        const newGeometry = window.geometry;
        const grows = newGeometry.width * newGeometry.height > oldGeometry.width * oldGeometry.height;
        const duration = grows ? this.durationGrow : this.duration;
        window.maximizeAnimation1 = animate({
            window: window,
            duration: duration,
            animations: [{
                type: Effect.Size,
                to: {
                    value1: newGeometry.width,
                    value2: newGeometry.height
                },
                from: {
                    value1: oldGeometry.width,
                    value2: oldGeometry.height
                },
                curve: QEasingCurve.OutCubic
            }, {
                type: Effect.Translation,
                to: {
                    value1: 0,
                    value2: 0
                },
                from: {
                    value1: oldGeometry.x - newGeometry.x - (newGeometry.width / 2 - oldGeometry.width / 2),
                    value2: oldGeometry.y - newGeometry.y - (newGeometry.height / 2 - oldGeometry.height / 2)
                },
                curve: QEasingCurve.OutCubic
            }]
        });

        // Make sure all animations end on the same frame to prevent WindowForceBlurRole from being removed too early.
        retarget(window.maximizeAnimation2, 1.0, duration);
    }

    restoreForceBlurState(window) {
        window.setData(Effect.WindowForceBlurRole, null);
    }

    onWindowFrameGeometryChanged(window, oldGeometry) {
        // La app ya tomó su tamaño nuevo: ahora sí, la animación
        if (window.maximizePending && window.oldGeometry &&
            (window.geometry.width !== window.oldGeometry.width || window.geometry.height !== window.oldGeometry.height)) {
            this.startAnimation(window);
            return;
        }
        if (!window.maximizeAnimation1 ||
            // Check only dimension changes.
            (window.geometry.width == oldGeometry.width && window.geometry.height == oldGeometry.height) ||
            // Check only if last dimension isn't equal to dimension from which effect was started (window.oldGeometry).
            (window.oldGeometry.width == oldGeometry.width && window.oldGeometry.height == oldGeometry.height)
        ) {
            return;
        }

        // Cancel animation if window got resized halfway through it.
        cancel(window.maximizeAnimation1);
        delete window.maximizeAnimation1;

        if (window.maximizeAnimation2) {
            cancel(window.maximizeAnimation2);
            delete window.maximizeAnimation2;
        }
    }
}

new MaximizeEffect();

