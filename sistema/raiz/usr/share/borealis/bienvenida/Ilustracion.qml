// Ilustraciones Borealis de los pasos 4 y 5 (trazo del degradado y brillo suave detrás):
// "wifi": las ondas se encienden una tras otra (2,4 s) · "candado": escudo con candado
import QtQuick
import QtQuick.Shapes

Item {
    id: ilu
    property string tipo: "wifi"
    width: 84
    height: 84

    // Brillo Peach que respira (2,6 s)
    Shape {
        x: -18
        y: -18
        width: 120
        height: 120
        transformOrigin: Item.Center
        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: 60; centerY: 60; centerRadius: 60
                focalX: 60; focalY: 60
                GradientStop { position: 0; color: Qt.rgba(233 / 255, 151 / 255, 148 / 255, 0.32) }
                GradientStop { position: 0.68; color: "transparent" }
            }
            PathSvg { path: "M0 60a60 60 0 1 0 120 0a60 60 0 1 0 -120 0z" }
        }
        SequentialAnimation on opacity {
            running: !bv.reducir
            loops: Animation.Infinite
            NumberAnimation { from: 0.75; to: 1; duration: 1300; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1; to: 0.75; duration: 1300; easing.type: Easing.InOutSine }
        }
        SequentialAnimation on scale {
            running: !bv.reducir
            loops: Animation.Infinite
            NumberAnimation { from: 1; to: 1.04; duration: 1300; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1.04; to: 1; duration: 1300; easing.type: Easing.InOutSine }
        }
    }

    Item {
        x: 4
        y: 4
        width: 76
        height: 76
        Repeater {
            model: ilu.tipo === "wifi"
                   ? [["M18 33a8.5 8.5 0 0 1 12 0", 0], ["M12 26a17 17 0 0 1 24 0", 300], ["M6 19a26 26 0 0 1 36 0", 600]]
                   : [["M18.5 23v-3a5.5 5.5 0 0 1 11 0v3", 0]]
            TrazoDegradado {
                id: onda
                required property var modelData
                trazo: modelData[0]
                opacity: bv.reducir ? 1 : 0.35
                // Se enciende al 40 % de cada vuelta de 2,4 s, con su retraso
                SequentialAnimation {
                    running: !bv.reducir
                    loops: Animation.Infinite
                    PauseAnimation { duration: onda.modelData[1] }
                    SequentialAnimation {
                        loops: Animation.Infinite
                        NumberAnimation { target: onda; property: "opacity"; from: 0.35; to: 1; duration: 960; easing.type: Easing.InOutQuad }
                        NumberAnimation { target: onda; property: "opacity"; from: 1; to: 0.35; duration: 1440; easing.type: Easing.InOutQuad }
                    }
                }
            }
        }
        // Wi‑Fi: el punto (Melon)
        Rectangle {
            visible: ilu.tipo === "wifi"
            x: (24 - 1.6) * 76 / 48
            y: (39 - 1.6) * 76 / 48
            width: 3.2 * 76 / 48
            height: width
            radius: width / 2
            color: "#FE9565"
        }
        // Candado: escudo, cuerpo y ojo de la llave
        TrazoDegradado {
            visible: ilu.tipo === "candado"
            trazo: "M24 5l15 6v11c0 9.5-6.2 17.5-15 21-8.8-3.5-15-11.5-15-21V11z"
                 + "M19 23h10a2.5 2.5 0 0 1 2.5 2.5v5.5a2.5 2.5 0 0 1-2.5 2.5h-10a2.5 2.5 0 0 1-2.5-2.5v-5.5a2.5 2.5 0 0 1 2.5-2.5z"
                 + "M24 27.5v2.5"
        }
    }
}
