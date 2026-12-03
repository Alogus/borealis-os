/*
 * Borealis OS · píldora de controles de la ventana para nuestras apps con cabecera propia.
 * Es la MISMA píldora que dibuja el marco (sistema/marco/marco.cpp, os-ventanas § 2): alto 32, radio 16,
 * blanco 9 %; botones 34 × 26 radio 13; iconos blanco 80 % (pleno encendido); encima blanco 24 %,
 * presionado 32 %; Cerrar en Nova con el icono en Night. Mismos trazos e iconos que el marco.
 * Si se cambia aquí, se cambia también en el marco (y al revés).
 */
import QtQuick

Rectangle {
    id: controles
    required property var ventana
    readonly property bool maximizada: ventana.visibility === Window.Maximized
    signal etiqueta(string texto, Item desde)
    signal sinEtiqueta()

    width: fila.width + 6
    height: 32
    radius: 16
    color: Qt.rgba(1, 1, 1, 0.09)
    opacity: ventana.active ? 1 : 0.5

    component BotonVentana: Rectangle {
        id: b
        property string tipo: ""
        property string nombre: ""
        readonly property bool cerrar: tipo === "cerrar"
        readonly property bool encendido: zona.containsMouse || zona.pressed
        signal pulsar()
        width: 34
        height: 26
        radius: 13
        color: cerrar && encendido ? "#ff6f6f" : (zona.pressed ? Qt.rgba(1, 1, 1, 0.32) : zona.containsMouse ? Qt.rgba(1, 1, 1, 0.24) : "transparent")
        Accessible.role: Accessible.Button
        Accessible.name: nombre
        Icono {
            anchors.centerIn: parent
            lado: b.tipo === "minimizar" ? 16 : 15
            trazo: b.tipo === "maximizar" || b.tipo === "restaurar" ? 2 : 2.2
            tinta: b.cerrar ? (b.encendido ? "#171519" : "white") : Qt.rgba(1, 1, 1, b.encendido ? 1 : 0.8)
            camino: b.tipo === "minimizar" ? "M6.5 12h11"
                  : b.tipo === "maximizar" ? "M7.5 6h9a1.5 1.5 0 0 1 1.5 1.5v9a1.5 1.5 0 0 1-1.5 1.5h-9A1.5 1.5 0 0 1 6 16.5v-9A1.5 1.5 0 0 1 7.5 6z"
                  : b.tipo === "restaurar" ? "M9 9V6.5h8.5V15H15M6.5 9H15v8.5H6.5z"
                  : "M7 7l10 10M17 7L7 17"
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
