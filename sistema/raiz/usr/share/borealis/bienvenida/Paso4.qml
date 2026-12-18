// 4 · Conéctate a internet (§ 3 › 4). Filas de 560 (radio 16): icono Lily, nombre, candado si tiene
// clave, "Abierta" en Melon si no; la conectada: "✓ Conectada". Red con clave: la fila crece con
// "Contraseña de la red" y "Conectar". Bajo el pie: "Seguir sin conexión".
// En el ensayo las redes son de muestra y "Conectar" no conecta de verdad (con menos de 8 letras
// muestra el error). Fuera del ensayo: las redes de verdad (las 4 con mejor señal) y, si hay cable,
// la fila "Conectado por cable" ya conectada.
import QtQuick
import "trazos.js" as Trazos

Pagina {
    id: paso
    paso: 4
    titulo: "Conéctate a internet"
    subtitulo: "Para traer el clima y las actualizaciones. También puedes seguir sin conexión."
    arriba: 6
    entre: 6
    cabeza: Component { Ilustracion { tipo: "wifi" } }
    property string abierta: ""
    property string aviso: ""
    readonly property var muestra: [["Casa", true], ["Vecinos_5G", true], ["Café Aurora", false]]
    property var reales: []
    property bool cable: false
    property bool buscando: !sistema.ensayo
    readonly property string nombreCable: "Conectado por cable"
    readonly property var redes: sistema.ensayo ? muestra
                                 : (cable ? [[nombreCable, false]] : []).concat(reales.slice(0, cable ? 3 : 4))
    Component.onCompleted: if (!sistema.ensayo) sistema.buscarRedes()
    // Mientras no aparezca ninguna, se vuelve a buscar cada 8 s
    Timer {
        interval: 8000
        repeat: true
        running: !sistema.ensayo && paso.reales.length === 0 && !paso.cable
        onTriggered: sistema.buscarRedes()
    }
    Connections {
        target: sistema
        function onRedesListas(lista, hayCable) {
            paso.buscando = false
            paso.reales = lista.map(r => [r.nombre, r.clave])
            paso.cable = hayCable
            if (bv.red === "") {
                if (hayCable)
                    bv.red = paso.nombreCable
                else
                    for (const r of lista)
                        if (r.conectada)
                            bv.red = r.nombre
            }
        }
    }
    debajo: bv.red === "" ? enlaceSinConexion : null
    Component {
        id: enlaceSinConexion
        Enlace {
            texto: "Seguir sin conexión"
            onActivar: bv.ir("p5")
        }
    }
    function validar() {
        if (bv.red === "") {
            aviso = "Elige una red o sigue sin conexión."
            return false
        }
        return true
    }

    Column {
        anchors.centerIn: parent
        spacing: 8
        Repeater {
            id: filas
            model: paso.redes
            Rectangle {
                id: fila
                required property var modelData
                required property int index
                readonly property bool conectada: bv.red === modelData[0]
                readonly property bool abierta: paso.abierta === modelData[0]
                property string error: ""
                property bool conectando: false
                width: 560
                height: abierta ? 52 + 60 + (error ? 22 : 0) : 52
                radius: 16
                color: Qt.rgba(1, 1, 1, zona.containsMouse && !abierta ? 0.1 : 0.07)
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: modelData[0] + (conectada ? ", conectada" : (modelData[1] ? ", con contraseña" : ", abierta"))
                Behavior on height { NumberAnimation { duration: bv.ms(220); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
                function tocar() {
                    if (conectada)
                        return
                    paso.aviso = ""
                    if (modelData[1]) {
                        paso.abierta = abierta ? "" : modelData[0]
                        if (paso.abierta)
                            Qt.callLater(() => campoClave.enfocar())
                    } else if (sistema.ensayo) {
                        bv.red = modelData[0]
                        paso.abierta = ""
                    } else {
                        // Abierta: se conecta de una
                        paso.abierta = ""
                        conectando = true
                        sistema.conectarRed(modelData[0], "")
                    }
                }
                Connections {
                    target: sistema
                    function onRedConectada(nombre, bien) {
                        if (nombre !== fila.modelData[0] || !fila.conectando)
                            return
                        fila.conectando = false
                        if (bien) {
                            fila.error = ""
                            bv.red = nombre
                            paso.abierta = ""
                            fila.forceActiveFocus()
                        } else {
                            fila.error = "No pudimos conectar. Revisa la contraseña e inténtalo de nuevo."
                            if (fila.modelData[1])
                                paso.abierta = nombre
                            else
                                paso.aviso = "No pudimos conectar a " + nombre + "."
                        }
                    }
                }
                function conectar() {
                    if (fila.conectando)
                        return
                    if (!sistema.ensayo) {
                        if (campoClave.texto.length === 0)
                            return
                        error = ""
                        conectando = true
                        sistema.conectarRed(modelData[0], campoClave.texto)
                        return
                    }
                    if (campoClave.texto.length < 8) {
                        error = "No pudimos conectar. Revisa la contraseña e inténtalo de nuevo."
                        return
                    }
                    error = ""
                    conectando = true
                    espera.start()
                }
                Timer {
                    id: espera
                    interval: 900
                    onTriggered: {
                        fila.conectando = false
                        bv.red = fila.modelData[0]
                        paso.abierta = ""
                        filas.itemAt(fila.index).forceActiveFocus()
                    }
                }
                Keys.onReturnPressed: (e) => { if (!conectada) tocar(); else e.accepted = false }
                Keys.onEnterPressed: (e) => { if (!conectada) tocar(); else e.accepted = false }
                Keys.onSpacePressed: tocar()
                Keys.onDownPressed: if (index < filas.count - 1) filas.itemAt(index + 1).forceActiveFocus()
                Keys.onUpPressed: if (index > 0) filas.itemAt(index - 1).forceActiveFocus()
                MouseArea {
                    id: zona
                    width: parent.width
                    height: 52
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: fila.tocar()
                }
                Row {
                    x: 18
                    height: 52
                    spacing: 12
                    Linea { anchors.verticalCenter: parent.verticalCenter; trazo: fila.modelData[0] === paso.nombreCable ? Trazos.cable : Trazos.wifi; color: "#B79CFE"; lado: 20 }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: fila.modelData[0]
                        font.family: "Montserrat"
                        font.pixelSize: bv.tam(16)
                        font.weight: bv.pesoBoton
                        color: "white"
                    }
                }
                Item {
                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    y: 0
                    height: 52
                    width: estado.width
                    Row {
                        id: estado
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        Text {
                            visible: fila.conectada || !fila.modelData[1] || fila.conectando
                            anchors.verticalCenter: parent.verticalCenter
                            text: fila.conectada ? "✓ Conectada" : fila.conectando ? "Conectando…" : "Abierta"
                            font.family: "Montserrat"
                            font.pixelSize: bv.tam(13)
                            font.weight: bv.pesoBoton
                            color: fila.conectada ? "#B79CFE" : fila.conectando ? Qt.rgba(1, 1, 1, 0.7) : "#FE9565"
                        }
                        Linea {
                            visible: !fila.conectada && fila.modelData[1] && !fila.conectando
                            anchors.verticalCenter: parent.verticalCenter
                            trazo: Trazos.candado
                            color: Qt.rgba(1, 1, 1, 0.6)
                            lado: 18
                        }
                    }
                }
                // La fila crece: contraseña y "Conectar"
                Row {
                    visible: fila.abierta
                    opacity: fila.height > 100 ? 1 : 0
                    x: 18
                    y: 52
                    spacing: 10
                    Campo {
                        id: campoClave
                        width: 560 - 36 - 10 - conectar.width
                        clave: true
                        conOjo: true
                        marcador: "Contraseña de la red"
                        atrapaEnter: true
                        onAceptado: fila.conectar()
                        onEscrito: fila.error = ""
                    }
                    Boton {
                        id: conectar
                        anchors.verticalCenter: parent.verticalCenter
                        chico: true
                        principal: true
                        texto: fila.conectando ? "Conectando…" : "Conectar"
                        onActivar: fila.conectar()
                    }
                }
                Text {
                    visible: fila.abierta && fila.error !== ""
                    x: 18
                    y: 52 + 56
                    text: fila.error
                    font.family: "Montserrat"
                    font.pixelSize: bv.tam(14)
                    font.weight: bv.pesoBoton
                    color: "#FE9565"
                    Accessible.role: Accessible.AlertMessage
                    Accessible.name: text
                }
                Aro { visible: fila.activeFocus && bv.teclado; radio: 16 }
            }
        }
        Text {
            visible: paso.redes.length === 0
            anchors.horizontalCenter: parent.horizontalCenter
            height: 52
            verticalAlignment: Text.AlignVCenter
            text: paso.buscando ? "Buscando redes…" : "No encontramos redes Wi‑Fi. Puedes seguir sin conexión."
            font.family: "Montserrat"
            font.pixelSize: bv.tam(15)
            font.weight: bv.pesoContenido
            color: bv.blanco(0.7)
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            height: 20
            text: paso.aviso
            font.family: "Montserrat"
            font.pixelSize: bv.tam(14)
            font.weight: bv.pesoBoton
            color: "#FE9565"
        }
    }
}
