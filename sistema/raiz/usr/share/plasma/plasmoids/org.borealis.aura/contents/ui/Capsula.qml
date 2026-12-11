/*
 * Borealis OS · Cápsula de privacidad (ficha os-aura v2 § 9).
 * Mientras una app usa la cámara o el micrófono: alto 28, radio 14, relleno 0 10, separación 6,
 * fondo del color elegido (Melon por defecto), iconos de 16 en Night con trazo 2.4.
 * Pasar el ratón o clic: el desplegable "EN USO AHORA".
 */
import QtQuick
import Borealis.Texto

Item {
    id: capsula

    property var sensores: []          // "camara" · "microfono"
    // Melon; con Mars pasa sola a Lily, para no confundirse con el resto del sistema (parche de énfasis § 5)
    property color tinta: Tema.mezcla === "Mars" ? "#b79cfe" : "#fe9565"
    signal encima(bool si)
    signal clic()

    readonly property string caminoCamara: "M5 6.5h9a2.5 2.5 0 0 1 2.5 2.5v6a2.5 2.5 0 0 1-2.5 2.5H5A2.5 2.5 0 0 1 2.5 15V9A2.5 2.5 0 0 1 5 6.5zM16.5 10.5l5-2.8v8.6l-5-2.8"
    readonly property string caminoMicrofono: "M12 3a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0V6a3 3 0 0 1 3-3zM5.5 11a6.5 6.5 0 0 0 13 0M12 17.5V21M9 21h6"

    width: fila.implicitWidth + 20
    height: 28
    Accessible.role: Accessible.Button
    Accessible.name: (sensores.indexOf("camara") !== -1 ? "Cámara en uso. " : "")
                     + (sensores.indexOf("microfono") !== -1 ? "Micrófono en uso. " : "")
    Accessible.onPressAction: clic()

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: capsula.tinta
    }
    Row {
        id: fila
        anchors.centerIn: parent
        spacing: 6
        Icono {
            visible: capsula.sensores.indexOf("camara") !== -1
            tamano: 16
            grosor: 2.4
            color: "#171519"
            camino: capsula.caminoCamara
        }
        Icono {
            visible: capsula.sensores.indexOf("microfono") !== -1
            tamano: 16
            grosor: 2.4
            color: "#171519"
            camino: capsula.caminoMicrofono
        }
    }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onContainsMouseChanged: capsula.encima(containsMouse)
        onClicked: capsula.clic()
    }
}
