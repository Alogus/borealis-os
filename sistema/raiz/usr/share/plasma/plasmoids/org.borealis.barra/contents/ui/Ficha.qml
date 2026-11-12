/*
 * Borealis OS · Una ficha de la Barra (46 × 46): app fijada, app abierta sin fijar o el "+".
 * Medidas y estados: docs/entregas/os-barra.md § 3 y § 4.
 */
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore

PlasmaCore.ToolTipArea {
    id: ficha

    property string nombre
    property string nombreLector: nombre
    property var icono
    property bool iconoDeTrazo: false
    property bool abierta: false
    property real fondo: 0.09          // fill-tile 9 % (fijada) o 6 % (abierta sin fijar)
    property real radio: 14
    property bool punteada: false      // el "+"
    property bool teclado: false       // el aro solo aparece usando el teclado
    property bool moviendo: false      // "Mover": la ficha lleva el aro mientras viaja
    property bool arrastrable: false
    readonly property bool conAro: (activeFocus && teclado) || moviendo

    signal clic()
    signal pedirMenu(real x, real y)
    signal tecla(var evento)
    signal arrastrando(real x, real y)
    signal soltada()

    width: 46
    height: 46
    mainText: nombre
    active: !area.pressed && !moviendo

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: nombreLector
    Accessible.onPressAction: clic()

    // Presionado: escala 0.96, 100 ms
    scale: area.pressed && !area.arrastre ? 0.96 : 1
    Behavior on scale { NumberAnimation { duration: 100 } }

    function rectRedondo(x, y, w, h, r) {
        return "M" + (x + r) + " " + y + " H" + (x + w - r)
             + " A" + r + " " + r + " 0 0 1 " + (x + w) + " " + (y + r)
             + " V" + (y + h - r)
             + " A" + r + " " + r + " 0 0 1 " + (x + w - r) + " " + (y + h)
             + " H" + (x + r)
             + " A" + r + " " + r + " 0 0 1 " + x + " " + (y + h - r)
             + " V" + (y + r)
             + " A" + r + " " + r + " 0 0 1 " + (x + r) + " " + y + " Z"
    }

    // Fondo: normal · ratón encima night-raised · foco de teclado tile-focus
    Rectangle {
        anchors.fill: parent
        radius: ficha.radio
        color: ficha.conAro ? "#3c3448"
             : area.containsMouse ? "#26212b"
             : ficha.punteada ? "transparent"
             : Qt.rgba(1, 1, 1, ficha.fondo)
    }

    // Borde punteado del "+": 1.5 px line-dashed (blanco 34 %)
    Shape {
        anchors.fill: parent
        visible: ficha.punteada
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: Qt.rgba(1, 1, 1, 0.34)
            strokeWidth: 1.5
            strokeStyle: ShapePath.DashLine
            dashPattern: [3, 2.5]
            fillColor: "transparent"
            PathSvg { path: ficha.rectRedondo(0.75, 0.75, 44.5, 44.5, 13.25) }
        }
    }

    // "+" de 20 en blanco 74 %
    Shape {
        visible: ficha.punteada
        anchors.centerIn: parent
        width: 20
        height: 20
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: ficha.conAro ? "white" : Qt.rgba(1, 1, 1, 0.74)
            strokeWidth: 1.8
            capStyle: ShapePath.RoundCap
            fillColor: "transparent"
            PathSvg { path: "M10 4.2 L10 15.8 M4.2 10 L15.8 10" }
        }
    }

    // Icono: de trazo 24 × 24 (apps de Borealis) o el de la app, a color, 28 × 28
    Kirigami.Icon {
        visible: !ficha.punteada
        anchors.centerIn: parent
        width: ficha.iconoDeTrazo ? 24 : 28
        height: width
        source: ficha.icono
        isMask: ficha.iconoDeTrazo && ficha.conAro
        color: "white"
    }

    // Aro de foco: degradado Borealis, 3 px, con 4 px de aire y radio de la pieza + 7
    Shape {
        visible: ficha.conAro
        x: -7
        y: -7
        width: ficha.width + 14
        height: ficha.height + 14
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillRule: ShapePath.OddEvenFill
            fillGradient: LinearGradient {
                x1: 0; y1: 0
                x2: ficha.width + 14; y2: 0
                GradientStop { position: 0; color: "#b79cfe" }
                GradientStop { position: 0.55; color: "#e99794" }
                GradientStop { position: 1; color: "#fe9565" }
            }
            PathSvg {
                path: ficha.rectRedondo(0, 0, ficha.width + 14, ficha.height + 14, ficha.radio + 7)
                    + " " + ficha.rectRedondo(3, 3, ficha.width + 8, ficha.height + 8, ficha.radio + 4)
            }
        }
    }

    // Punto de app abierta: 4 × 4, blanco, 7 px por debajo de la ficha
    Rectangle {
        visible: ficha.abierta
        width: 4
        height: 4
        radius: 2
        color: "white"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 3
    }

    MouseArea {
        id: area
        property bool arrastre: false
        property point inicio

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton

        onPressed: (m) => { arrastre = false; inicio = Qt.point(m.x, m.y) }
        onPositionChanged: (m) => {
            if (!pressed || !ficha.arrastrable || !(m.buttons & Qt.LeftButton))
                return
            if (!arrastre && Math.abs(m.x - inicio.x) + Math.abs(m.y - inicio.y) > 8)
                arrastre = true
            if (arrastre)
                ficha.arrastrando(m.x, m.y)
        }
        onReleased: {
            if (arrastre)
                ficha.soltada()
        }
        onClicked: (m) => {
            if (arrastre)
                return
            if (m.button === Qt.RightButton)
                ficha.pedirMenu(m.x, m.y)
            else
                ficha.clic()
        }
        // Táctil: mantener presionado abre el menú
        onPressAndHold: (m) => {
            if (!arrastre)
                ficha.pedirMenu(m.x, m.y)
        }
    }

    Keys.onPressed: (e) => {
        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
            if (ficha.moviendo)
                ficha.soltada()
            else
                ficha.clic()
            e.accepted = true
        } else if (e.key === Qt.Key_Menu || (e.key === Qt.Key_F10 && (e.modifiers & Qt.ShiftModifier))) {
            ficha.pedirMenu(ficha.width / 2, ficha.height / 2)
            e.accepted = true
        } else {
            ficha.tecla(e)
        }
    }
}
