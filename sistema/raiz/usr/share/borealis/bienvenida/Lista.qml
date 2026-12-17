// Lista flotante (paso 2: ciudades, idiomas y teclados): radio 22, #2a2430, borde blanco 14 %,
// filas de 40. El elegido lleva un check Lily. Con "conBuscador", un campo arriba filtra la lista.
// Flechas para moverse, "Enter" elige, "Esc" cierra.
import QtQuick
import QtQuick.Effects
import "trazos.js" as Trazos

Item {
    id: lista
    property var opciones: []            // [{ valor, texto, chico }]
    property var elegido: null           // null: sin checks (sugerencias de ciudad)
    property bool conBuscador: false
    property string vacio: ""
    property int resaltado: -1
    property real maximo: 230
    property string filtro: ""
    signal elegir(var valor)
    signal cerrar()
    visible: false
    z: 30

    readonly property var filtradas: {
        if (!conBuscador || filtro.trim() === "")
            return opciones
        const f = filtro.trim().toLowerCase()
        return opciones.filter(o => o.texto.toLowerCase().indexOf(f) >= 0)
    }

    function abrir() {
        resaltado = -1
        filtro = ""
        const arriba = lista.mapToItem(ventana, 0, 0).y
        maximo = Math.max(120, Math.min(230, 596 - arriba))
        visible = true
        if (conBuscador) {
            buscador.texto = ""
            buscador.enfocar()
        }
        for (let i = 0; i < filtradas.length; i++) {
            if (elegido !== null && filtradas[i].valor === elegido) {
                resaltado = i
                vista.positionViewAtIndex(i, ListView.Center)
            }
        }
    }
    function abajo() { if (resaltado < filtradas.length - 1) { resaltado++; vista.positionViewAtIndex(resaltado, ListView.Contain) } }
    function arriba() { if (resaltado > 0) { resaltado--; vista.positionViewAtIndex(resaltado, ListView.Contain) } }
    function elegirResaltado() {
        if (resaltado >= 0 && resaltado < filtradas.length) {
            elegir(filtradas[resaltado].valor)
            return true
        }
        return false
    }

    width: 380
    height: caja.height

    Rectangle {
        id: caja
        width: parent.width
        height: Math.min(lista.maximo, contenido.height + 16)
        radius: 22
        color: "#2a2430"
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.14)
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.55)
            shadowBlur: 1
            blurMax: 40
            shadowVerticalOffset: 18
        }
        Column {
            id: contenido
            x: 8
            y: 8
            width: parent.width - 16
            spacing: 6
            Campo {
                id: buscador
                visible: lista.conBuscador
                width: parent.width
                height: 40
                tamano: 15
                marcador: bv.textos.buscar
                onEscrito: { lista.filtro = texto; lista.resaltado = lista.filtradas.length ? 0 : -1 }
                atrapaEnter: true
                atrapaEsc: true
                onTeclaAbajo: lista.abajo()
                onTeclaArriba: lista.arriba()
                onAceptado: lista.elegirResaltado()
                onTeclaEsc: lista.cerrar()
            }
            Text {
                visible: lista.filtradas.length === 0
                leftPadding: 14
                topPadding: 10
                bottomPadding: 10
                text: lista.vacio
                font.family: "Montserrat"
                font.pixelSize: bv.tam(14)
                font.weight: bv.pesoContenido
                color: Qt.rgba(1, 1, 1, 0.6)
            }
            ListView {
                id: vista
                width: parent.width
                height: Math.min(contentHeight, lista.maximo - 16 - (lista.conBuscador ? 46 : 0))
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: lista.filtradas
                delegate: Rectangle {
                    id: fila
                    required property var modelData
                    required property int index
                    readonly property bool esElegido: lista.elegido !== null && modelData.valor === lista.elegido
                    width: vista.width
                    height: 40
                    radius: 20
                    color: zona.containsMouse || index === lista.resaltado ? "#3c3448" : "transparent"
                    Row {
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10
                        Item {
                            visible: lista.elegido !== null
                            width: 16
                            height: 16
                            anchors.verticalCenter: parent.verticalCenter
                            Linea { visible: fila.esElegido; trazo: Trazos.check; color: "#B79CFE"; lado: 16; grosor: 2.6 }
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: fila.modelData.texto
                            font.family: "Montserrat"
                            font.pixelSize: bv.tam(15)
                            font.weight: bv.pesoBoton
                            color: "white"
                        }
                    }
                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !!fila.modelData.chico
                        text: fila.modelData.chico || ""
                        font.family: "Montserrat"
                        font.pixelSize: bv.tam(12)
                        font.weight: bv.pesoContenido
                        color: Qt.rgba(1, 1, 1, 0.55)
                    }
                    MouseArea {
                        id: zona
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: lista.elegir(fila.modelData.valor)
                    }
                }
            }
        }
    }
}
