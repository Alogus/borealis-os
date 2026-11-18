// Caja de 24 para el icono de una app (tal como viene, nunca recoloreado) o un símbolo propio
import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: caja
    property string icono: ""
    property string camino: ""
    property color fondo: Qt.rgba(1, 1, 1, 0.09)
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    width: 24
    height: 24
    radius: 7
    color: caja.camino !== "" ? Qt.rgba(1, 1, 1, 0.12) : caja.fondo
    Kirigami.Icon {
        visible: caja.icono !== "" && caja.camino === ""
        anchors.centerIn: parent
        width: 20
        height: 20
        source: caja.icono
    }
    Icono {
        visible: caja.icono === "" || caja.camino !== ""
        anchors.centerIn: parent
        tamano: 15
        camino: caja.camino !== "" ? caja.camino
              : "M6 9a6 6 0 0 1 12 0c0 5 2 6.5 2 6.5H4S6 14 6 9z M10 19a2 2 0 0 0 4 0"
    }
}
