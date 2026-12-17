// 7 · Elige tu fondo (§ 3 › 7). Carrusel: la tarjeta central con borde degradado y las vecinas a los
// lados, flechas, nombre debajo (18/700). Enfocar = ver: el fondo detrás de la ventana cambia al
// instante. 🆕 Los fondos del paquete nuevo (el predeterminado primero) y "Hay más fondos en
// Ajustes › Apariencia.". Bajo el pie: "Usar el predeterminado".
import QtQuick
import QtQuick.Effects
import "datos.js" as Datos
import "trazos.js" as Trazos

Pagina {
    id: paso
    paso: 7
    titulo: "Elige tu fondo"
    subtitulo: "Puedes cambiarlo cuando quieras en Ajustes › Apariencia."
    primerFoco: carrusel
    debajo: Component {
        Enlace {
            texto: "Usar el predeterminado"
            onActivar: {
                bv.fondo = 0
                bv.siguiente()
            }
        }
    }
    readonly property int total: Datos.fondos.length
    function mover(d) { bv.fondo = (bv.fondo + d + total) % total }

    Column {
        anchors.centerIn: parent
        Item {
            id: carrusel
            anchors.horizontalCenter: parent.horizontalCenter
            width: 540
            height: 230
            activeFocusOnTab: true
            Accessible.role: Accessible.List
            Accessible.name: "Fondo: " + Datos.fondos[bv.fondo].nombre
            Keys.onLeftPressed: paso.mover(-1)
            Keys.onRightPressed: paso.mover(1)

            // Vecinas (202 × 115, al 70 %)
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
            Aro { visible: carrusel.activeFocus && bv.teclado; radio: 22; aire: 4 }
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
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Datos.fondos[bv.fondo].nombre
            font.family: "Montserrat"
            font.pixelSize: bv.tam(18)
            font.weight: 700
            color: "white"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 10
            text: "Hay más fondos en Ajustes › Apariencia."
            font.family: "Montserrat"
            font.pixelSize: bv.tam(13)
            font.weight: bv.pesoContenido
            color: bv.blanco(0.55)
        }
    }
}
