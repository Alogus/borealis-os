// Confeti y serpentinas, la misma física de Confetti.java del launcher (§ 7): cañones a los 0,5 s
// (90 papeles + 10 serpentinas desde las esquinas de abajo); a los 2,7 s, lluvia desde arriba (110)
// + otra ronda de cañones (80 + 8). Colores Lily, Peach, Melon, blanco y amarillo suave.
import QtQuick

Canvas {
    id: lienzo
    property bool activo: true
    renderStrategy: Canvas.Cooperative

    property var papeles: []
    property var serpentinas: []
    property real inicio: 0
    property real ultimo: 0
    property bool ronda1: false
    property bool ronda2: false
    readonly property var colores: ["#B79CFE", "#E99794", "#FE9565", "#FFFFFF", "#B79CFE", "#E99794", "#FE9565", "#FFE9A8"]
    readonly property real k: width / 1920

    function r(a, b) { return a + Math.random() * (b - a) }
    function papel() {
        return { color: colores[Math.floor(Math.random() * 8)], size: r(14, 26) * k, rot: r(0, 360), vr: r(-420, 420), phase: r(0, 6.28), flap: r(7, 14) }
    }
    function canones(n, m) {
        const w = width, h = height
        for (let i = 0; i < n; i++) {
            const izq = !(i & 1), p = papel(), ang = r(48, 84) * Math.PI / 180, sp = r(1300, 2700) * k
            p.x = (izq ? 0.015 : 0.985) * w
            p.y = h * 0.99
            p.vx = Math.cos(ang) * sp * (izq ? 1 : -1)
            p.vy = -Math.sin(ang) * sp
            papeles.push(p)
        }
        for (let j = 0; j < m; j++) {
            const izq = !(j & 1), ang = r(55, 82) * Math.PI / 180, sp = r(1500, 2500) * k
            serpentinas.push({ color: colores[Math.floor(Math.random() * 4)], hx: (izq ? 0.02 : 0.98) * w, hy: h * 0.98,
                               hvx: Math.cos(ang) * sp * (izq ? 1 : -1), hvy: -Math.sin(ang) * sp, pts: [], age: 0,
                               life: r(0.9, 1.5), since: 1, droop: 0, ph: r(0, 6.28) })
        }
    }
    function lluvia(n) {
        for (let i = 0; i < n; i++) {
            const p = papel()
            p.x = r(0, width)
            p.y = r(-0.5 * height, -20 * k)
            p.vx = r(-160, 160) * k
            p.vy = r(60, 420) * k
            papeles.push(p)
        }
    }

    Timer {
        id: cuadro
        interval: 16
        repeat: true
        running: lienzo.activo && lienzo.visible
        onTriggered: lienzo.requestPaint()
    }
    Component.onCompleted: {
        inicio = Date.now()
        ultimo = inicio
    }

    onPaint: {
        const c = getContext("2d")
        const ahora = Date.now()
        const dt = Math.min(0.05, (ahora - ultimo) / 1000), T = (ahora - inicio) / 1000
        ultimo = ahora
        if (!ronda1 && T > 0.5) { ronda1 = true; canones(90, 10) }
        if (!ronda2 && T > 2.7) { ronda2 = true; lluvia(110); canones(80, 8) }
        const w = width, h = height, g = 1250 * k, drag = Math.max(0, 1 - 2.1 * dt), TRAIL = 22
        c.clearRect(0, 0, w, h)
        papeles = papeles.filter(p => {
            p.vy += g * dt; p.vx *= drag; p.vy *= drag
            p.x += p.vx * dt; p.y += p.vy * dt
            p.rot += p.vr * dt; p.phase += p.flap * dt
            if (p.y > h + 60 * k || p.x < -80 * k || p.x > w + 80 * k)
                return false
            const flip = Math.cos(p.phase), bw = p.size, bh = p.size * 0.5 * Math.max(0.12, Math.abs(flip))
            c.save()
            c.translate(p.x, p.y)
            c.rotate(p.rot * Math.PI / 180)
            c.globalAlpha = flip < 0 ? 200 / 255 : 1
            c.fillStyle = p.color
            c.fillRect(-bw / 2, -bh / 2, bw, bh)
            c.restore()
            return true
        })
        c.lineCap = "round"
        c.lineJoin = "round"
        c.lineWidth = 9 * k
        serpentinas = serpentinas.filter(s => {
            s.age += dt
            if (s.age < s.life) {
                s.hvy += g * 0.55 * dt
                s.hvx += Math.cos(s.age * 15 + s.ph) * 1500 * k * dt
                const d = Math.max(0, 1 - 1.6 * dt)
                s.hvx *= d; s.hvy *= d
                s.hx += s.hvx * dt; s.hy += s.hvy * dt
                s.since += dt
                if (s.since >= 0.02) {
                    s.since = 0
                    s.pts.unshift([s.hx, s.hy])
                    if (s.pts.length > TRAIL) s.pts.pop()
                }
            } else {
                s.droop += (260 + 700 * (s.age - s.life)) * k * dt
                if (s.age - s.life > 1.1) return false
            }
            if (s.pts.length > 1) {
                c.globalAlpha = s.age < s.life ? 1 : Math.max(0, 1 - (s.age - s.life) / 1.1)
                c.strokeStyle = s.color
                c.beginPath()
                for (let j = 0; j < s.pts.length; j++) {
                    const yy = s.pts[j][1] + s.droop * (j / TRAIL)
                    if (j) c.lineTo(s.pts[j][0], yy)
                    else c.moveTo(s.pts[j][0], yy)
                }
                c.stroke()
            }
            return true
        })
        c.globalAlpha = 1
        if (T > 3 && papeles.length === 0 && serpentinas.length === 0)
            activo = false
    }
}
