// Enlace de texto (bajo el pie: "Seguir sin conexión", "Usar el predeterminado", "Saltar recorrido")
import QtQuick

Rectangle {
    id: enlace
    property string texto: ""
    property color colorTexto: bv.blanco(0.8)
    property int tamano: 14
    signal activar()
    readonly property bool encima: zona.containsMouse
    width: etiqueta.implicitWidth + 28
    height: 32
    radius: 16
    color: encima ? "#26212b" : "transparent"
    activeFocusOnTab: true
    Accessible.role: Accessible.Link
    Accessible.name: texto
    Accessible.onPressAction: activar()
    Keys.onReturnPressed: activar()
    Keys.onEnterPressed: activar()
    Keys.onSpacePressed: activar()
    Text {
        id: etiqueta
        anchors.centerIn: parent
        text: enlace.texto
        font.family: "Montserrat"
        font.pixelSize: bv.tam(enlace.tamano)
        font.weight: bv.pesoBoton
        color: enlace.encima ? "white" : enlace.colorTexto
    }
    Aro { visible: enlace.activeFocus && bv.teclado; radio: 16; aire: 3 }
    MouseArea {
        id: zona
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: enlace.activar()
    }
}
