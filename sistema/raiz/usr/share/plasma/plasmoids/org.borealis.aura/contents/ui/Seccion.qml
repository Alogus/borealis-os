// Una sección de Aura ampliada: al abrir sube 12 px y aparece (300 ms, curva de entrada)
// después de su retraso; al cerrar se desvanece con las demás (120 ms).
import QtQuick

Item {
    id: seccion

    property bool mostrar: false
    property int retraso: 160
    property bool sinMovimiento: false

    opacity: 0
    transform: Translate { id: desplazamiento; y: 12 }

    onMostrarChanged: {
        if (mostrar) {
            salir.stop()
            entrar.start()
        } else {
            entrar.stop()
            salir.start()
        }
    }

    SequentialAnimation {
        id: entrar
        PauseAnimation { duration: seccion.sinMovimiento ? 0 : seccion.retraso }
        ParallelAnimation {
            NumberAnimation {
                target: seccion; property: "opacity"; to: 1
                duration: seccion.sinMovimiento ? 160 : 300
                easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1]
            }
            NumberAnimation {
                target: desplazamiento; property: "y"; to: 0
                duration: seccion.sinMovimiento ? 0 : 300
                easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1]
            }
        }
    }
    SequentialAnimation {
        id: salir
        NumberAnimation { target: seccion; property: "opacity"; to: 0; duration: 120 }
        PropertyAction { target: desplazamiento; property: "y"; value: 12 }
    }
}
