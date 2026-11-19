/*
 * Borealis OS · Cápsula de privacidad (ficha os-aura v2 § 9).
 * Mientras una app usa la cámara o el micrófono: alto 28, radio 14, relleno 0 10, separación 6,
 * fondo del color elegido (Melon por defecto), iconos de 16 en Night con trazo 2.4.
 * Pasar el ratón o clic: el desplegable "EN USO AHORA".
 */
import QtQuick

Item {
    id: capsula

    property var sensores: []          // "camara" · "microfono"
    property color tinta: "#fe9565"
    signal encima(bool si)
    signal clic()

    readonly property string caminoCamara: "M3.5 7.5h11v9h-11zM14.5 10.5l6-3v9l-6-3"
    readonly property string caminoMicrofono: "M12 3.5a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0v-5a3 3 0 0 1 3-3zM6 11.5a6 6 0 0 0 12 0M12 17.5v3"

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
