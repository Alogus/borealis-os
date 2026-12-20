// Conoce Borealis · Tu escritorio (v3 § 7): dos tarjetas (290, radio 22) que muestran el icono tal como
// se verá antes de ponerlo: un cuadro de 96 con el fondo elegido y, encima, el icono del escritorio.
// Nombre (17/700), descripción (13/400) e interruptor. Clic en la tarjeta o en el interruptor → el icono
// aparece o se va del escritorio real, a la derecha (borealis-escritorio). Vienen como estén ahora
// (de fábrica, apagados). Nota: "La Papelera siempre está."
// El escritorio ya usa los iconos Orbit de 52 (computer y user-home, este con el color de la mezcla), no
// el cuadro de cristal con glifo del texto de la ficha: aquí se muestran esos, que son los que se verán.
import QtQuick
import Borealis.Texto
import "../bienvenida"

Pagina {
    id: paso
    titulo: "Tu escritorio"
    subtitulo: "¿Quieres estos accesos en tu escritorio? Actívalos y aparecen a la derecha."
    debajoTexto: "La Papelera siempre está."
    primerFoco: null
    Component.onCompleted: primerFoco = tarjetas.itemAt(0)
    function icono(nombre) {
        const tema = nombre === "computer" || Tema.mezcla === "Borealis" ? "Orbit" : "Orbit-" + Tema.mezcla
        return "file:///usr/share/icons/" + tema + "/scalable/places/" + nombre + ".svg"
    }

    Row {
        anchors.centerIn: parent
        spacing: 20
        Repeater {
            id: tarjetas
            model: [{ id: "pc", nombre: "Este PC", texto: "Tus discos y memorias USB. Lo abres de un clic.", icono: "computer" },
                    { id: "carpeta", nombre: "Mi carpeta", texto: "Tus documentos, fotos y descargas, todo junto.", icono: "user-home" }]
            Rectangle {
                id: tarjeta
                required property var modelData
                required property int index
                readonly property bool encendido: modelData.id === "pc" ? bv.estePC : bv.miCarpeta
                function alternar() { bv.ponerIcono(modelData.id, !encendido) }
                width: 290
                height: columna.height + 40
                radius: 22
                color: encendido ? "#3c3448" : Qt.rgba(1, 1, 1, zona.containsMouse ? 0.1 : 0.07)
                activeFocusOnTab: true
                Accessible.role: Accessible.CheckBox
                Accessible.name: modelData.nombre + ". " + modelData.texto
                Accessible.checked: encendido
                Keys.onSpacePressed: alternar()
                Keys.onLeftPressed: tarjetas.itemAt(0).forceActiveFocus()
                Keys.onRightPressed: tarjetas.itemAt(1).forceActiveFocus()
                Column {
                    id: columna
                    x: 20
                    y: 20
                    width: parent.width - 40
                    spacing: 10
                    // Así se verá: el fondo elegido y el icono del escritorio encima
                    Miniatura {
                        width: 96
                        height: 96
                        radio: 16
                        indice: bv.fondo
                        Image {
                            anchors.centerIn: parent
                            width: 52
                            height: 52
                            sourceSize: Qt.size(104, 104)
                            source: paso.icono(tarjeta.modelData.icono)
                        }
                    }
                    Item { width: 1; height: 2 }
                    Text {
                        text: tarjeta.modelData.nombre
                        font.family: "Montserrat"
                        font.pixelSize: 17
                        font.weight: 700
                        color: "white"
                    }
                    Text {
                        width: parent.width
                        text: tarjeta.modelData.texto
                        font.family: "Montserrat"
                        font.pixelSize: 13
                        font.weight: bv.pesoContenido
                        lineHeight: 1.35
                        wrapMode: Text.WordWrap
                        color: Qt.rgba(1, 1, 1, 0.72)
                    }
                }
                Interruptor {
                    x: parent.width - 20 - width
                    y: 20
                    encendido: tarjeta.encendido
                }
                Aro { visible: zona.containsMouse || (tarjeta.activeFocus && bv.teclado); radio: 22 }
                MouseArea {
                    id: zona
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: tarjeta.alternar()
                }
            }
        }
    }
}
