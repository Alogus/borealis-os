// EN CURSO · lo que suena: carátula 32 · canción 14/600 · artista 12/500 · Anterior · Pausar · Siguiente
import QtQuick
import Borealis.Texto
import org.kde.kirigami as Kirigami

Rectangle {
    id: fila
    property var aura
    readonly property var reproductor: aura.reproductor

    height: 52
    radius: 16
    color: Qt.rgba(1, 1, 1, 0.07)

    Rectangle {
        id: caja
        x: 14
        anchors.verticalCenter: parent.verticalCenter
        width: 32
        height: 32
        radius: 10
        clip: true
        color: Qt.rgba(1, 1, 1, 0.09)
        Image {
            id: caratula
            anchors.fill: parent
            source: fila.reproductor ? (fila.reproductor.artUrl || "") : ""
            fillMode: Image.PreserveAspectCrop
            visible: status === Image.Ready
            asynchronous: true
        }
        Kirigami.Icon {
            visible: !caratula.visible
            anchors.centerIn: parent
            width: 20
            height: 20
            source: fila.reproductor ? (fila.reproductor.iconName || "media-playback-start") : "media-playback-start"
        }
    }

    Column {
        anchors.left: caja.right
        anchors.leftMargin: 12
        anchors.right: botones.left
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1
        Text {
            width: parent.width
            elide: Text.ElideRight
            text: fila.aura.cancion
            font.family: "Montserrat"
            font.pixelSize: 14
            font.weight: Grosor.contenido
            color: "white"
        }
        Text {
            width: parent.width
            elide: Text.ElideRight
            text: fila.aura.artista
            font.family: "Montserrat"
            font.pixelSize: 12
            font.weight: Grosor.contenido
            color: Qt.rgba(1, 1, 1, 0.74)
        }
    }

    component Boton: Item {
        id: boton
        property string camino
        property string nombre
        property bool principal: false
        signal clic()
        width: principal ? 38 : 36
        height: width
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: nombre
        Accessible.onPressAction: clic()
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: boton.principal ? "white"
                 : zona.containsMouse || boton.activeFocus ? "#26212b" : "transparent"
            border.width: boton.activeFocus ? 2 : 0
            border.color: Tema.base
        }
        Icono {
            anchors.centerIn: parent
            tamano: 18
            camino: boton.camino
            relleno: true
            color: boton.principal ? "#171519" : "white"
        }
        MouseArea {
            id: zona
            anchors.fill: parent
            hoverEnabled: true
            onClicked: boton.clic()
        }
        Keys.onReturnPressed: clic()
        Keys.onSpacePressed: clic()
    }

    Row {
        id: botones
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4
        Boton {
            anchors.verticalCenter: parent.verticalCenter
            nombre: "Anterior"
            camino: "M6 6h2v12H6z M18 6v12l-9-6z"
            onClic: if (fila.reproductor) fila.reproductor.Previous()
        }
        Boton {
            anchors.verticalCenter: parent.verticalCenter
            principal: true
            nombre: fila.aura.suena ? "Pausar" : "Reproducir"
            camino: fila.aura.suena ? "M7 5h3.5v14H7z M13.5 5H17v14h-3.5z" : "M8 5l11 7-11 7z"
            onClic: if (fila.reproductor) fila.reproductor.PlayPause()
        }
        Boton {
            anchors.verticalCenter: parent.verticalCenter
            nombre: "Siguiente"
            camino: "M16 6h2v12h-2z M6 6v12l9-6z"
            onClic: if (fila.reproductor) fila.reproductor.Next()
        }
    }
}
