// Conoce Borealis · Tu color (v3 § 7): las 6 mezclas en su orden (Borealis · Venus · Mars · Earth ·
// Neptune · Moon), cada una un círculo de 60 con su degradado y el nombre debajo (13/600); la elegida con
// check oscuro y su nombre en blanco. Debajo, la muestra (radio 22): tres carpetas Orbit de esa mezcla,
// su nombre en el color base, "Así se ven tus carpetas." y un interruptor encendido.
// Se aplica al instante en todo el sistema (Tema.mezcla: AccentColor de Plasma y carpetas Orbit-<mezcla>);
// en esta ventana cambian el lateral, los checks, la barra de avance y los botones.
import QtQuick
import Borealis.Texto
import "../bienvenida"
import "../bienvenida/trazos.js" as Trazos

Pagina {
    id: paso
    titulo: "Tu color"
    subtitulo: "Una mezcla que pinta todo Borealis: carpetas, interruptores, lo que eliges y el aro del foco."
    primerFoco: null
    Component.onCompleted: primerFoco = circulos.itemAt(Math.max(0, Tema.mezclas.findIndex(m => m.nombre === Tema.mezcla)))
    function mover(i) {
        const j = (i + Tema.mezclas.length) % Tema.mezclas.length
        bv.elegirMezcla(Tema.mezclas[j].nombre)
        circulos.itemAt(j).forceActiveFocus()
    }
    // La carpeta de una mezcla en el tema Orbit (Borealis usa el tema base)
    function carpeta(mezcla, nombre) {
        return "file:///usr/share/icons/" + (mezcla === "Borealis" ? "Orbit" : "Orbit-" + mezcla) + "/scalable/places/" + nombre + ".svg"
    }

    Column {
        anchors.centerIn: parent
        spacing: 26
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 18
            Repeater {
                id: circulos
                model: Tema.mezclas
                Item {
                    id: mezcla
                    required property var modelData
                    required property int index
                    readonly property bool elegida: Tema.mezcla === modelData.nombre
                    width: 76
                    height: 60 + 8 + 18
                    activeFocusOnTab: true
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData.nombre
                    Accessible.checked: elegida
                    Keys.onSpacePressed: bv.elegirMezcla(modelData.nombre)
                    Keys.onLeftPressed: paso.mover(index - 1)
                    Keys.onRightPressed: paso.mover(index + 1)
                    Rectangle {
                        id: circulo
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 60
                        height: 60
                        radius: 30
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: mezcla.modelData.uno }
                            GradientStop { position: 0.55; color: mezcla.modelData.medio }
                            GradientStop { position: 1; color: mezcla.modelData.dos }
                        }
                        Linea {
                            anchors.centerIn: parent
                            trazo: Trazos.check
                            color: "#171519"
                            lado: 24
                            grosor: 3
                            opacity: mezcla.elegida ? 1 : 0
                            scale: mezcla.elegida ? 1 : 0.6
                            Behavior on opacity { NumberAnimation { duration: 180 } }
                            Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
                        }
                        Aro { visible: zona.containsMouse || (mezcla.activeFocus && bv.teclado); radio: 30 }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 68
                        text: mezcla.modelData.nombre
                        font.family: "Montserrat"
                        font.pixelSize: 13
                        font.weight: 600
                        color: mezcla.elegida ? "white" : Qt.rgba(1, 1, 1, 0.65)
                    }
                    MouseArea {
                        id: zona
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: bv.elegirMezcla(mezcla.modelData.nombre)
                    }
                }
            }
        }
        // La muestra: así se ven tus carpetas
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 520
            height: 150
            radius: 22
            color: Qt.rgba(1, 1, 1, 0.06)
            Row {
                x: 26
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10
                Repeater {
                    model: ["folder", "folder-pictures", "folder-download"]
                    Image {
                        required property string modelData
                        width: 72
                        height: 72
                        sourceSize: Qt.size(144, 144)
                        source: paso.carpeta(Tema.mezcla, modelData)
                        smooth: true
                    }
                }
            }
            Column {
                x: 26 + 3 * 72 + 2 * 10 + 26
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                Text {
                    text: Tema.mezcla
                    font.family: "Montserrat"
                    font.pixelSize: 20
                    font.weight: 700
                    color: Tema.base
                }
                Text {
                    text: "Así se ven tus carpetas."
                    font.family: "Montserrat"
                    font.pixelSize: 14
                    font.weight: bv.pesoContenido
                    color: Qt.rgba(1, 1, 1, 0.72)
                }
                Item { width: 1; height: 4 }
                Interruptor { encendido: true }
            }
        }
    }
}
