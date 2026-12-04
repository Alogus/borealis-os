// EN CURSO · una tarea: "Instalando Krita · 62 %" 14/600 + barra con el degradado dúo
import QtQuick
import Borealis.Texto
import org.kde.kirigami as Kirigami

Rectangle {
    id: fila
    required property var model
    property var aura

    readonly property int porcentaje: Math.round(model.percentage || 0)
    width: ListView.view ? ListView.view.width : 476
    height: 52
    radius: 16
    color: Qt.rgba(1, 1, 1, 0.07)
    Accessible.role: Accessible.ProgressBar
    Accessible.name: (model.summary || model.applicationName || "Tarea") + ", " + porcentaje + " %"

    Rectangle {
        id: caja
        x: 14
        anchors.verticalCenter: parent.verticalCenter
        width: 32
        height: 32
        radius: 10
        color: Qt.rgba(1, 1, 1, 0.09)
        Kirigami.Icon {
            anchors.centerIn: parent
            width: 20
            height: 20
            source: fila.model.applicationIconName || "view-process-system"
        }
    }
    Column {
        anchors.left: caja.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 7
        Text {
            width: parent.width
            elide: Text.ElideRight
            text: (fila.model.summary || fila.model.applicationName || "Tarea") + " · " + fila.porcentaje + " %"
            font.family: "Montserrat"
            font.pixelSize: 14
            font.weight: Grosor.contenido
            color: "white"
        }
        // BarraProgreso: riel `track` + degradado dúo
        Rectangle {
            width: parent.width
            height: 4
            radius: 2
            color: Qt.rgba(1, 1, 1, 0.28)
            Rectangle {
                width: parent.width * fila.porcentaje / 100
                height: parent.height
                radius: 2
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#b79cfe" }
                    GradientStop { position: 1; color: "#e99794" }
                }
            }
        }
    }
}
