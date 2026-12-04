/*
 * Menú del clic derecho (prototipo #menu): mín. 220, radio 20, #2A2430, borde blanco 14 %, sombra
 * 0 18 40 negro 55 %, relleno 8; filas de 38 (radio 19, 600/14), encima #3C3448; atajo a la derecha
 * en 12 al 50 %; líneas blanco 12 %; lo delicado en Melon. Entra en 180 ms (0,94 → 1).
 * Entradas: { t: "Copiar", atajo: "Ctrl C", hacer: function () {…}, cuidado: true } o { linea: true }.
 * v1.2 (menú Ver): { icono: "<camino>", punto: true } pone el icono a la izquierda y un punto del énfasis
 * en la elegida; { nota: "…" } es una línea de ayuda (12, blanco 55 %) que no se elige.
 * Flechas, "Enter" y "Esc"; clic fuera cierra.
 */
import QtQuick
import Borealis.Texto
import QtQuick.Effects

Item {
    id: menu
    property var entradas: []
    property int actual: -1
    property color acento: "#b79cfe"
    signal cerrado()

    anchors.fill: parent
    visible: false
    z: 300

    function abrir(lista, x, y) {
        entradas = lista.filter((e, i, a) => !(e.linea && (i === 0 || i === a.length - 1 || a[i - 1].linea)))
        actualInicial = entradas.findIndex(e => e.punto)
        ancho = medirAncho(entradas)
        actual = -1
        if (actualInicial >= 0)
            actual = actualInicial
        visible = true
        caja.x = Math.round(Math.max(8, Math.min(x, width - caja.width - 8)))
        caja.y = Math.round(y + caja.height + 8 <= height ? y : Math.max(8, y - caja.height))
        entrada.restart()
        teclado.forceActiveFocus()
    }
    function cerrar() {
        if (!visible)
            return
        visible = false
        cerrado()
    }
    function elegir(i) {
        const e = entradas[i]
        if (!e || e.linea || e.nota)
            return
        cerrar()
        e.hacer()
    }
    function mover(paso) {
        let i = actual
        for (let n = 0; n < entradas.length; ++n) {
            i = (i + paso + entradas.length) % entradas.length
            if (!entradas[i].linea && !entradas[i].nota) {
                actual = i
                return
            }
        }
    }

    // Clic fuera: cierra (y ese clic no hace nada más)
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: menu.cerrar()
        onWheel: menu.cerrar()
    }

    Item {
        id: teclado
        focus: true
        Keys.onPressed: (e) => {
            if (e.key === Qt.Key_Escape) menu.cerrar()
            else if (e.key === Qt.Key_Down) menu.mover(1)
            else if (e.key === Qt.Key_Up) menu.mover(-1)
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) menu.elegir(menu.actual)
            e.accepted = true
        }
    }

    // La sombra va en una pieza aparte, detrás: el menú mismo no se vuelve imagen y queda nítido
    Rectangle {
        x: caja.x
        y: caja.y
        width: caja.width
        height: caja.height
        radius: 20
        color: "#2a2430"
        opacity: caja.opacity
        scale: caja.scale
        transformOrigin: Item.TopLeft
        layer.enabled: menu.visible
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.55)
            shadowBlur: 1
            shadowVerticalOffset: 18
        }
    }
    Rectangle {
        id: caja
        width: Math.round(Math.max(220, menu.ancho + 16))
        height: columna.height + 16
        radius: 20
        color: "#2a2430"
        border.color: Qt.rgba(1, 1, 1, 0.14)
        transformOrigin: Item.TopLeft
        ParallelAnimation {
            id: entrada
            NumberAnimation { target: caja; property: "opacity"; from: 0; to: 1; duration: 180; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
            NumberAnimation { target: caja; property: "scale"; from: 0.94; to: 1; duration: 180; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
        }
        Column {
            id: columna
            x: 8
            y: 8
            width: caja.width - 16
            Repeater {
                model: menu.entradas
                delegate: Item {
                    id: fila
                    required property var modelData
                    required property int index
                    width: columna.width
                    height: modelData.linea ? 13 : modelData.nota ? 30 : 38
                    Rectangle {
                        visible: !!fila.modelData.linea
                        x: 10
                        width: parent.width - 20
                        height: 1
                        anchors.verticalCenter: parent.verticalCenter
                        color: Qt.rgba(1, 1, 1, 0.12)
                    }
                    Text {
                        visible: !!fila.modelData.nota
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: fila.modelData.nota || ""
                        font.family: "Montserrat"
                        font.pixelSize: 12
                        font.weight: Grosor.contenido
                        color: Qt.rgba(1, 1, 1, 0.55)
                    }
                    Rectangle {
                        visible: !fila.modelData.linea && !fila.modelData.nota
                        anchors.fill: parent
                        radius: 19
                        color: menu.actual === fila.index ? "#3c3448" : "transparent"
                        Icono {
                            visible: !!fila.modelData.icono
                            x: 14
                            anchors.verticalCenter: parent.verticalCenter
                            camino: fila.modelData.icono || ""
                            lado: 18
                            trazo: 1.7
                            tinta: fila.modelData.punto ? menu.acento : Qt.rgba(1, 1, 1, 0.75)
                        }
                        Text {
                            id: textoFila
                            x: fila.modelData.icono ? 42 : 14
                            anchors.verticalCenter: parent.verticalCenter
                            text: fila.modelData.t || ""
                            font.family: "Montserrat"
                            font.pixelSize: 14
                            font.weight: Grosor.contenido
                            color: fila.modelData.cuidado ? "#fe9565" : "white"
                        }
                        Text {
                            id: atajo
                            anchors.right: parent.right
                            anchors.rightMargin: 14
                            anchors.verticalCenter: parent.verticalCenter
                            text: fila.modelData.atajo || ""
                            font.family: "Montserrat"
                            font.pixelSize: 12
                            font.weight: Grosor.contenido
                            color: Qt.rgba(1, 1, 1, 0.5)
                        }
                        Rectangle {
                            visible: !!fila.modelData.punto
                            anchors.right: parent.right
                            anchors.rightMargin: 14
                            anchors.verticalCenter: parent.verticalCenter
                            width: 8
                            height: 8
                            radius: 4
                            color: menu.acento
                        }
                        HoverHandler { onHoveredChanged: if (hovered) menu.actual = fila.index }
                        TapHandler { onTapped: menu.elegir(fila.index) }
                    }
                }
            }
        }
        MouseArea {
            // Los clics dentro de la caja no cierran el menú
            anchors.fill: parent
            z: -1
            acceptedButtons: Qt.AllButtons
        }
    }
    // El ancho lo pone la fila más larga
    property real ancho: 0
    property int actualInicial: -1
    TextMetrics { id: medir; font.family: "Montserrat"; font.weight: Grosor.contenido }
    function medirAncho(lista) {
        let m = 0
        for (const e of lista) {
            if (e.linea)
                continue
            if (e.nota) {
                medir.font.pixelSize = 12
                medir.text = e.nota
                m = Math.max(m, medir.advanceWidth + 28)
                continue
            }
            medir.font.pixelSize = 14
            medir.text = e.t
            let w = medir.advanceWidth + 28 + (e.icono ? 28 : 0) + (e.punto !== undefined ? 22 : 0)
            if (e.atajo) {
                medir.font.pixelSize = 12
                medir.text = e.atajo
                w += medir.advanceWidth + 24
            }
            m = Math.max(m, w)
        }
        return m
    }
}
