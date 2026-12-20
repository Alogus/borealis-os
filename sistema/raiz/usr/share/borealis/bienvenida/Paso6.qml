// 6 · Tu privacidad, primero (§ 3 › 6): tres tarjetas de 260 (radio 20, icono de 30 en Lily, Peach y
// Melon). Botón principal: "Entendido".
import QtQuick
import "trazos.js" as Trazos

Pagina {
    paso: bv.appConoce ? 0 : 6
    titulo: "Tu privacidad, primero"
    subtitulo: "No hay casillas que desmarcar: Borealis no tiene nada que espiar."
    principal: bv.appConoce ? "Siguiente" : "Entendido"     // v3: en Conoce Borealis, tarjetas de 200

    Row {
        anchors.centerIn: parent
        spacing: 16
        Repeater {
            model: [
                ["Sin rastreadores", "Borealis no mide lo que haces ni lo envía a nadie.", "#B79CFE", Trazos.escudo],
                ["Sin cuentas obligatorias", "Tu PC es tuyo. No necesitas registrarte en nada.", "#E99794", Trazos.persona],
                ["Te avisamos", "Aura te muestra cuándo una app usa tu cámara, tu micrófono o tu ubicación.", "#FE9565", Trazos.camara]
            ]
            Rectangle {
                id: tarjeta
                required property var modelData
                width: bv.appConoce ? 200 : 260
                height: Math.max(196, columna.height + 44)
                radius: 20
                color: Qt.rgba(1, 1, 1, 0.07)
                Column {
                    id: columna
                    x: 20
                    y: 22
                    width: tarjeta.width - 40
                    spacing: 10
                    Linea { trazo: tarjeta.modelData[3]; color: tarjeta.modelData[2]; lado: 30 }
                    Text {
                        width: parent.width
                        text: tarjeta.modelData[0]
                        font.family: "Montserrat"
                        font.pixelSize: bv.tam(17)
                        font.weight: 700
                        color: "white"
                        wrapMode: Text.WordWrap
                    }
                    Text {
                        width: parent.width
                        text: tarjeta.modelData[1]
                        font.family: "Montserrat"
                        font.pixelSize: bv.tam(14)
                        font.weight: bv.pesoContenido
                        lineHeight: 1.45
                        color: bv.blanco(0.72)
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }
}
