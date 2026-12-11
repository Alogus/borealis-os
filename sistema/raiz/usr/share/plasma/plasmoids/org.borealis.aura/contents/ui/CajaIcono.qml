// Caja de 24 para el icono de una app (tal como viene, nunca recoloreado) o un símbolo propio
import QtQuick
import Borealis.Texto
import org.kde.kirigami as Kirigami

Rectangle {
    id: caja
    property string icono: ""
    property string camino: ""
    property string emblema: ""            // "candado": aviso de permisos (círculo de 17 en el énfasis)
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
    // Emblema de permisos (avisos y permisos § 2): círculo de 17 en el color base, candado en Night
    Rectangle {
        visible: caja.emblema === "candado"
        x: parent.width - 11
        y: parent.height - 11
        width: 17
        height: 17
        radius: 8.5
        color: Tema.base
        border.width: 2
        border.color: "#1e1b21"
        Icono {
            anchors.centerIn: parent
            tamano: 10
            grosor: 2.8
            color: "#171519"
            camino: "M7.5 10.5h9a2.5 2.5 0 0 1 2.5 2.5v5a2.5 2.5 0 0 1-2.5 2.5h-9A2.5 2.5 0 0 1 5 18v-5a2.5 2.5 0 0 1 2.5-2.5zM8.5 10.5V8a3.5 3.5 0 0 1 7 0v2.5"
        }
    }
}
