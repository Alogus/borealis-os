// Paso 1 › Accesibilidad (§ 3 › 1): subpanel que crece desde el botón, dentro de la ventana.
// Texto grande · 🆕 Texto en negrita · Alto contraste · Lector de pantalla · Reducir movimiento ·
// Teclado en pantalla. Se aplican al instante a la Bienvenida (en el ensayo, solo a ella).
// "Teclado en pantalla" encendido = Siempre; apagado = Automático.
import QtQuick

Rectangle {
    id: panel
    radius: 28
    color: "#1c1920"
    visible: escala.xScale > 0.31 && opacity > 0
    opacity: bv.accesibilidad ? 1 : 0
    transform: Scale {
        id: escala
        origin.x: panel.width * 0.08
        origin.y: panel.height * 0.92
        xScale: bv.accesibilidad ? 1 : 0.3
        yScale: xScale
        Behavior on xScale { NumberAnimation { duration: bv.ms(320); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
    }
    Behavior on opacity { NumberAnimation { duration: bv.ms(320); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
    onVisibleChanged: if (visible && bv.accesibilidad) filas.itemAt(0).forceActiveFocus()

    readonly property var opciones: [
        ["grande", "Texto grande"],
        ["negrita", "Texto en negrita"],
        ["contraste", "Alto contraste"],
        ["lector", "Lector de pantalla"],
        ["reducir", "Reducir movimiento"],
        ["tecladoPantalla", "Teclado en pantalla"]
    ]

    // Un clic fuera de las filas no debe llegar a la pantalla de atrás
    MouseArea { anchors.fill: parent }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 30
        spacing: 0
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 10
            text: "Accesibilidad"
            font.family: "Gloock"
            font.pixelSize: bv.tam(40)
            color: "white"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 10
            bottomPadding: 16
            text: "Se aplican al instante y se guardan para ti."
            font.family: "Montserrat"
            font.pixelSize: bv.tam(19)
            font.weight: bv.pesoContenido
            color: bv.blanco(0.78)
        }
        Repeater {
            id: filas
            model: panel.opciones
            Rectangle {
                id: fila
                required property var modelData
                required property int index
                readonly property bool encendido: bv[modelData[0]]
                function cambiar() { bv[modelData[0]] = !bv[modelData[0]] }
                anchors.horizontalCenter: parent.horizontalCenter
                width: 520
                height: 48
                radius: 24
                color: zona.containsMouse ? "#26212b" : "transparent"
                activeFocusOnTab: true
                Accessible.role: Accessible.CheckBox
                Accessible.name: modelData[1]
                Accessible.checked: encendido
                Keys.onReturnPressed: cambiar()
                Keys.onEnterPressed: cambiar()
                Keys.onSpacePressed: cambiar()
                Keys.onDownPressed: if (index < panel.opciones.length - 1) filas.itemAt(index + 1).forceActiveFocus()
                Keys.onUpPressed: if (index > 0) filas.itemAt(index - 1).forceActiveFocus()
                Text {
                    x: 20
                    anchors.verticalCenter: parent.verticalCenter
                    text: fila.modelData[1]
                    font.family: "Montserrat"
                    font.pixelSize: bv.tam(16)
                    font.weight: bv.pesoBoton
                    color: "white"
                }
                Interruptor {
                    anchors.right: parent.right
                    anchors.rightMargin: 20
                    anchors.verticalCenter: parent.verticalCenter
                    encendido: fila.encendido
                }
                Aro { visible: fila.activeFocus && bv.teclado; radio: 24 }
                MouseArea {
                    id: zona
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: fila.cambiar()
                }
            }
        }
    }
    Boton {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 30
        principal: true
        texto: "Listo"
        onActivar: {
            bv.accesibilidad = false
            bv.enfocarPagina()
        }
    }
}
