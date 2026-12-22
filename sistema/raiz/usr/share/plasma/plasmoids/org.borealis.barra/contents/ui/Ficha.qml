/*
 * Borealis OS · Una ficha de la Barra: app fijada, app abierta sin fijar o el "+".
 * Medidas y estados: docs/fichas/os-barra.md (v2) § 3 y § 4.
 * Normal: 46 × 46, radio 14 · Compacto: 38 × 38, radio 12 (zona de toque de 44).
 */
import QtQuick
import Borealis.Texto
import QtQuick.Shapes

Item {
    id: ficha

    property int lado: 46
    property bool circular: false           // forma Circular: fichas redondas
    readonly property real radio: circular ? lado / 2 : (lado >= 46 ? 14 : 12)
    property string nombre
    property string nombreLector: nombre
    property var icono
    property string appId: ""               // id de la app: con él se aplican las reglas de iconos de terceros
    property bool abierta: false
    property bool alFrente: false      // su ventana está al frente: raya de 16 × 4
    property real fondo: 0.09          // fijada 9 % · abierta sin fijar 6 %
    property bool punteada: false      // el "+"
    property bool moviendo: false      // "Mover": la ficha lleva el aro mientras viaja
    property bool arrastrable: false
    property real avance: -1           // aro de avance (Conoce Borealis): 0 a 1; -1 = sin aro
    // Mismo aro con ratón y con teclado
    readonly property bool resaltada: area.containsMouse || activeFocus || moviendo
    readonly property bool ratonEncima: area.containsMouse

    signal clic()
    signal pedirMenu(real x, real y)
    signal tecla(var evento)
    signal arrastrando(real x, real y)
    signal soltada()

    width: lado
    height: lado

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

    // Fondo (ficha os-iconos-terceros § 1): las apps de terceros van sin caja; la caja aparece con
    // el ratón encima o el foco (blanco 9 %) y se queda solo si el icono la necesita.
    // Apps de Borealis: igual que las de terceros (paso de iconos). Sin app: su caja (#26212B encima).
    Rectangle {
        anchors.fill: parent
        radius: ficha.radio
        color: ficha.punteada ? (ficha.resaltada ? "#26212b" : "transparent")
             : !ficha.appId ? (ficha.resaltada ? "#26212b" : Qt.rgba(1, 1, 1, ficha.fondo))
             : ficha.resaltada ? Qt.rgba(1, 1, 1, Math.max(0.09, iconoApp.alfaCaja))
             : iconoApp.cajaFija ? Qt.rgba(1, 1, 1, iconoApp.alfaCaja)
             : "transparent"
    }

    // Borde punteado del "+": 1.5 px, blanco 34 %
    Shape {
        anchors.fill: parent
        visible: ficha.punteada && !ficha.resaltada
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: Qt.rgba(1, 1, 1, 0.34)
            strokeWidth: 1.5
            strokeStyle: ShapePath.DashLine
            dashPattern: [3, 2.5]
            fillColor: "transparent"
            PathSvg { path: ficha.rectRedondo(0.75, 0.75, ficha.lado - 1.5, ficha.lado - 1.5, ficha.radio - 0.75) }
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
            strokeColor: Qt.rgba(1, 1, 1, 0.74)
            strokeWidth: 1.8
            capStyle: ShapePath.RoundCap
            fillColor: "transparent"
            PathSvg { path: "M10 4.2 L10 15.8 M4.2 10 L15.8 10" }
        }
    }

    // Icono de la app, tal como viene, sin recolorear (terceros: 38, Compacto 32, sin caja)
    IconoApp {
        id: iconoApp
        visible: !ficha.punteada
        anchors.centerIn: parent
        appId: ficha.appId
        icono: ficha.icono
        nombre: ficha.nombre
        tamanoFicha: ficha.lado
        objetivo: ficha.lado >= 46 ? 38 : 32
        tamanoPropia: ficha.lado >= 46 ? 28 : 24
    }

    // Aro de avance (ficha os-bienvenida § 9): anillo de 3 px alrededor del icono, fondo blanco 15 %;
    // el tramo hecho en el color base de la mezcla, desde arriba y en sentido horario
    Shape {
        visible: ficha.avance >= 0
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: Qt.rgba(1, 1, 1, 0.15)
            strokeWidth: 3
            fillColor: "transparent"
            PathAngleArc {
                centerX: ficha.lado / 2
                centerY: ficha.lado / 2
                radiusX: ficha.lado / 2 - 2.5
                radiusY: ficha.lado / 2 - 2.5
                startAngle: 0
                sweepAngle: 360
            }
        }
        ShapePath {
            strokeColor: ficha.avance > 0 ? Tema.base : "transparent"
            strokeWidth: 3
            capStyle: ShapePath.RoundCap
            fillColor: "transparent"
            PathAngleArc {
                centerX: ficha.lado / 2
                centerY: ficha.lado / 2
                radiusX: ficha.lado / 2 - 2.5
                radiusY: ficha.lado / 2 - 2.5
                startAngle: -90
                sweepAngle: 360 * Math.max(0, ficha.avance)
            }
        }
    }

    // Aro: degradado Borealis, 3 px como borde real, 3 px de aire, radio de la pieza + 6
    Shape {
        visible: ficha.resaltada
        x: -6
        y: -6
        width: ficha.lado + 12
        height: ficha.lado + 12
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillRule: ShapePath.OddEvenFill
            fillGradient: LinearGradient {
                x1: 0; y1: 0
                x2: ficha.lado + 12; y2: 0
                GradientStop { position: 0; color: Tema.uno }
                GradientStop { position: 0.55; color: Tema.medio }
                GradientStop { position: 1; color: Tema.dos }
            }
            PathSvg {
                path: ficha.rectRedondo(0, 0, ficha.lado + 12, ficha.lado + 12, ficha.radio + 6)
                    + " " + ficha.rectRedondo(3, 3, ficha.lado + 6, ficha.lado + 6, ficha.radio + 3)
            }
        }
    }

    // App abierta: punto de 4 × 4 dentro de la ficha, abajo (para que no se salga de la
    // pantalla cuando Plasma pega la Barra al borde). Ventana al frente: raya de 16 × 4.
    Rectangle {
        visible: ficha.abierta
        width: ficha.alFrente ? 16 : 4
        height: 4
        radius: 2
        color: "white"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 3
        Behavior on width {
            NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
        }
    }

    MouseArea {
        id: area
        property bool arrastre: false
        property point inicio

        anchors.fill: parent
        // Nada que se toque mide menos de 44
        anchors.margins: ficha.lado < 44 ? -(44 - ficha.lado) / 2 : 0
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton

        onPressed: (m) => { arrastre = false; inicio = Qt.point(m.x, m.y) }
        onPositionChanged: (m) => {
            if (!pressed || !ficha.arrastrable || !(m.buttons & Qt.LeftButton))
                return
            if (!arrastre && Math.abs(m.x - inicio.x) + Math.abs(m.y - inicio.y) > 8)
                arrastre = true
            if (arrastre) {
                const p = area.mapToItem(ficha, m.x, m.y)
                ficha.arrastrando(p.x, p.y)
            }
        }
        onReleased: {
            if (arrastre)
                ficha.soltada()
        }
        onClicked: (m) => {
            if (arrastre)
                return
            const p = area.mapToItem(ficha, m.x, m.y)
            if (m.button === Qt.RightButton)
                ficha.pedirMenu(p.x, p.y)
            else
                ficha.clic()
        }
        // Táctil: mantener presionado abre el menú
        onPressAndHold: (m) => {
            if (!arrastre) {
                const p = area.mapToItem(ficha, m.x, m.y)
                ficha.pedirMenu(p.x, p.y)
            }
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
