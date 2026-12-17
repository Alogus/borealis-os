// Campo de texto: píldora de 48 en blanco 12 %, texto 16/600; aro al escribir. Con "conOjo", la clave
// se puede mostrar u ocultar.
import QtQuick
import "trazos.js" as Trazos

Rectangle {
    id: campo
    property alias texto: entrada.text
    property alias entrada: entrada
    property string marcador: ""
    property bool clave: false
    property bool conOjo: false
    property bool mostrar: false
    property bool soloNumeros: false
    property int maximo: 32767
    property int tamano: 16
    property int alineacion: TextInput.AlignLeft
    property real espaciado: 0
    property bool atrapaEnter: false         // "Enter" se queda aquí (no pasa al botón principal)
    property bool atrapaEsc: false
    signal escrito()
    signal aceptado()
    signal teclaAbajo()
    signal teclaArriba()
    signal teclaEsc()
    signal enfocado()
    height: 48
    radius: height / 2
    color: Qt.rgba(1, 1, 1, 0.12)
    function enfocar() { entrada.forceActiveFocus() }
    TextInput {
        id: entrada
        anchors.fill: parent
        anchors.leftMargin: 20
        anchors.rightMargin: campo.conOjo ? 48 : 20
        verticalAlignment: TextInput.AlignVCenter
        horizontalAlignment: campo.alineacion
        font.family: "Montserrat"
        font.pixelSize: bv.tam(campo.tamano)
        font.weight: bv.pesoBoton
        font.letterSpacing: campo.espaciado
        color: "white"
        selectionColor: "#7a6aa8"
        clip: true
        activeFocusOnTab: true
        maximumLength: campo.maximo
        echoMode: campo.clave && !campo.mostrar ? TextInput.Password : TextInput.Normal
        passwordCharacter: "•"
        validator: campo.soloNumeros ? soloNumeros : null
        inputMethodHints: campo.soloNumeros ? Qt.ImhDigitsOnly : Qt.ImhNone
        onTextEdited: campo.escrito()
        onActiveFocusChanged: if (activeFocus) campo.enfocado()
        Keys.onDownPressed: campo.teclaAbajo()
        Keys.onUpPressed: campo.teclaArriba()
        Keys.onReturnPressed: (e) => { e.accepted = campo.atrapaEnter; if (campo.atrapaEnter) campo.aceptado() }
        Keys.onEnterPressed: (e) => { e.accepted = campo.atrapaEnter; if (campo.atrapaEnter) campo.aceptado() }
        Keys.onEscapePressed: (e) => { e.accepted = campo.atrapaEsc; if (campo.atrapaEsc) campo.teclaEsc() }
        onAccepted: if (!campo.atrapaEnter) campo.aceptado()
        Accessible.name: campo.marcador
        RegularExpressionValidator { id: soloNumeros; regularExpression: /[0-9]*/ }
        Text {
            anchors.fill: parent
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: campo.alineacion
            visible: entrada.text.length === 0
            text: campo.marcador
            font: entrada.font
            color: Qt.rgba(1, 1, 1, 0.45)
        }
    }
    Rectangle {
        visible: campo.conOjo
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 32
        height: 32
        radius: 16
        color: ojoZona.containsMouse ? Qt.rgba(1, 1, 1, 0.1) : "transparent"
        Linea { anchors.centerIn: parent; trazo: Trazos.ojo; lado: 18; opacity: campo.mostrar ? 1 : 0.75 }
        Accessible.role: Accessible.Button
        Accessible.name: campo.mostrar ? "Ocultar" : "Mostrar"
        MouseArea {
            id: ojoZona
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: campo.mostrar = !campo.mostrar
        }
    }
    Aro { visible: entrada.activeFocus; radio: campo.radius }
}
