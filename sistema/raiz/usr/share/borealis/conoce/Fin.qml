// Conoce Borealis · Todo listo, <nombre> (v3 § 8): dentro de la misma ventana, con el lateral y todos
// los checks hechos. Isotipo de 110 con la animación de entrada, "Todo listo, <nombre>" (Gloock 48), el
// texto (18/400, dos líneas), tres sellos de lo que eligió (38 de alto, radio 19: el fondo, la mezcla y
// la Barra) y la nota. Sin "Atrás". Botón principal: "Empezar a usar Borealis".
import QtQuick
import Borealis.Texto
import "../bienvenida"
import "../bienvenida/datos.js" as Datos

Pagina {
    id: fin
    titulo: ""
    subtitulo: ""
    secundario: ""
    principal: "Empezar a usar Borealis"
    debajoTexto: "Puedes cambiar todo esto cuando quieras en Ajustes."
    Accessible.name: "Todo listo" + (bv.nombre ? ", " + bv.nombre : "") + ". Ya conoces lo esencial de Borealis. Tu PC es tuyo: disfrútalo."

    Column {
        anchors.centerIn: parent
        spacing: 0
        Isotipo {
            anchors.horizontalCenter: parent.horizontalCenter
            lado: 110
            modo: "entrada"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 10
            text: "Todo listo" + (bv.nombre ? ", " + bv.nombre : "")
            font.family: "Gloock"
            font.pixelSize: 48
            color: "white"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 10
            horizontalAlignment: Text.AlignHCenter
            text: "Ya conoces lo esencial de Borealis.\nTu PC es tuyo: disfrútalo."
            font.family: "Montserrat"
            font.pixelSize: 18
            font.weight: bv.pesoContenido
            lineHeight: 1.35
            color: Qt.rgba(1, 1, 1, 0.82)
        }
        Item { width: 1; height: 22 }
        // Los tres sellos: el fondo, la mezcla y la Barra
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10
            Sello {
                texto: bv.fondoPropio ? "Tu fondo" : Datos.fondos[bv.fondo].nombre
                Miniatura {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 40
                    height: 26
                    radio: 8
                    indice: bv.fondo
                    visible: !bv.fondoPropio
                }
            }
            Sello {
                texto: Tema.mezcla
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 22
                    height: 22
                    radius: 11
                    gradient: Degradado {}
                }
            }
            Sello {
                texto: bv.tamano === "compacto" ? "Barra compacta" : "Barra normal"
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 26
                    height: bv.tamano === "compacto" ? 8 : 11
                    radius: height / 2
                    color: Qt.rgba(1, 1, 1, 0.75)
                }
            }
        }
    }

    component Sello: Rectangle {
        id: sello
        property string texto: ""
        default property alias muestra: filaMuestra.data
        height: 38
        radius: 19
        width: fila.implicitWidth + 28
        color: Qt.rgba(1, 1, 1, 0.08)
        Row {
            id: fila
            anchors.centerIn: parent
            spacing: 9
            Row { id: filaMuestra; anchors.verticalCenter: parent.verticalCenter }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: sello.texto
                font.family: "Montserrat"
                font.pixelSize: 14
                font.weight: 600
                color: "white"
            }
        }
    }
}
