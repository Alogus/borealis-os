/*
 * Menú del clic derecho (prototipo #menu): mín. 220, radio 20, #2A2430, borde blanco 14 %, sombra
 * 0 18 40 negro 55 %, relleno 8; filas de 38 (radio 19, 600/14), encima #3C3448; atajo a la derecha
 * en 12 al 50 %; líneas blanco 12 %; lo delicado en Melon. Entra en 180 ms (0,94 → 1).
 * Entradas: { t: "Copiar", atajo: "Ctrl C", hacer: function () {…}, cuidado: true } o { linea: true }.
 * v1.2 (menú Ver): { icono: "<camino>", punto: true } pone el icono a la izquierda y un punto del énfasis
 * en la elegida; { nota: "…" } es una línea de ayuda (12, blanco 55 %) que no se elige.
 * Entrega 3 de Archivos (Abrir con):
 *  - { app: "<nombre de icono>" } pone el icono propio de una app (20) a la izquierda;
 *  - { detalle: "(predeterminada)" } va después del nombre, en 12 al 55 %;
 *  - { sub: [ …entradas… ] } es un submenú: "›" a la derecha; se abre al lado con el ratón encima,
 *    con clic o con la flecha derecha; la flecha izquierda o "Esc" lo cierran.
 *  - { apagada: true, ayuda: "…" } se ve al 40 % y no se elige.
 * Flechas, "Enter" y "Esc"; clic fuera cierra.
 */
import QtQuick
import Borealis.Texto
import QtQuick.Effects
import org.kde.kirigami as Kirigami

Item {
    id: menu
    property var entradas: []
    property int actual: -1
    property color acento: Tema.base
    signal cerrado()

    // Submenú abierto (desde la fila "desde" del menú principal)
    property var subEntradas: []
    property int subActual: -1
    property int subDesde: -1
    readonly property bool conSub: subDesde >= 0

    anchors.fill: parent
    visible: false
    z: 300

    function limpiar(lista) {
        return lista.filter((e, i, a) => !(e.linea && (i === 0 || i === a.length - 1 || a[i - 1].linea)))
    }
    function abrir(lista, x, y) {
        cerrarSub()
        entradas = limpiar(lista)
        actualInicial = entradas.findIndex(e => e.punto)
        ancho = medirAncho(entradas)
        actual = -1
        if (actualInicial >= 0)
            actual = actualInicial
        visible = true
        caja.x = Math.round(Math.max(8, Math.min(x, width - caja.width - 8)))
        caja.y = Math.round(y + caja.height + 8 <= height ? y : Math.max(8, y - caja.height))
        caja.entrar()
        teclado.forceActiveFocus()
    }
    function cerrar() {
        if (!visible)
            return
        cerrarSub()
        visible = false
        cerrado()
    }
    function elegible(e) {
        return e && !e.linea && !e.nota && !e.apagada
    }
    function elegir(i) {
        const e = entradas[i]
        if (!elegible(e))
            return
        if (e.sub) {
            abrirSub(i, true)
            return
        }
        cerrar()
        e.hacer()
    }
    function elegirSub(i) {
        const e = subEntradas[i]
        if (!elegible(e))
            return
        cerrar()
        e.hacer()
    }
    // El submenú va a la derecha de su fila (a la izquierda si no cabe), alineado con ella
    function abrirSub(i, conTeclado) {
        const e = entradas[i]
        if (!e || !e.sub) {
            cerrarSub()
            return
        }
        if (subDesde === i)
            return
        subEntradas = limpiar(e.sub)
        subAncho = medirAncho(subEntradas)
        subDesde = i
        subActual = conTeclado ? subEntradas.findIndex(x => elegible(x)) : -1
        const filaY = caja.y + 8 + caja.yDeFila(i)
        cajaSub.x = Math.round(caja.x + caja.width + cajaSub.width + 4 <= width ? caja.x + caja.width + 4
                                                                                  : Math.max(8, caja.x - cajaSub.width - 4))
        cajaSub.y = Math.round(Math.max(8, Math.min(filaY - 8, height - cajaSub.height - 8)))
        cajaSub.entrar()
    }
    function cerrarSub() {
        subDesde = -1
        subEntradas = []
        subActual = -1
    }
    function mover(lista, desde, paso) {
        let i = desde
        for (let n = 0; n < lista.length; ++n) {
            i = (i + paso + lista.length) % lista.length
            if (elegible(lista[i]))
                return i
        }
        return desde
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
            const enSub = menu.conSub && menu.subActual >= 0
            if (e.key === Qt.Key_Escape) {
                if (menu.conSub) menu.cerrarSub()
                else menu.cerrar()
            } else if (e.key === Qt.Key_Down) {
                if (enSub) menu.subActual = menu.mover(menu.subEntradas, menu.subActual, 1)
                else { menu.actual = menu.mover(menu.entradas, menu.actual, 1); menu.cerrarSub() }
            } else if (e.key === Qt.Key_Up) {
                if (enSub) menu.subActual = menu.mover(menu.subEntradas, menu.subActual, -1)
                else { menu.actual = menu.mover(menu.entradas, menu.actual, -1); menu.cerrarSub() }
            } else if (e.key === Qt.Key_Right) {
                if (!enSub && menu.entradas[menu.actual] && menu.entradas[menu.actual].sub) menu.abrirSub(menu.actual, true)
            } else if (e.key === Qt.Key_Left) {
                if (menu.conSub) menu.cerrarSub()
            } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                if (enSub) menu.elegirSub(menu.subActual)
                else menu.elegir(menu.actual)
            }
            e.accepted = true
        }
    }

    // Con el ratón: el submenú se abre al quedarse 200 ms sobre su fila
    Timer {
        id: esperaSub
        interval: 200
        property int fila: -1
        onTriggered: if (menu.actual === fila) menu.abrirSub(fila, false)
    }

    Caja {
        id: caja
        lista: menu.entradas
        actualFila: menu.actual
        anchoContenido: menu.ancho
        filaConSub: menu.subDesde
        onSobre: (i) => {
            menu.actual = i
            if (menu.entradas[i] && menu.entradas[i].sub) {
                esperaSub.fila = i
                esperaSub.restart()
            } else if (menu.conSub) {
                menu.cerrarSub()
            }
        }
        onToque: (i) => menu.elegir(i)
    }
    Caja {
        id: cajaSub
        visible: menu.conSub
        lista: menu.subEntradas
        actualFila: menu.subActual
        anchoContenido: menu.subAncho
        filaConSub: -1
        onSobre: (i) => menu.subActual = i
        onToque: (i) => menu.elegirSub(i)
    }

    // Una caja de menú (el principal y el submenú son iguales)
    component Caja: Item {
        id: cj
        property var lista: []
        property int actualFila: -1
        property real anchoContenido: 0
        property int filaConSub: -1
        signal sobre(int i)
        signal toque(int i)
        width: Math.round(Math.max(220, anchoContenido + 16))
        height: columna.height + 16
        function altoDe(e) { return e.linea ? 13 : e.nota ? 30 : 38 }
        function yDeFila(i) {
            let y = 0
            for (let k = 0; k < i && k < lista.length; ++k)
                y += altoDe(lista[k])
            return y
        }
        function entrar() { aparecer.restart() }

        // La sombra va en una pieza aparte, detrás: el menú mismo no se vuelve imagen y queda nítido
        Rectangle {
            anchors.fill: fondo
            radius: 20
            color: "#2a2430"
            opacity: fondo.opacity
            scale: fondo.scale
            transformOrigin: Item.TopLeft
            layer.enabled: menu.visible && cj.visible
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Qt.rgba(0, 0, 0, 0.55)
                shadowBlur: 1
                shadowVerticalOffset: 18
            }
        }
        Rectangle {
            id: fondo
            anchors.fill: parent
            radius: 20
            color: "#2a2430"
            border.color: Qt.rgba(1, 1, 1, 0.14)
            transformOrigin: Item.TopLeft
            ParallelAnimation {
                id: aparecer
                NumberAnimation { target: fondo; property: "opacity"; from: 0; to: 1; duration: 180; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
                NumberAnimation { target: fondo; property: "scale"; from: 0.94; to: 1; duration: 180; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
            }
            MouseArea {
                // Los clics dentro de la caja no cierran el menú
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
            }
            Column {
                id: columna
                x: 8
                y: 8
                width: fondo.width - 16
                Repeater {
                    model: cj.lista
                    delegate: Item {
                        id: fila
                        required property var modelData
                        required property int index
                        width: columna.width
                        height: cj.altoDe(modelData)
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
                            color: !fila.modelData.apagada && (cj.actualFila === fila.index || cj.filaConSub === fila.index) ? "#3c3448" : "transparent"
                            Icono {
                                visible: !!fila.modelData.icono
                                x: 14
                                anchors.verticalCenter: parent.verticalCenter
                                camino: fila.modelData.icono || ""
                                lado: 18
                                trazo: 1.7
                                tinta: fila.modelData.punto ? menu.acento : Qt.rgba(1, 1, 1, 0.75)
                            }
                            Kirigami.Icon {
                                visible: !!fila.modelData.app
                                x: 13
                                width: 20
                                height: 20
                                anchors.verticalCenter: parent.verticalCenter
                                source: fila.modelData.app || ""
                                fallback: "application-x-executable"
                            }
                            Row {
                                opacity: fila.modelData.apagada ? 0.4 : 1
                                x: fila.modelData.icono || fila.modelData.app ? 42 : 14
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 6
                                Text {
                                    text: fila.modelData.t || ""
                                    font.family: "Montserrat"
                                    font.pixelSize: 14
                                    font.weight: Grosor.contenido
                                    color: fila.modelData.cuidado ? "#fe9565" : "white"
                                }
                                Text {
                                    visible: !!fila.modelData.detalle
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: fila.modelData.detalle || ""
                                    font.family: "Montserrat"
                                    font.pixelSize: 12
                                    font.weight: Grosor.contenido
                                    color: Qt.rgba(1, 1, 1, 0.55)
                                }
                            }
                            Text {
                                opacity: fila.modelData.apagada ? 0.4 : 1
                                anchors.right: parent.right
                                anchors.rightMargin: 14
                                anchors.verticalCenter: parent.verticalCenter
                                text: fila.modelData.sub ? "›" : (fila.modelData.atajo || "")
                                font.family: "Montserrat"
                                font.pixelSize: fila.modelData.sub ? 18 : 12
                                font.weight: Grosor.contenido
                                color: Qt.rgba(1, 1, 1, fila.modelData.sub ? 0.75 : 0.5)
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
                            HoverHandler { id: sobreFila; onHoveredChanged: if (hovered && !fila.modelData.apagada) cj.sobre(fila.index) }
                            // Apagada con motivo: etiqueta emergente al lado ("Este disco es de solo lectura")
                            Rectangle {
                                visible: !!fila.modelData.apagada && !!fila.modelData.ayuda && sobreFila.hovered
                                x: parent.width + 14
                                anchors.verticalCenter: parent.verticalCenter
                                width: textoAyuda.implicitWidth + 30
                                height: 30
                                radius: 15
                                color: "#2a2430"
                                border.color: Qt.rgba(menu.acento.r, menu.acento.g, menu.acento.b, 0.65)
                                Text {
                                    id: textoAyuda
                                    anchors.centerIn: parent
                                    text: fila.modelData.ayuda || ""
                                    font.family: "Montserrat"
                                    font.pixelSize: 13
                                    font.weight: Grosor.boton
                                    color: "white"
                                }
                            }
                            TapHandler { onTapped: cj.toque(fila.index) }
                        }
                    }
                }
            }
        }
    }

    // El ancho lo pone la fila más larga
    property real ancho: 0
    property real subAncho: 0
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
            let w = medir.advanceWidth + 28 + (e.icono || e.app ? 28 : 0) + (e.punto !== undefined ? 22 : 0) + (e.sub ? 24 : 0)
            if (e.detalle) {
                medir.font.pixelSize = 12
                medir.text = e.detalle
                w += medir.advanceWidth + 6
            }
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
