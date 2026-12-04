/*
 * Vista rápida ("Espacio", ficha § 3; prototipo #quick): el archivo grande sobre un velo (Night 72 %,
 * con lo de atrás desenfocado), sin abrir ninguna app. Caja de hasta 760 × 428, radio 18, sombra
 * 0 28 70 negro 60 %; entra en 260 ms. 🆕 Prueba de Andrés (2026-12-04, para diseño): caja de hasta
 * 86 % × 78 % de la ventana, sombra más suave (negro 35 %, 14 abajo) y el ratón no toca lo de atrás. Debajo, el nombre y la ayuda. "Espacio" o "Esc" cierran;
 * "Enter" abre en su app; clic cierra.
 */
import QtQuick
import Borealis.Texto
import QtQuick.Effects
import org.kde.kirigami as Kirigami
import "formato.js" as Formato

Item {
    id: vista
    property var datos: null
    signal cerrar()
    signal abrirEnApp()

    anchors.fill: parent
    visible: false
    z: 250

    function mostrar(d) {
        datos = d
        visible = true
        entrada.restart()
        forceActiveFocus()
    }
    function ocultar() {
        if (!visible)
            return
        visible = false
        cerrar()
    }

    Keys.onPressed: (e) => {
        if (e.key === Qt.Key_Space || e.key === Qt.Key_Escape)
            ocultar()
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
            ocultar()
            abrirEnApp()
        }
        e.accepted = true
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.72)
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        hoverEnabled: true             // el ratón encima no enciende nada de lo que está detrás
        onClicked: vista.ocultar()
        onWheel: {}
    }

    Column {
        anchors.centerIn: parent
        spacing: 14
        Item {
            id: caja
            anchors.horizontalCenter: parent.horizontalCenter
            readonly property real maxAncho: Math.round(vista.width * 0.86)
            readonly property real maxAlto: Math.round(vista.height * 0.78) - 60     // deja aire para el nombre
            // Fotos y videos: la caja toma la forma de la imagen; lo demás, su icono en grande
            readonly property bool conImagen: grande.status === Image.Ready
            width: conImagen ? Math.min(maxAncho, maxAlto * grande.implicitWidth / Math.max(1, grande.implicitHeight)) : maxAncho
            height: conImagen ? width * grande.implicitHeight / Math.max(1, grande.implicitWidth) : maxAlto
            Rectangle {
                id: fondo
                anchors.fill: parent
                radius: 18
                color: "#2a2430"
                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: Qt.rgba(0, 0, 0, 0.35)
                    shadowBlur: 0.8
                    shadowVerticalOffset: 14
                }
            }
            Kirigami.Icon {
                anchors.centerIn: parent
                visible: !caja.conImagen
                width: 110
                height: 110
                source: vista.datos ? vista.datos.icono : ""
                fallback: vista.datos ? vista.datos.iconoRespaldo : "unknown"
            }
            Image {
                id: grande
                anchors.fill: parent
                visible: caja.conImagen
                asynchronous: true
                fillMode: Image.PreserveAspectFit
                sourceSize: Qt.size(2560, 1600)
                // Fotos: el archivo mismo; videos: su miniatura grande
                source: !vista.visible || !vista.datos || !vista.datos.miniatura ? ""
                      : vista.datos.icono.indexOf("video") === 0 ? "image://miniatura/" + encodeURIComponent(vista.datos.ruta)
                      : acciones.urlDe(vista.datos.ruta)
                layer.enabled: visible
                layer.effect: MultiEffect { maskEnabled: true; maskSource: mascara }
            }
            Rectangle { id: mascara; anchors.fill: parent; radius: 18; visible: false; layer.enabled: true }
            ParallelAnimation {
                id: entrada
                NumberAnimation { target: caja; property: "opacity"; from: 0; to: 1; duration: 260; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
                NumberAnimation { target: caja; property: "scale"; from: 0.94; to: 1; duration: 260; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(implicitWidth, vista.width * 0.8)
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideMiddle
            text: vista.datos ? vista.datos.nombre : ""
            font.family: "Montserrat"
            font.pixelSize: 15
            font.weight: Grosor.titulo
            color: "white"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            font.family: "Montserrat"
            font.weight: Grosor.contenido
            font.pixelSize: 13
            color: Qt.rgba(1, 1, 1, 0.7)
            text: {
                const d = vista.datos
                if (!d)
                    return ""
                if (caja.conImagen)
                    return '"Espacio" o "Esc" cierran · "Enter" abre en su app'
                const tam = !d.carpeta && d.tieneDetalles && d.tamano >= 0 ? " · " + Formato.tamano(d.tamano) : ""
                return d.tipo + tam + ' · "Espacio" o "Esc" cierran'
            }
        }
    }
}
