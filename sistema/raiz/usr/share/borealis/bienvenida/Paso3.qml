// 3 · ¿Cómo te llamamos? (§ 3 › 3): avatar de 128 con lápiz de 40 siempre visible (clic → panel de
// avatares: 19 del launcher + 8 de color, 9 por fila), "TU NOMBRE" (440 × 64, máx. 24 letras) y cómo
// te saluda Aura, al escribir. Sin nombre no se sigue.
import QtQuick
import QtQuick.Effects
import "datos.js" as Datos
import "trazos.js" as Trazos

Pagina {
    id: paso
    paso: 3
    titulo: "¿Cómo te llamamos?"
    subtitulo: "Puedes cambiarlo después en Ajustes › Mi perfil."
    primerFoco: campo.entrada
    property bool panel: false
    property string error: ""
    function validar() {
        if (bv.nombre.trim() === "") {
            error = "Escribe tu nombre para seguir."
            campo.enfocar()
            return false
        }
        return true
    }

    Column {
        anchors.centerIn: parent
        // Avatar 128 con el aro Lily → Peach y el lápiz
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 128
            height: 128
            Rectangle {
                id: avatar
                anchors.fill: parent
                radius: 64
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#B79CFE" }
                    GradientStop { position: 1; color: "#E99794" }
                }
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: "Elegir avatar"
                Keys.onReturnPressed: paso.panel = !paso.panel
                Keys.onEnterPressed: paso.panel = !paso.panel
                Keys.onSpacePressed: paso.panel = !paso.panel
                AvatarDibujo {
                    anchors.fill: parent
                    anchors.margins: 3
                    indice: bv.avatar
                }
                Aro { visible: zonaAvatar.containsMouse || (avatar.activeFocus && bv.teclado); radio: 64 }
                MouseArea {
                    id: zonaAvatar
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: paso.panel = !paso.panel
                }
            }
            Rectangle {
                x: 128 - 40 + 4
                y: 128 - 40
                width: 40
                height: 40
                radius: 20
                color: "#3c3448"
                border.width: 3
                border.color: "#1c1920"
                Linea { anchors.centerIn: parent; trazo: Trazos.lapiz; lado: 18 }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 18
            text: "TU NOMBRE"
            font.family: "Montserrat"
            font.pixelSize: bv.tam(13)
            font.weight: 700
            font.letterSpacing: 1
            color: bv.blanco(0.55)
        }
        Item { width: 1; height: 8 }
        Campo {
            id: campo
            anchors.horizontalCenter: parent.horizontalCenter
            width: 440
            height: 64
            tamano: 22
            alineacion: TextInput.AlignHCenter
            marcador: "Escribe tu nombre"
            maximo: 24
            texto: bv.nombre
            onEscrito: { bv.nombre = texto; paso.error = "" }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 12
            Text {
                text: "Así te saluda Aura: "
                font.family: "Montserrat"
                font.pixelSize: bv.tam(15)
                font.weight: bv.pesoContenido
                color: bv.blanco(0.65)
            }
            Text {
                text: "«" + bv.saludo + "»"
                font.family: "Montserrat"
                font.pixelSize: bv.tam(15)
                font.weight: 700
                color: "white"
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 8
            height: 28
            text: paso.error
            font.family: "Montserrat"
            font.pixelSize: bv.tam(14)
            font.weight: bv.pesoBoton
            color: "#FE9565"
            Accessible.role: Accessible.AlertMessage
            Accessible.name: text
        }
    }

    // Panel de avatares (548 de ancho, 9 por fila)
    MouseArea {
        anchors.fill: parent
        visible: paso.panel
        z: 19
        onPressed: paso.panel = false
    }
    Rectangle {
        id: panelAvatares
        visible: paso.panel
        z: 20
        anchors.horizontalCenter: parent.horizontalCenter
        y: 30
        width: 548
        height: rejilla.height + nota.height + 44
        radius: 24
        color: "#2a2430"
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.14)
        layer.enabled: true
        layer.effect: MultiEffect { shadowEnabled: true; shadowColor: Qt.rgba(0, 0, 0, 0.55); shadowBlur: 1; blurMax: 40; shadowVerticalOffset: 18 }
        onVisibleChanged: if (visible) celdas.itemAt(bv.avatar).forceActiveFocus()
        Keys.onEscapePressed: { paso.panel = false; avatar.forceActiveFocus() }
        MouseArea { anchors.fill: parent }
        Grid {
            id: rejilla
            x: 16
            y: 16
            columns: 9
            spacing: 9
            Repeater {
                id: celdas
                model: Datos.avatares.length + Datos.coloresAvatar.length
                Item {
                    id: celda
                    required property int index
                    width: 48
                    height: 48
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: "Avatar " + (index + 1)
                    function elegir() {
                        bv.avatar = index
                        paso.panel = false
                        avatar.forceActiveFocus()
                    }
                    Keys.onReturnPressed: elegir()
                    Keys.onEnterPressed: elegir()
                    Keys.onSpacePressed: elegir()
                    Keys.onRightPressed: if (index < celdas.count - 1) celdas.itemAt(index + 1).forceActiveFocus()
                    Keys.onLeftPressed: if (index > 0) celdas.itemAt(index - 1).forceActiveFocus()
                    Keys.onDownPressed: if (index + 9 < celdas.count) celdas.itemAt(index + 9).forceActiveFocus()
                    Keys.onUpPressed: if (index - 9 >= 0) celdas.itemAt(index - 9).forceActiveFocus()
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: -2
                        radius: 26
                        color: "transparent"
                        border.width: 2
                        border.color: "white"
                        visible: bv.avatar === celda.index
                    }
                    AvatarDibujo { anchors.fill: parent; indice: celda.index }
                    Aro { visible: zonaCelda.containsMouse || (celda.activeFocus && bv.teclado); radio: 24 }
                    MouseArea {
                        id: zonaCelda
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: celda.elegir()
                    }
                }
            }
        }
        Text {
            id: nota
            anchors.horizontalCenter: parent.horizontalCenter
            y: rejilla.y + rejilla.height + 12
            text: "Después puedes poner tu propia foto en Ajustes › Mi perfil."
            font.family: "Montserrat"
            font.pixelSize: bv.tam(13)
            font.weight: bv.pesoContenido
            color: Qt.rgba(1, 1, 1, 0.65)
        }
    }
}
