// Prueba de construcción: el módulo carga y da los grosores de Regular (400 / 600 / 700)
import QtQml
import Borealis.Texto

QtObject {
    Component.onCompleted: {
        const bien = Grosor.contenido === 400 && Grosor.boton === 600 && Grosor.titulo === 700
                     && Tema.mezcla === "Borealis" && Tema.multicolor && Tema.mezclas.length === 5
                     && Qt.colorEqual(Tema.base, "#b79cfe")
        console.log("Borealis.Texto:", Grosor.nivel, Grosor.contenido, Grosor.boton, Grosor.titulo, Tema.mezcla, Tema.base, bien ? "bien" : "MAL")
        Qt.exit(bien ? 0 : 1)
    }
}
