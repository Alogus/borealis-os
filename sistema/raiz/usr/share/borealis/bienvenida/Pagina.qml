// El molde de cada paso (§ 2): título Gloock 40 centrado, subtítulo 19 blanco 78 % (máx. 640) y el
// contenido centrado en el espacio que queda. Cada paso dice su número, su botón principal y qué
// hay bajo el pie.
import QtQuick

Item {
    id: pagina
    property int paso: 0
    property int segmento: 0
    property string titulo: ""
    property string subtitulo: ""
    property int tamTitulo: 40
    property int tamSubtitulo: 19
    property real arriba: 18
    property real entre: 10
    property Component cabeza: null          // ilustración sobre el título (pasos 4 y 5)
    property string principal: bv.textos.siguiente
    property string secundario: bv.textos.atras
    property string debajoTexto: ""
    property Component debajo: null
    property Item primerFoco: null
    default property alias contenido: zona.data
    readonly property alias zona: zona

    function validar() { return true }
    function alPrincipal() { if (validar()) bv.siguiente() }
    function alSecundario() { bv.atras() }

    Accessible.role: Accessible.Pane
    Accessible.name: (paso > 0 ? "Paso " + paso + " de " + bv.totalPasos + ". " : "") + titulo + ". " + subtitulo

    Column {
        id: cabecera
        width: parent.width
        Loader {
            anchors.horizontalCenter: parent.horizontalCenter
            sourceComponent: pagina.cabeza
            active: pagina.cabeza !== null
        }
        Item { width: 1; height: pagina.titulo ? pagina.arriba : 0 }
        Text {
            visible: pagina.titulo !== ""
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: pagina.titulo
            font.family: "Gloock"
            font.pixelSize: bv.tam(pagina.tamTitulo)
            lineHeight: 1.05
            color: "white"
            wrapMode: Text.WordWrap
        }
        Item { width: 1; height: pagina.subtitulo ? pagina.entre : 0 }
        Text {
            visible: pagina.subtitulo !== ""
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(640, implicitWidth)
            horizontalAlignment: Text.AlignHCenter
            text: pagina.subtitulo
            font.family: "Montserrat"
            font.pixelSize: bv.tam(pagina.tamSubtitulo)
            font.weight: bv.pesoContenido
            lineHeight: 1.4
            color: bv.blanco(0.78)
            wrapMode: Text.WordWrap
        }
    }
    Item {
        id: zona
        anchors.top: cabecera.bottom
        anchors.bottom: parent.bottom
        width: parent.width
    }
}
