/*
 * Píldora de controles de la ventana, igual que el marco de Borealis (os-ventanas § 2):
 * alto 32 (Compacto 28), radio completo, blanco 9 %, relleno 0 3; botones 34 × 26 (Compacto 32 × 22).
 * Iconos en reposo blanco 80 %; ratón encima blanco 24 % e icono pleno; presionado 32 %.
 * Cerrar en Nova con icono Night. Cada botón con su etiqueta emergente Borealis debajo.
 * Los iconos se dibujan con líneas y bordes simples: así se ven nítidos a cualquier escala (125 %, 150 %…).
 */
import QtQuick

Rectangle {
    id: controles
    required property var ventana
    property bool compacto: false
    readonly property bool maximizada: ventana.visibility === Window.Maximized
    signal etiqueta(string texto, Item desde)
    signal sinEtiqueta()

    width: fila.width + 6
    height: compacto ? 28 : 32
    radius: height / 2
    color: Qt.rgba(1, 1, 1, 0.09)
    opacity: ventana.active ? 1 : 0.5

    component BotonVentana: Rectangle {
        id: b
        property string tipo: ""
        property string nombre: ""
        readonly property bool cerrar: tipo === "cerrar"
        readonly property bool encendido: zona.containsMouse || zona.pressed
        readonly property color tinta: cerrar && encendido ? "#171519" : Qt.rgba(1, 1, 1, encendido ? 1 : 0.8)
        // Trazo del icono (≈ 2 del prototipo a 15–16 px de icono)
        readonly property real trazo: 1.5
        signal pulsar()
        width: controles.compacto ? 32 : 34
        height: controles.compacto ? 22 : 26
        radius: height / 2
        color: cerrar && encendido ? "#ff6f6f" : (zona.pressed ? Qt.rgba(1, 1, 1, 0.32) : zona.containsMouse ? Qt.rgba(1, 1, 1, 0.24) : "transparent")
        Accessible.role: Accessible.Button
        Accessible.name: nombre

        // Minimizar: una línea de 11
        Rectangle {
            visible: b.tipo === "minimizar"
            anchors.centerIn: parent
            width: 11
            height: b.trazo
            radius: height / 2
            color: b.tinta
            antialiasing: true
        }
        // Maximizar: un cuadrado de 10 con esquinas suaves
        Rectangle {
            visible: b.tipo === "maximizar"
            anchors.centerIn: parent
            width: 10
            height: 10
            radius: 1.5
            color: "transparent"
            border.width: b.trazo
            border.color: b.tinta
            antialiasing: true
        }
        // Restaurar: dos cuadrados encimados
        Item {
            visible: b.tipo === "restaurar"
            anchors.centerIn: parent
            width: 11
            height: 11
            Rectangle {
                x: 3; y: 0; width: 8; height: 8; radius: 1.2
                color: "transparent"; border.width: b.trazo; border.color: b.tinta; antialiasing: true
            }
            Rectangle {
                x: 0; y: 3; width: 8; height: 8; radius: 1.2
                color: b.color.a > 0 ? b.color : "#262229"; border.width: b.trazo; border.color: b.tinta; antialiasing: true
            }
        }
        // Cerrar: dos líneas cruzadas
        Repeater {
            model: b.tipo === "cerrar" ? [45, -45] : []
            delegate: Rectangle {
                required property var modelData
                anchors.centerIn: parent
                width: 12.5
                height: b.trazo
                radius: height / 2
                rotation: modelData
                color: b.tinta
                antialiasing: true
            }
        }

        MouseArea {
            id: zona
            anchors.fill: parent
            hoverEnabled: true
            onContainsMouseChanged: containsMouse ? espera.restart() : (espera.stop(), controles.sinEtiqueta())
            onPressed: { espera.stop(); controles.sinEtiqueta() }
            onClicked: b.pulsar()
        }
        Timer { id: espera; interval: 350; onTriggered: controles.etiqueta(b.nombre, b) }
    }

    Row {
        id: fila
        x: 3
        anchors.verticalCenter: parent.verticalCenter
        BotonVentana { tipo: "minimizar"; nombre: "Minimizar"; onPulsar: controles.ventana.showMinimized() }
        BotonVentana {
            tipo: controles.maximizada ? "restaurar" : "maximizar"
            nombre: controles.maximizada ? "Restaurar" : "Maximizar"
            onPulsar: controles.maximizada ? controles.ventana.showNormal() : controles.ventana.showMaximized()
        }
        BotonVentana { tipo: "cerrar"; nombre: "Cerrar"; onPulsar: controles.ventana.close() }
    }
}
