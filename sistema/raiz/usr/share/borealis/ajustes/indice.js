// Borealis OS · Ajustes: lo que encuentra "Busca un ajuste" (ficha § 3, Búsqueda).
// Cada fila: nombre, ruta, tarjeta y el título de la fila en el panel (para llevarla a la vista).
// Se suman las filas de cada panel con su entrega.
.pragma library
var filas = [
    { nombre: "Mi perfil", ruta: "Tu nombre, tu avatar y cómo entras", seccion: "perfil", fila: "" },
    { nombre: "Wi-Fi", ruta: "Conexiones › Wi-Fi", seccion: "conexiones", fila: "Wi-Fi", claves: "wifi red internet inalambrica" },
    { nombre: "Bluetooth", ruta: "Conexiones › Bluetooth", seccion: "conexiones", fila: "Bluetooth", claves: "audifonos parlante" },
    { nombre: "Agregar un dispositivo", ruta: "Conexiones › Bluetooth", seccion: "conexiones", fila: "Agregar un dispositivo", claves: "emparejar bluetooth" },
    { nombre: "Cable", ruta: "Conexiones › Red", seccion: "conexiones", fila: "Cable", claves: "ethernet red" },
    { nombre: "VPN", ruta: "Conexiones › Red", seccion: "conexiones", fila: "VPN", claves: "red privada" },
    { nombre: "Brillo", ruta: "Pantalla y sonido › Pantalla", seccion: "pantalla-y-sonido", fila: "Brillo", claves: "luz pantalla" },
    { nombre: "Resolución", ruta: "Pantalla y sonido › Pantalla", seccion: "pantalla-y-sonido", fila: "Resolución", claves: "pantalla pixeles" },
    { nombre: "Escala", ruta: "Pantalla y sonido › Escala", seccion: "pantalla-y-sonido", fila: "Escala", claves: "tamano grande pequeno zoom" },
    { nombre: "Luz cálida", ruta: "Pantalla y sonido › Pantalla", seccion: "pantalla-y-sonido", fila: "Luz cálida", claves: "noche nocturna calida" },
    { nombre: "Varias pantallas", ruta: "Pantalla y sonido › Pantalla", seccion: "pantalla-y-sonido", fila: "Varias pantallas", claves: "monitor extender duplicar" },
    { nombre: "Volumen", ruta: "Pantalla y sonido › Sonido", seccion: "pantalla-y-sonido", fila: "Volumen", claves: "sonido audio" },
    { nombre: "Salida de sonido", ruta: "Pantalla y sonido › Sonido", seccion: "pantalla-y-sonido", fila: "Salida", claves: "parlantes audifonos" },
    { nombre: "Micrófono", ruta: "Pantalla y sonido › Sonido", seccion: "pantalla-y-sonido", fila: "Entrada (micrófono)", claves: "entrada microfono" },
    { nombre: "Tamaño de la Barra", ruta: "Escritorio y Barra › Barra", seccion: "escritorio-y-barra", fila: "Tamaño", claves: "barra aura normal compacto pequeno grande alto" },
    { nombre: "Grosor del texto", ruta: "Accesibilidad › Texto", seccion: "accesibilidad", fila: "Grosor del texto", claves: "letra negrita gruesa delgada ligera fuente" },
    { nombre: "Fondo del escritorio", ruta: "Apariencia › Fondos", seccion: "apariencia", fila: "Fondo del escritorio", claves: "fondo pantalla imagen wallpaper escritorio aurora luces estela horizonte" },
    { nombre: "Repetir la bienvenida", ruta: "Sistema › Borealis", seccion: "sistema", fila: "Repetir la bienvenida", claves: "bienvenida inicio recorrido tutorial conoce" },
    { nombre: "Color de énfasis", ruta: "Apariencia › Color", seccion: "apariencia", fila: "Color de énfasis", claves: "color acento mezcla borealis venus mars neptune uranus carpetas" }
];
function sinTildes(t) {
    return String(t).normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase();
}
function buscar(texto, tarjetas) {
    var q = sinTildes(texto).trim();
    if (!q)
        return [];
    var todas = filas.slice();
    for (var i = 0; i < tarjetas.length; i++)
        todas.push({ nombre: tarjetas[i].titulo, ruta: tarjetas[i].sub, seccion: tarjetas[i].id, fila: "" });
    var l = todas.filter(function (f) {
        return sinTildes(f.nombre).indexOf(q) >= 0 || sinTildes(f.ruta).indexOf(q) >= 0 || sinTildes(f.claves || "").indexOf(q) >= 0;
    });
    l.sort(function (a, b) {
        return (sinTildes(b.nombre).indexOf(q) === 0) - (sinTildes(a.nombre).indexOf(q) === 0);
    });
    return l.slice(0, 6);
}
