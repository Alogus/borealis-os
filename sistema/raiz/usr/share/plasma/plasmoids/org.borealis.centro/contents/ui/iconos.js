// Borealis OS · Iconos del Centro rápido (los mismos caminos del prototipo, 24 × 24)
.pragma library

function c(d) { return { d: d } }
function lleno(d) { return { d: d, relleno: true } }
function tenue(d) { return { d: d, tenue: true } }

const ONDAS = ["M3.5 10.2a12 12 0 0 1 17 0", "M6.4 13.6a7.6 7.6 0 0 1 11.2 0", "M9.4 16.9a3.6 3.6 0 0 1 5.2 0", "M11.99 19.9h.02"]
const RAYA = "M4.5 4.5l15 15"

function wifi(encendido) {
    const r = ONDAS.map(c)
    if (!encendido) r.push(c(RAYA))
    return r
}
// Señal de una red (1 a 4 rayitas): las que faltan, tenues
function senal(nivel) {
    return ONDAS.map((d, i) => i < 4 - nivel ? tenue(d) : c(d))
}
// Conexión por cable (sin Wi‑Fi en el equipo): familia 1 (a/cable)
function cable() {
    return [c("M6 5h12a1 1 0 0 1 1 1v8a1 1 0 0 1-1 1h-3v3.5H9V15H6a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1zM9 9v2M12 9v2M15 9v2")]
}
function bluetooth(encendido) {
    const r = [c("M7 7.5l10 9-5 4.5V3l5 4.5-10 9")]
    if (!encendido) r.push(c(RAYA))
    return r
}
function avion() {
    return [c("M12 3c.8 0 1.4.8 1.4 1.8V9l6.6 3.8v1.8l-6.6-2v4l2 1.6v1.6L12 19l-3.4.8v-1.6l2-1.6v-4l-6.6 2v-1.8L10.6 9V4.8C10.6 3.8 11.2 3 12 3z")]
}
function calida() {
    return [c("M4 17.5h16M7.5 17.5a4.5 4.5 0 0 1 9 0M12 8v2M6.3 10.6l1.4 1.4M17.7 10.6l-1.4 1.4M7 21h10")]
}
function ahorro() {
    return [c("M6 7h10a3 3 0 0 1 3 3v4a3 3 0 0 1-3 3H6a3 3 0 0 1-3-3v-4a3 3 0 0 1 3-3zM21.5 10.5v3"),
            c("M8 14.6c.3-3 2.4-4.8 6.4-4.8-.2 3.6-2.4 5.3-5.6 5.3M8.6 14.3l3.2-2.4")]
}
function microfono(encendido) {
    const r = [c("M12 3a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0V6a3 3 0 0 1 3-3zM5.5 11a6.5 6.5 0 0 0 13 0M12 17.5V21M9 21h6")]
    if (!encendido) r.push(c(RAYA))
    return r
}
// Sonido: las ondas muestran el nivel (0 = silencio, con una x)
function sonido(v) {
    const r = [c("M4 9.5h3.5L12 5.5v13l-4.5-4H4z")]
    if (v <= 0)
        return r.concat([c("M15.5 9.5l5 5M20.5 9.5l-5 5")])
    const ondas = [["M15.4 9.8a3.2 3.2 0 0 1 0 4.4", 1], ["M17.9 7.6a6.4 6.4 0 0 1 0 8.8", 34], ["M20.3 5.4a9.6 9.6 0 0 1 0 13.2", 67]]
    return r.concat(ondas.map(o => v >= o[1] ? c(o[0]) : tenue(o[0])))
}
function brillo() {
    return [c("M12 6.5a5.5 5.5 0 1 1 0 11 5.5 5.5 0 0 1 0-11zM12 2.5v1M12 20.5v1M2.5 12h1M20.5 12h1M5.3 5.3l.7.7M18 18l.7.7M18.7 5.3l-.7.7M6 18l-.7.7"),
            lleno("M12 6.5a5.5 5.5 0 0 0 0 11z")]
}
function bateria(nivel, cargando) {
    const w = (10.8 * Math.max(0, Math.min(100, nivel)) / 100).toFixed(1)
    const r = [c("M6 7h10a3 3 0 0 1 3 3v4a3 3 0 0 1-3 3H6a3 3 0 0 1-3-3v-4a3 3 0 0 1 3-3zM21.5 10.5v3"),
               lleno("M5.6 9.6h" + w + "v4.8h-" + w + "z")]
    if (cargando) r.push(c("M15 9.2l-1.8 2.8h2.6l-1.8 2.8"))
    return r
}
// Enchufe: equipo sin batería (dibujado por dev)
function enchufe() {
    return [c("M9 3v5M15 3v5M7 8h10v3a5 5 0 0 1-10 0zM12 16v5")]
}
function engrane() {
    return [c("M4 7h9M17 7h3M4 17h3M11 17h9M17 7a2 2 0 1 1-4 0 2 2 0 0 1 4 0zM11 17a2 2 0 1 1-4 0 2 2 0 0 1 4 0z")]
}
function apagar() { return [c("M12 3v8M7.1 6.4a7 7 0 1 0 9.8 0")] }
function reiniciar() { return [c("M20 12a8 8 0 1 1-2.3-5.7M20 4v4h-4")] }
function suspender() { return [c("M3 10.5c2.5 3 5.5 4.5 9 4.5s6.5-1.5 9-4.5M6 14.6l-1.5 2M12 15.5V18M18 14.6l1.5 2")] }
function bloquear() { return [c("M7.5 11V8a4.5 4.5 0 0 1 9 0v3M6 11h12a1 1 0 0 1 1 1v7a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1v-7a1 1 0 0 1 1-1zM12 14.5v2")] }
function sesion() { return [c("M14 4H7a1 1 0 0 0-1 1v14a1 1 0 0 0 1 1h7M11 12h9M17 9l3 3-3 3")] }
function abajo() { return [c("M7 10l5 5 5-5")] }
function marca() { return [c("M5 12.5l4.5 4.5L19 7.5")] }
