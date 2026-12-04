/*
 * Borealis OS · Reproductor en miniatura (ficha os-aura v2 § 7).
 * Clic en Aura con música: cuelga al pie de Aura (debajo en el escritorio; encima de la Barra a
 * 12 px). Carátula, título, artista, salida, línea con tiempo y tiempo restante, controles.
 * Se arrastra por su tirador (o por cualquier parte que no sea un botón) y se queda donde se suelta.
 * "–" vuelve a Aura y la deja en el canal de música; "×" lo cierra. Nunca toma el foco.
 */
import QtQuick
import Borealis.Texto
import org.kde.kirigami as Kirigami

Item {
    id: rep

    property var aura
    property bool haciaArriba: false
    property bool mostrar: false
    signal arrastra(real dx, real dy)

    width: 360
    height: columna.implicitHeight + 32
    function medir() {
        columna.forceLayout()
        return height
    }

    opacity: mostrar ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 180 } }
    transform: Translate {
        y: rep.mostrar ? 0 : (rep.haciaArriba ? 8 : -8)
        Behavior on y { NumberAnimation { duration: 300; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
    }

    Rectangle {
        anchors.fill: parent
        radius: 24
        color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.94)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.14)
    }

    // Arrastrar: se mueve la ventana lo mismo que se movió el ratón
    MouseArea {
        id: arrastre
        anchors.fill: parent
        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        property real px: 0
        property real py: 0
        onPressed: mouse => { px = mouse.x; py = mouse.y }
        onPositionChanged: mouse => { if (pressed) rep.arrastra(mouse.x - px, mouse.y - py) }
    }

    // Tirador
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 6
        width: 36
        height: 4
        radius: 2
        color: Qt.rgba(1, 1, 1, 0.25)
    }

    component BotonRedondo: Item {
        id: br
        property string camino
        property string nombre
        property bool blanco: false
        property int lado: 28
        property int tamanoIcono: 14
        property bool trazo: false
        signal clic()
        width: lado
        height: lado
        Accessible.role: Accessible.Button
        Accessible.name: nombre
        Accessible.onPressAction: clic()
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: br.blanco ? "white" : zonaBr.containsMouse ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(1, 1, 1, 0.08)
        }
        Icono {
            anchors.centerIn: parent
            tamano: br.tamanoIcono
            relleno: !br.trazo
            camino: br.camino
            color: br.blanco ? "#171519" : "white"
        }
        MouseArea {
            id: zonaBr
            anchors.fill: parent
            hoverEnabled: true
            onClicked: br.clic()
        }
    }

    // "–" a Aura · "×" cerrar
    BotonRedondo {
        anchors.right: parent.right
        anchors.rightMargin: 46
        y: 12
        trazo: true
        nombre: "Minimizar en Aura"
        camino: "M6 12h12"
        onClic: rep.aura.minimizarReproductor()
    }
    BotonRedondo {
        anchors.right: parent.right
        anchors.rightMargin: 12
        y: 12
        trazo: true
        nombre: "Cerrar"
        camino: "M6.5 6.5l11 11M17.5 6.5l-11 11"
        onClic: rep.aura.cerrarReproductor()
    }

    Column {
        id: columna
        x: 16
        y: 16
        width: parent.width - 32
        spacing: 0

        Item { width: 1; height: 6 }
        Row {
            spacing: 14
            // Carátula 72, radio 16 (sin carátula: el degradado Lily)
            Rectangle {
                width: 72
                height: 72
                radius: 16
                clip: true
                gradient: Gradient {
                    GradientStop { position: 0; color: "#b79cfe" }
                    GradientStop { position: 0.6; color: "#5a4a78" }
                    GradientStop { position: 1; color: "#171519" }
                }
                Image {
                    id: caratula
                    anchors.fill: parent
                    source: rep.aura.reproductor ? (rep.aura.reproductor.artUrl || "") : ""
                    fillMode: Image.PreserveAspectCrop
                    visible: status === Image.Ready
                    asynchronous: true
                    layer.enabled: false
                }
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: columna.width - 72 - 14 - 64
                spacing: 4
                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: rep.aura.cancion
                    font.family: "Montserrat"
                    font.pixelSize: 16
                    font.weight: Grosor.titulo
                    color: "white"
                }
                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: rep.aura.artista
                    font.family: "Montserrat"
                    font.pixelSize: 13
                    font.weight: Grosor.contenido
                    color: Qt.rgba(1, 1, 1, 0.7)
                }
                Text {
                    topPadding: 2
                    width: parent.width
                    elide: Text.ElideRight
                    text: "Música" + (rep.aura.reproductor && rep.aura.reproductor.identity ? " · " + rep.aura.reproductor.identity : "")
                    font.family: "Montserrat"
                    font.pixelSize: 12
                    font.weight: Grosor.contenido
                    color: Qt.rgba(1, 1, 1, 0.5)
                }
            }
        }

        // Línea con tiempo y tiempo restante
        Item { width: 1; height: 14 }
        Rectangle {
            width: columna.width
            height: 4
            radius: 2
            color: Qt.rgba(1, 1, 1, 0.18)
            Rectangle {
                width: rep.aura.duracion > 0 ? parent.width * rep.aura.posicion / rep.aura.duracion : 0
                height: parent.height
                radius: 2
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#b79cfe" }
                    GradientStop { position: 0.55; color: "#e99794" }
                    GradientStop { position: 1; color: "#fe9565" }
                }
            }
        }
        Item { width: 1; height: 6 }
        Item {
            width: columna.width
            height: tiempoYa.implicitHeight
            Text {
                id: tiempoYa
                text: rep.aura.minutos(rep.aura.posicion)
                font.family: "Montserrat"
                font.features: { "tnum": 1 }
                font.pixelSize: 11
                font.weight: Grosor.contenido
                color: Qt.rgba(1, 1, 1, 0.6)
            }
            Text {
                anchors.right: parent.right
                text: "-" + rep.aura.minutos(rep.aura.duracion - rep.aura.posicion)
                font.family: "Montserrat"
                font.features: { "tnum": 1 }
                font.pixelSize: 11
                font.weight: Grosor.contenido
                color: Qt.rgba(1, 1, 1, 0.6)
            }
        }

        // Controles: anterior · pausa (blanco) · siguiente
        Item { width: 1; height: 8 }
        Item {
            width: columna.width
            height: 42
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 14
                BotonRedondo {
                    lado: 42
                    tamanoIcono: 16
                    nombre: "Anterior"
                    camino: "M18 6.4v11.2a.8.8 0 0 1-1.2.7l-8.4-5.6a.8.8 0 0 1 0-1.4l8.4-5.6a.8.8 0 0 1 1.2.7z M5.6 6h1.8v12H5.6z"
                    onClic: rep.aura.musica("anterior")
                }
                BotonRedondo {
                    lado: 42
                    tamanoIcono: 18
                    blanco: true
                    nombre: rep.aura.suena ? "Pausar" : "Reproducir"
                    camino: rep.aura.suena ? "M8 5.5h2.4v13H8zM13.6 5.5H16v13h-2.4z" : "M8 5.4v13.2l10.5-6.6z"
                    onClic: rep.aura.musica("pausa")
                }
                BotonRedondo {
                    lado: 42
                    tamanoIcono: 16
                    nombre: "Siguiente"
                    camino: "M6 6.4v11.2a.8.8 0 0 0 1.2.7l8.4-5.6a.8.8 0 0 0 0-1.4L7.2 5.7A.8.8 0 0 0 6 6.4z M16.6 6h1.8v12h-1.8z"
                    onClic: rep.aura.musica("siguiente")
                }
            }
        }
    }
}
