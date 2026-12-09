/*
 * Borealis OS · Ajustes › Apariencia (os-ajustes § Apariencia; os-archivos-entrega-3 § 1).
 * Por ahora solo COLOR › "Color de énfasis" (Lily · Peach · Melon · Neptune · Aurora verde).
 * Se guarda en ~/.config/borealis-aparienciarc ([Apariencia] enfasis=lily|peach|melon|neptune|aurora)
 * y cada app que lo usa cambia sola, al instante (Archivos lo vigila).
 * Fondos, sonidos y efectos llegan con su ficha.
 */
import QtQuick
import QtQuick.Shapes
import Borealis.Texto
import "../iconos.js" as Iconos
import ".."

Item {
    id: ap
    width: parent ? parent.width : 0
    height: (ajustes.sub === "enfasis" ? subEnfasis : principal).height

    readonly property var colores: [
        { valor: "lily", texto: "Lily", color: "#b79cfe" },
        { valor: "peach", texto: "Peach", color: "#e99794" },
        { valor: "melon", texto: "Melon", color: "#fe9565" },
        { valor: "neptune", texto: "Neptune", color: "#7db8ff" },
        { valor: "aurora", texto: "Aurora verde", color: "#7fe3b0" }
    ]
    property string enfasis: sistema.leer("borealis-aparienciarc", "Apariencia", "enfasis", "lily")
    function nombreDe(v) {
        const c = colores.find(x => x.valor === v)
        return c ? c.texto : "Lily"
    }
    function elegir(v) {
        enfasis = v
        sistema.escribir("borealis-aparienciarc", "Apariencia", "enfasis", v)
    }

    Column {
        id: principal
        visible: ajustes.sub === ""
        width: parent.width
        Seccion { titulo: "Color"; tinta: ajustes.melon; separador: false }
        Fila {
            titulo: "Color de énfasis"
            detalle: "Carpetas, lo que eliges y los checks"
            valor: ap.nombreDe(ap.enfasis)
            conFlecha: true
            onActivar: ajustes.abrirSub("enfasis", "Color de énfasis")
        }
    }

    // Subpanel: los cinco colores (prototipo: miniaturas de 124 con una carpeta pintada)
    Column {
        id: subEnfasis
        visible: ajustes.sub === "enfasis"
        width: parent.width
        spacing: 4
        Text {
            x: 20
            width: parent.width - 40
            topPadding: 4
            bottomPadding: 8
            wrapMode: Text.Wrap
            text: "Pinta las carpetas, lo que eliges y los checks. El aro de foco siempre es el degradado de Borealis."
            font.family: "Montserrat"
            font.pixelSize: 15
            font.weight: Grosor.contenido
            lineHeight: 1.5
            color: Qt.rgba(1, 1, 1, 0.8)
        }
        Flow {
            x: 20
            width: parent.width - 40
            spacing: 16
            Repeater {
                model: ap.colores
                delegate: Muestra {}
            }
        }
    }

    component Muestra: Item {
        id: m
        required property var modelData
        // Para el teclado de Ajustes: cuenta como una fila (flechas y "Enter")
        readonly property bool esFila: true
        readonly property bool fija: false
        signal activar()
        function izquierda() { return false }
        function derecha() { return false }
        onActivar: ap.elegir(modelData.valor)

        readonly property bool elegida: ap.enfasis === modelData.valor
        readonly property bool enfocada: ajustes.porTeclado && ajustes.filaActual === m && ajustes.region === "panel"
        width: 124
        height: 124
        Accessible.role: Accessible.RadioButton
        Accessible.name: modelData.texto
        Accessible.checked: elegida

        Rectangle {
            id: caja
            anchors.fill: parent
            radius: 18
            color: m.elegida ? "#3c3448" : raton.containsMouse ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(1, 1, 1, 0.06)
            Aro { visible: m.enfocada || raton.containsMouse; radio: 18 }
        }
        Rectangle {
            id: mini
            x: 10
            y: 10
            width: 104
            height: 70
            radius: 12
            color: Qt.rgba(1, 1, 1, 0.05)
            Shape {
                anchors.centerIn: parent
                width: 40
                height: 40
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    scale: Qt.size(40 / 24, 40 / 24)
                    strokeColor: m.modelData.color
                    strokeWidth: 1.6
                    fillColor: Qt.rgba(Qt.color(m.modelData.color).r, Qt.color(m.modelData.color).g, Qt.color(m.modelData.color).b, 0.85)
                    joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M3.5 7.5a2 2 0 0 1 2-2h3.6l2 2.3h7.4a2 2 0 0 1 2 2v7.7a2 2 0 0 1-2 2h-13a2 2 0 0 1-2-2z" }
                }
            }
            // Check de la elegida: círculo con el degradado de Borealis
            Rectangle {
                visible: m.elegida
                x: parent.width - width - 7
                y: 7
                width: 26
                height: 26
                radius: 13
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#b79cfe" }
                    GradientStop { position: 0.55; color: "#e99794" }
                    GradientStop { position: 1; color: "#fe9565" }
                }
                Icono {
                    anchors.centerIn: parent
                    camino: Iconos.check
                    lado: 14
                    trazo: 3
                    tinta: "#171519"
                }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: mini.y + mini.height + 9
            text: m.modelData.texto
            font.family: "Montserrat"
            font.pixelSize: 14
            font.weight: Grosor.boton
            color: "white"
        }
        MouseArea {
            id: raton
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: { ajustes.porTeclado = false; ap.elegir(m.modelData.valor) }
        }
    }
}
