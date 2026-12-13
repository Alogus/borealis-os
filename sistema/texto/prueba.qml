// Prueba de construcción: el módulo carga, da los grosores de Regular (400 / 600 / 700) y la mezcla Borealis
import QtQml
import Borealis.Texto

QtObject {
    Component.onCompleted: console.warn("prueba: cargó el archivo")
    // Sale cuando el bucle ya está andando (Qt.exit antes de que empiece no hace nada)
    property Timer salir: Timer {
        interval: 0
        running: true
        onTriggered: {
            const bien = Grosor.contenido === 400 && Grosor.boton === 600 && Grosor.titulo === 700
                         && Tema.mezcla === "Borealis" && Tema.multicolor && Tema.mezclas.length === 5
                         && Qt.colorEqual(Tema.base, "#b79cfe")
            console.warn("Borealis.Texto:", Grosor.nivel, Grosor.contenido, Grosor.boton, Grosor.titulo, Tema.mezcla, Tema.base, bien ? "bien" : "MAL")
            Qt.exit(bien ? 0 : 1)
        }
    }
}
