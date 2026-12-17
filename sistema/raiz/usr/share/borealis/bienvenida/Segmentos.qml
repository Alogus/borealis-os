// Conoce: 4 segmentos de 120 × 6. El degradado recorre los 4 como un solo conjunto (cada segmento
// muestra su parte); el actual se llena en 450 ms.
import QtQuick

Row {
    id: segmentos
    property int actual: 0
    spacing: 8
    Repeater {
        model: 4
        Rectangle {
            id: seg
            required property int index
            width: 120
            height: 6
            radius: 3
            color: Qt.rgba(1, 1, 1, 0.2)
            clip: true
            Item {
                id: lleno
                height: 6
                width: seg.index + 1 < segmentos.actual ? 120 : 0
                clip: true
                Rectangle {
                    x: -seg.index * 128
                    width: 504
                    height: 6
                    radius: 3
                    gradient: Degradado {}
                }
                NumberAnimation on width {
                    id: llenar
                    running: false
                    from: 0
                    to: 120
                    duration: bv.ms(450)
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1]
                }
            }
            Component.onCompleted: if (index + 1 === segmentos.actual) llenar.start()
            Connections {
                target: segmentos
                function onActualChanged() {
                    if (seg.index + 1 === segmentos.actual) llenar.restart()
                    else { llenar.stop(); lleno.width = seg.index + 1 < segmentos.actual ? 120 : 0 }
                }
            }
        }
    }
}
