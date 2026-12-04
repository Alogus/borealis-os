// Prueba de construcción: el módulo carga y da los grosores de Regular (400 / 600 / 700)
import QtQml
import Borealis.Texto

QtObject {
    Component.onCompleted: {
        const bien = Grosor.contenido === 400 && Grosor.boton === 600 && Grosor.titulo === 700
        console.log("Borealis.Texto:", Grosor.nivel, Grosor.contenido, Grosor.boton, Grosor.titulo, bien ? "bien" : "MAL")
        Qt.exit(bien ? 0 : 1)
    }
}
