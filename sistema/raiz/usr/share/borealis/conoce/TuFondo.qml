// Conoce Borealis · Tu fondo (v3 § 7): el carrusel de la v2.1 (tarjeta central con borde degradado,
// vecinas a los lados, flechas y el nombre debajo) con los fondos del paquete nuevo: el predeterminado
// primero, luego Borealis · Aurora y las bases en la mezcla Borealis (Cortinas, cuando llegue su paquete).
// Enfocar = ver: el fondo del escritorio, detrás de esta ventana, cambia al instante (con el fundido de
// Plasma). Si la persona tiene un fondo que no está en la lista (una imagen suya), no se toca hasta que
// mueva el carrusel. Sin "Atrás": es el primer paso.
import QtQuick
import QtQuick.Effects
import "../bienvenida"
import "../bienvenida/datos.js" as Datos
import "../bienvenida/trazos.js" as Trazos

Pagina {
    id: paso
    titulo: "Tu fondo"
    subtitulo: "Elige uno y míralo ya en tu escritorio, detrás de esta ventana."
    debajoTexto: "Hay más fondos, y puedes usar una imagen tuya, en Ajustes › Apariencia."
    primerFoco: carrusel
    readonly property int total: Datos.fondos.length
    function mover(d) { bv.elegirFondo((bv.fondo + d + total) % total) }

    Column {
        anchors.centerIn: parent
        spacing: 6
        Item {
            id: carrusel
            anchors.horizontalCenter: parent.horizontalCenter
            width: 540 * 1.2
            height: 230 * 1.2
            activeFocusOnTab: true
            Accessible.role: Accessible.List
            Accessible.name: "Fondo: " + (bv.fondoPropio ? "tu fondo de ahora" : Datos.fondos[bv.fondo].nombre)
            Keys.onLeftPressed: paso.mover(-1)
            Keys.onRightPressed: paso.mover(1)
            Aro { visible: carrusel.activeFocus && bv.teclado; radio: 26; aire: 4 }

            Item {
                width: 540
                height: 230
                scale: 1.2
                transformOrigin: Item.TopLeft
                // Vecinas (202 × 114, al 70 %)
                Repeater {
                    model: [-1, 1]
                    Miniatura {
                        required property int modelData
                        x: modelData < 0 ? 0 : 540 - 202
                        y: 49
                        width: 202
                        height: 114
                        radio: 19
                        opacity: 0.7
                        indice: (bv.fondo + modelData + paso.total) % paso.total
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: paso.mover(parent.modelData)
                        }
                    }
                }
                // Central (378 × 213) con borde degradado de 3
                Rectangle {
                    x: 81
                    y: 0
                    width: 378
                    height: 213
                    radius: 19
                    gradient: Degradado {}
                    layer.enabled: true
                    layer.effect: MultiEffect { shadowEnabled: true; shadowColor: Qt.rgba(0, 0, 0, 0.5); shadowBlur: 1; blurMax: 40; shadowVerticalOffset: 16 }
                    Miniatura {
                        anchors.fill: parent
                        anchors.margins: 4
                        radio: 16
                        indice: bv.fondo
                    }
                }
                // Flechas
                Repeater {
                    model: [-1, 1]
                    Rectangle {
                        id: flecha
                        required property int modelData
                        x: modelData < 0 ? 59 : 540 - 59 - 43
                        y: 85
                        width: 43
                        height: 43
                        radius: 21.5
                        color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, zonaF.containsMouse ? 0.9 : 0.75)
                        Accessible.role: Accessible.Button
                        Accessible.name: modelData < 0 ? "Anterior" : "Siguiente"
                        Linea {
                            anchors.centerIn: parent
                            trazo: flecha.modelData < 0 ? Trazos.izquierda : Trazos.derecha
                            lado: 24
                            grosor: 2
                        }
                        MouseArea {
                            id: zonaF
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: paso.mover(flecha.modelData)
                        }
                    }
                }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Datos.fondos[bv.fondo].nombre
            font.family: "Montserrat"
            font.pixelSize: 18
            font.weight: 700
            color: "white"
        }
    }
}
