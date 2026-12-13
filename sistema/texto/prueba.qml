// Prueba de construcción: el módulo carga, da los grosores de Regular (400 / 600 / 700) y la mezcla Borealis.
// Corre sin parte gráfica (qml --apptype core): los colores se comparan como texto.
import QtQml
import Borealis.Texto

QtObject {
    property Timer salir: Timer {
        interval: 0
        running: true
        onTriggered: {
            let bien = false
            try {
                bien = Grosor.contenido === 400 && Grosor.boton === 600 && Grosor.titulo === 700
                       && Tema.mezcla === "Borealis" && Tema.multicolor && Tema.mezclas.length === 5
                       && String(Tema.base) === "#b79cfe"
                console.warn("Borealis.Texto:", Grosor.nivel, Grosor.contenido, Grosor.boton, Grosor.titulo,
                             Tema.mezcla, String(Tema.base), bien ? "bien" : "MAL")
            } catch (e) {
                console.warn("Borealis.Texto: error", e)
            }
            Qt.exit(bien ? 0 : 1)       // siempre sale (si no, la construcción se queda esperando)
        }
    }
}
