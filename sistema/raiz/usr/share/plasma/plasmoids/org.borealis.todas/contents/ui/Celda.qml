/*
 * Borealis OS · Una celda de Todas las apps (ficha os-todas-las-apps v2 § 4; prototipo manda).
 * Ficha de 64 (radio = 0.28 × ficha), fondo blanco 8 %; nombre 14/600 blanco 74 % a 8 px.
 * Ratón encima o foco: ficha #3C3448, nombre 14/700 blanco y el mismo aro (prototipo: 4 px de aire).
 * Las apps de terceros muestran su propio icono, tal como viene, a 36 px.
 */
import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: celda
    property var app                       // { id, nombre, icono, ruta } · { tv: true } = Modo TV
    property int ficha: 64
    property bool atenuada: false           // vista de apps ocultas: al 55 %
    property bool resaltada: false          // la pone la cuadrícula (foco de teclado)
    property bool oculta: false             // en la búsqueda: etiqueta "oculta"
    readonly property bool esTv: !!(app && app.tv)
    readonly property bool encendida: !esTv && (area.containsMouse || resaltada)
    property url imagenArrastre: ""          // la ficha, para llevarla pegada al puntero al arrastrar
    signal abrir()
    signal pedirMenu()

    Accessible.role: Accessible.Button
    Accessible.name: esTv ? "Modo TV, pronto" : (app ? app.nombre : "")

    Item {
        id: caja
        width: celda.ficha
        height: celda.ficha
        anchors.horizontalCenter: parent.horizontalCenter
        y: 6
        opacity: celda.atenuada ? 0.55 : 1
        scale: area.pressed ? 0.96 : 1
        Behavior on scale { NumberAnimation { duration: 100 } }

        Rectangle {
            anchors.fill: parent
            radius: celda.ficha * 0.28
            visible: !celda.esTv
            color: celda.encendida ? "#3c3448" : Qt.rgba(1, 1, 1, 0.08)
        }
        // Modo TV: lugar reservado, borde punteado y todo tenue
        Rectangle {
            anchors.fill: parent
            visible: celda.esTv
            radius: celda.ficha * 0.28
            color: "transparent"
            border.width: 1.5
            border.color: Qt.rgba(1, 1, 1, 0.22)
        }
        Icono {
            visible: celda.esTv
            anchors.centerIn: parent
            tamano: 26
            color: Qt.rgba(1, 1, 1, 0.4)
            caminos: [{ d: "M4 6h16a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1zM8 21h8M12 18v3" }]
        }
        Kirigami.Icon {
            visible: !celda.esTv
            anchors.centerIn: parent
            width: Math.round(celda.ficha * 36 / 64)
            height: width
            source: celda.app ? celda.app.icono : ""
            fallback: "application-x-executable"
        }
        Aro { visible: celda.encendida; radio: celda.ficha * 0.28; aire: 4 }
        // Etiqueta "oculta" (búsqueda normal): 10/700, fondo blanco 14 %
        Rectangle {
            visible: celda.oculta
            anchors.horizontalCenter: parent.horizontalCenter
            y: -8
            width: textoOculta.implicitWidth + 14
            height: 16
            radius: 8
            color: Qt.rgba(1, 1, 1, 0.14)
            Text {
                id: textoOculta
                anchors.centerIn: parent
                text: "oculta"
                font.family: "Montserrat"
                font.pixelSize: 10
                font.weight: Font.Bold
                color: Qt.rgba(1, 1, 1, 0.8)
            }
        }
    }

    Text {
        anchors.top: caja.bottom
        anchors.topMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(implicitWidth, celda.width - 12)
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignHCenter
        text: celda.esTv ? "Modo TV · pronto" : (celda.app ? celda.app.nombre : "")
        font.family: "Montserrat"
        font.pixelSize: 14
        font.weight: celda.encendida ? Font.Bold : Font.DemiBold
        color: celda.esTv ? Qt.rgba(1, 1, 1, 0.4) : celda.encendida ? "white" : Qt.rgba(1, 1, 1, 0.74)
    }

    MouseArea {
        id: area
        x: caja.x - 6
        y: 0
        width: caja.width + 12
        height: celda.height
        enabled: !celda.esTv
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: (m) => {
            if (m.button === Qt.RightButton)
                celda.pedirMenu()
            else
                celda.abrir()
        }
        onPressAndHold: celda.pedirMenu()
        onPressed: if (celda.app && !celda.esTv) caja.grabToImage(r => celda.imagenArrastre = r.url)
        // Arrastrar la app a la Barra la fija ahí
        drag.target: arrastre
        onReleased: if (arrastre.Drag.active) arrastre.Drag.drop()
    }
    Item {
        id: arrastre
        width: 1
        height: 1
        Drag.active: area.drag.active
        Drag.dragType: Drag.Automatic
        Drag.supportedActions: Qt.CopyAction
        Drag.mimeData: celda.app && celda.app.ruta ? { "text/uri-list": "file://" + celda.app.ruta } : {}
        // La ficha va pegada al puntero hasta soltarla
        Drag.imageSource: celda.imagenArrastre
        Drag.hotSpot.x: celda.ficha / 2
        Drag.hotSpot.y: celda.ficha / 2
    }
}
