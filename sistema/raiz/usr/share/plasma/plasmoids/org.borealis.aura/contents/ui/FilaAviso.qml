// Un aviso en la lista de Aura ampliada (alto 50): icono 32 · app 13/700 · texto 13/500 · hora 12/500.
// Clic: abre la app y lo quita. Ratón encima: "×" para quitarlo.
import QtQuick
import Borealis.Texto
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

Item {
    id: fila

    required property var model
    required property int index
    property var aura

    // Si la app no trae un nombre de verdad (p. ej. notify-send), se guarda como "sin nombre":
    // nunca se muestra el nombre técnico.
    readonly property var nombresTecnicos: ["notify-send", "notify-send.sh", "dunstify", "gdbus", "dbus-send"]
    readonly property string app: {
        const n = (model.applicationName || "").trim()
        return nombresTecnicos.indexOf(n.toLowerCase()) === -1 ? n : ""
    }
    readonly property string titulo: app || model.summary || ""
    readonly property string texto: {
        const cuerpo = (model.body || "").replace(/<[^>]*>/g, "").replace(/\s+/g, " ").trim()
        const resumen = app ? (model.summary || "") : ""
        return resumen && cuerpo ? resumen + " · " + cuerpo : (resumen || cuerpo)
    }

    width: ListView.view ? ListView.view.width : 476
    height: 50
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: titulo + ". " + texto + ". " + aura.haceCuanto(model.created)
    Accessible.onPressAction: aura.abrirAviso(index)

    HoverHandler { id: encima }
    readonly property bool resaltada: encima.hovered || activeFocus

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: fila.resaltada ? "#26212b" : "transparent"
    }

    Rectangle {
        id: caja
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        width: 32
        height: 32
        radius: 10
        color: Qt.rgba(1, 1, 1, 0.09)
        Kirigami.Icon {
            anchors.centerIn: parent
            width: 20
            height: 20
            source: fila.model.applicationIconName || fila.model.iconName || "preferences-desktop-notification"
        }
    }

    Column {
        anchors.left: caja.right
        anchors.leftMargin: 12
        anchors.right: derecha.left
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2
        Text {
            width: parent.width
            text: fila.titulo
            elide: Text.ElideRight
            font.family: "Montserrat"
            font.pixelSize: 13
            font.weight: Grosor.titulo
            color: "white"
        }
        Text {
            width: parent.width
            text: fila.texto
            elide: Text.ElideRight
            maximumLineCount: 1
            textFormat: Text.PlainText
            font.family: "Montserrat"
            font.pixelSize: 13
            font.weight: Grosor.contenido
            color: Qt.rgba(1, 1, 1, 0.74)
        }
    }

    Item {
        id: derecha
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(cuando.implicitWidth, 28)
        height: 28

        Text {
            id: cuando
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: !fila.resaltada
            text: fila.aura.haceCuanto(fila.model.created)
            font.family: "Montserrat"
            font.pixelSize: 12
            font.weight: Grosor.contenido
            color: Qt.rgba(1, 1, 1, 0.6)
        }
        // "×" para quitar el aviso
        Rectangle {
            visible: fila.resaltada
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: 28
            height: 28
            radius: 14
            color: quitar.containsMouse ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.08)
            Shape {
                anchors.centerIn: parent
                width: 12
                height: 12
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: "white"
                    strokeWidth: 1.6
                    capStyle: ShapePath.RoundCap
                    fillColor: "transparent"
                    PathSvg { path: "M1 1 L11 11 M11 1 L1 11" }
                }
            }
            MouseArea {
                id: quitar
                anchors.fill: parent
                hoverEnabled: true
                onClicked: fila.aura.quitarAviso(fila.index)
            }
            Accessible.role: Accessible.Button
            Accessible.name: "Quitar aviso"
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        anchors.rightMargin: 44
        hoverEnabled: true
        onClicked: fila.aura.abrirAviso(fila.index)
    }

    Keys.onPressed: (e) => {
        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
            fila.aura.abrirAviso(fila.index)
            e.accepted = true
        } else if (e.key === Qt.Key_Delete || e.key === Qt.Key_Backspace) {
            fila.aura.quitarAviso(fila.index)
            e.accepted = true
        }
    }
}
