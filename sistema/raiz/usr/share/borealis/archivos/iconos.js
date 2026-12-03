// Borealis OS · Archivos · iconos de línea (viewBox 24) del prototipo de Archivos
.pragma library

var atras = "M15 6l-6 6 6 6"
var adelante = "M9 6l6 6-6 6"
var buscar = "M11 4a7 7 0 1 1 0 14 7 7 0 0 1 0-14zM16.5 16.5L20 20"
var cuadricula = "M5 5h5v5H5zM14 5h5v5h-5zM5 14h5v5H5zM14 14h5v5h-5z"
var lista = "M8.5 6.5H20M8.5 12H20M8.5 17.5H20M4.5 6.5h.01M4.5 12h.01M4.5 17.5h.01"
var columnas = "M5 5h4v14H5zM10.5 5h4v14h-4zM16 5h3.5v14H16z"
var carpeta = "M3.5 7.5a2 2 0 0 1 2-2h3.6l2 2.3h7.4a2 2 0 0 1 2 2v7.7a2 2 0 0 1-2 2h-13a2 2 0 0 1-2-2z"
var papelera = "M5 7h14M9.5 7V5a1 1 0 0 1 1-1h3a1 1 0 0 1 1 1v2M6.5 7l.8 11.5a1.5 1.5 0 0 0 1.5 1.5h6.4a1.5 1.5 0 0 0 1.5-1.5L17.5 7M10 11v5M14 11v5"
var marca = "M5 12.5l4.5 4.5L19 7.5"

// Panel izquierdo (por nombre de icono del sistema)
var lugares = {
    "user-home": "M4 11l8-6.5 8 6.5v8a1.5 1.5 0 0 1-1.5 1.5h-13A1.5 1.5 0 0 1 4 19zM9.5 20.5V14h5v6.5",
    "folder-documents": "M7 3.5h7l4 4V19a1.5 1.5 0 0 1-1.5 1.5h-9.5A1.5 1.5 0 0 1 5.5 19V5A1.5 1.5 0 0 1 7 3.5zM14 3.5v4h4M8.5 12h7M8.5 15.5h5",
    "folder-download": "M12 4v11M7 10.5l5 5 5-5M5 19.5h14",
    "folder-pictures": "M5.5 4.5h13a2 2 0 0 1 2 2v11a2 2 0 0 1-2 2h-13a2 2 0 0 1-2-2v-11a2 2 0 0 1 2-2zM3.5 16l4.5-4.5 4 4 3-3 5.5 5M15.5 9a1 1 0 1 1 0 .01",
    "folder-music": "M9 17.5V6l10-2v11.5M9 17.5a2.5 2.5 0 1 1-5 0 2.5 2.5 0 0 1 5 0zM19 15.5a2.5 2.5 0 1 1-5 0 2.5 2.5 0 0 1 5 0z",
    "folder-videos": "M5 5.5h14a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-9a2 2 0 0 1 2-2zM10 9l5 3-5 3z",
    "folder-desktop": "M5 5h14a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2zM9 20.5h6M12 17v3.5",
    "computer": "M5.5 4.5h13a1.5 1.5 0 0 1 1.5 1.5v12a1.5 1.5 0 0 1-1.5 1.5h-13A1.5 1.5 0 0 1 4 18V6a1.5 1.5 0 0 1 1.5-1.5zM4 14.5h16M16.5 17h.01",
    "drive-removable-media-usb": "M9 9.5V4h6v5.5M7.5 9.5h9v6a4 4 0 0 1-4 4h-1a4 4 0 0 1-4-4zM11 6.5v0M13 6.5v0",
    "user-trash": "M5 7h14M9.5 7V5a1 1 0 0 1 1-1h3a1 1 0 0 1 1 1v2M6.5 7l.8 11.5a1.5 1.5 0 0 0 1.5 1.5h6.4a1.5 1.5 0 0 0 1.5-1.5L17.5 7M10 11v5M14 11v5"
}

var carpetaNueva = "M3.5 7.5a2 2 0 0 1 2-2h3.6l2 2.3h7.4a2 2 0 0 1 2 2v7.7a2 2 0 0 1-2 2h-13a2 2 0 0 1-2-2zM12 11v5M9.5 13.5h5"
var detalles = "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 11v5.5M12 7.5h.01"
