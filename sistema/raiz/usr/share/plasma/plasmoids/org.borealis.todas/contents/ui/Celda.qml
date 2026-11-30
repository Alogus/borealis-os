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
    property bool circular: false           // forma Circular
    property bool conCheck: false           // modo fijar: ya está en la Barra
    property bool arrastrable: true         // en el modo fijar el clic ya fija: sin arrastre
    readonly property real radio: circular ? ficha / 2 : ficha * 0.28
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

        // Fondo (ficha os-iconos-terceros § 1): terceros sin caja; aparece con el ratón encima o el
        // foco (blanco 9 %) y se queda solo si el icono la necesita. Apps de Borealis: su caja de siempre.
        Rectangle {
            anchors.fill: parent
            radius: celda.radio
            visible: !celda.esTv
            color: iconoCelda.propia || !iconoCelda.appId ? (celda.encendida ? "#3c3448" : Qt.rgba(1, 1, 1, 0.08))
                 : celda.encendida ? Qt.rgba(1, 1, 1, Math.max(0.09, iconoCelda.alfaCaja))
                 : iconoCelda.cajaFija ? Qt.rgba(1, 1, 1, iconoCelda.alfaCaja)
                 : "transparent"
        }
        // Modo TV: lugar reservado, borde punteado y todo tenue
        Rectangle {
            anchors.fill: parent
            visible: celda.esTv
            radius: celda.radio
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
        // Icono de la app (terceros: 56 en la ficha de 64, sin caja; Borealis: 36 en su caja)
        IconoApp {
            id: iconoCelda
            visible: !celda.esTv
            anchors.centerIn: parent
            appId: celda.app && !celda.esTv ? String(celda.app.id || "") : ""
            icono: celda.app ? celda.app.icono : ""
            nombre: celda.app ? String(celda.app.nombre || "") : ""
            tamanoFicha: celda.ficha
            objetivo: Math.round(celda.ficha * 56 / 64)
            tamanoPropia: Math.round(celda.ficha * 36 / 64)
        }
        Aro { visible: celda.encendida; radio: celda.radio; aire: 4 }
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

    // Check (modo fijar): círculo de 24 en Lily, arriba a la derecha de la ficha, con borde oscuro
    Rectangle {
        visible: celda.conCheck
        x: caja.x + caja.width - 18
        y: caja.y - 6
        width: 24
        height: 24
        radius: 12
        color: "#b79cfe"
        border.width: 3
        border.color: "#231f28"
        Icono {
            anchors.centerIn: parent
            tamano: 14
            grosor: 3
            color: "#171519"
            caminos: [{ d: "M5 12.5l4.5 4.5L19 7.5" }]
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
        drag.target: celda.arrastrable ? arrastre : null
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
