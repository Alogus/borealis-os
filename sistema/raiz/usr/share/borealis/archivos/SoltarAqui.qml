// Donde se puede soltar algo (una carpeta de la vista o una fila del lateral). Entrega 3 § 7:
// la carpeta se resalta con el tinte del énfasis tras 600 ms encima y, si se espera 1 s más, se abre.
// Avisa dónde va el cursor (en coordenadas de la ventana) para la píldora "Copiar"/"Mover".
import QtQuick

DropArea {
    id: zona
    property string ruta: ""
    property bool abreSola: true             // tras 1,6 s encima se abre
    property bool encima: false
    property bool propia: false              // se está arrastrando a sí misma: no recibe
    property var urlsAhora: []
    readonly property bool resaltada: encima && !esperar.running
    signal soltaron(var urls)
    signal abrir()
    signal sobre(var urls, real x, real y)
    signal fuera()

    function rutaDe(u) {
        return u.startsWith("file://") ? decodeURIComponent(u.slice(7)) : ""
    }
    function salir() {
        encima = false
        esperar.stop()
        abrirTras.stop()
        fuera()
    }
    Timer { id: esperar; interval: 600; onTriggered: if (zona.abreSola) abrirTras.restart() }
    Timer {
        id: abrirTras
        interval: 1000
        onTriggered: {
            zona.salir()
            zona.abrir()
        }
    }
    onEntered: (d) => {
        urlsAhora = d.urls.map(u => String(u))
        propia = urlsAhora.some(u => rutaDe(u) === zona.ruta)
        if (propia) {
            d.accepted = false
            return
        }
        encima = true
        esperar.restart()
        const p = mapToItem(null, d.x, d.y)
        sobre(urlsAhora, p.x, p.y)
    }
    onPositionChanged: (d) => {
        if (!encima)
            return
        const p = mapToItem(null, d.x, d.y)
        sobre(urlsAhora, p.x, p.y)
    }
    onExited: salir()
    onDropped: (d) => {
        const urls = d.urls.map(u => String(u))
        salir()
        if (!propia)
            soltaron(urls)
        d.accept(Qt.CopyAction)
    }
}
