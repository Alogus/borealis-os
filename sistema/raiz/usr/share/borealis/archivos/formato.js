// Borealis OS · Archivos · cómo se escriben tamaños, fechas y números
.pragma library

var meses = ["Ene", "Feb", "Mar", "Abr", "May", "Jun", "Jul", "Ago", "Sep", "Oct", "Nov", "Dic"]

// 12.400
function numero(n) {
    return String(Math.round(n)).replace(/\B(?=(\d{3})+(?!\d))/g, ".")
}

// 2 KB · 1,2 MB · 4,5 GB (con coma)
function tamano(b) {
    if (b < 0)
        return ""
    if (b < 1000)
        return b + " B"
    const u = ["KB", "MB", "GB", "TB"]
    let v = b / 1000
    let i = 0
    while (v >= 1000 && i < u.length - 1) {
        v /= 1000
        i++
    }
    const t = v >= 100 || i === 0 ? String(Math.round(v)) : v.toFixed(1).replace(".", ",").replace(",0", "")
    return t + " " + u[i]
}

// Hoy · Ayer · 10 Nov · 10 Nov 2024
function fecha(ms) {
    if (!ms)
        return ""
    const d = new Date(ms)
    const hoy = new Date()
    const inicioHoy = new Date(hoy.getFullYear(), hoy.getMonth(), hoy.getDate()).getTime()
    if (ms >= inicioHoy)
        return "Hoy"
    if (ms >= inicioHoy - 86400000)
        return "Ayer"
    const base = d.getDate() + " " + meses[d.getMonth()]
    return d.getFullYear() === hoy.getFullYear() ? base : base + " " + d.getFullYear()
}

function gb(b) {
    return (b / 1e9).toFixed(b >= 1e11 ? 0 : 1).replace(".", ",").replace(",0", "") + " GB"
}

// Nombre de un disco según su formato (entrega 3 § 4.3): cuántos caracteres admite, cuáles no,
// si se guarda en mayúsculas (FAT32) y si las tildes podrían verse mal en otros equipos
function reglasDisco(formato) {
    const f = String(formato || "").toLowerCase()
    if (f === "vfat" || f === "msdos" || f === "fat" || f === "fat32")
        return { limite: 11, prohibidos: "*?/\\|:\"<>.+,;=[]", mayusculas: true, tildes: true, nombre: "FAT32" }
    if (f === "exfat")
        return { limite: 15, prohibidos: "*?/\\|:\"<>.", mayusculas: false, tildes: true, nombre: "exFAT" }
    if (f === "ntfs" || f === "ntfs3" || f === "fuseblk")
        return { limite: 32, prohibidos: "*?/\\|:\"<>", mayusculas: false, tildes: false, nombre: "NTFS" }
    if (f === "ext2" || f === "ext3" || f === "ext4")
        return { limite: 16, prohibidos: "/", mayusculas: false, tildes: false, nombre: "ext4" }
    if (f === "xfs")
        return { limite: 12, prohibidos: "/", mayusculas: false, tildes: false, nombre: "XFS" }
    return { limite: 32, prohibidos: "/", mayusculas: false, tildes: false, nombre: "" }   // btrfs y los demás (32 por diseño)
}
