// 1 · Bienvenida (§ 3 › 1): isotipo de 150 con la animación de entrada, "Te damos la bienvenida a",
// "Borealis" en Gloock 92 y "Tu computador, bajo una nueva luz.". Sin sellos.
import QtQuick

Pagina {
    paso: 1
    principal: "Empezar"
    secundario: "Accesibilidad"
    debajoTexto: "Para encender el lector de pantalla en cualquier momento: tecla del logo + \"Alt\" + \"S\"."
    function alSecundario() { bv.accesibilidad = true }

    Column {
        anchors.centerIn: parent
        Isotipo {
            anchors.horizontalCenter: parent.horizontalCenter
            lado: 150
            modo: "entrada"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 18
            text: "Te damos la bienvenida a"
            font.family: "Montserrat"
            font.pixelSize: bv.tam(19)
            font.weight: bv.pesoContenido
            color: bv.blanco(0.78)
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Borealis"
            font.family: "Gloock"
            font.pixelSize: bv.tam(92)
            lineHeight: 1.05
            color: "white"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 12
            text: "Tu computador, bajo una nueva luz."
            font.family: "Montserrat"
            font.pixelSize: bv.tam(19)
            font.weight: bv.pesoContenido
            color: bv.blanco(0.78)
        }
    }
}
