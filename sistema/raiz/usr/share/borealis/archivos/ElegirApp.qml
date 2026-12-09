/*
 * Borealis OS · Archivos › "Elegir otra app…" (entrega 3 § 2).
 * Ventana Borealis pequeña: cabecera de 48 con la píldora de solo cerrar; título "Abrir «x» con";
 * lista de apps con icono y nombre: primero las recomendadas, luego "Otras apps" plegado;
 * casilla "Usar siempre para archivos .pdf" (apagada por defecto); Cancelar y Abrir (degradado).
 * Si ninguna app lo abre: "No hay ninguna app para abrir archivos .xyz" y "Buscar en la Tienda".
 * Teclado: flechas recorren, "Enter" abre, "Esc" cierra.
 */
import QtQuick
import Borealis.Texto
import org.kde.kirigami as Kirigami
import "../comun"

Window {
    id: dialogo
    property color acento: "#b79cfe"
    property var rutas: []
    property var tipo: ({})
    signal elegida()

    width: 440
    height: 540
    minimumWidth: width
    maximumWidth: width
    minimumHeight: height
    maximumHeight: height
    modality: Qt.WindowModal
    color: "#1d1a22"
    title: titulo.text

    property var recomendadas: []
    property var otras: []
    property bool conOtras: false
    property string elegidaId: ""
    property bool siempre: false

    function abrir(lista, t) {
        rutas = lista
        tipo = t
        recomendadas = sistema.appsPara(t.mime)
        otras = sistema.otrasApps(t.mime)
        conOtras = recomendadas.length === 0
        elegidaId = recomendadas.length ? recomendadas[0].id : ""
        siempre = false
        lista_.positionViewAtBeginning()
        show()
        raise()
        requestActivate()
        lista_.forceActiveFocus()
    }
    function confirmar() {
        if (!elegidaId)
            return
        if (siempre && tipo.mime)
            sistema.usarSiempre(tipo.mime, elegidaId)
        sistema.abrirCon(rutas, elegidaId)
        close()
        elegida()
    }
    readonly property string ext: tipo && tipo.ext ? "." + tipo.ext : ""

    // Lo que muestra la lista: apps y el título plegable "Otras apps"
    readonly property var filas: {
        let l = recomendadas.map(a => ({ app: a }))
        if (otras.length) {
            if (recomendadas.length)
                l.push({ titulo: true })
            if (conOtras)
                l = l.concat(otras.map(a => ({ app: a })))
        }
        return l
    }
    function mover(paso) {
        const apps = filas.filter(f => f.app)
        if (!apps.length)
            return
        let i = apps.findIndex(f => f.app.id === elegidaId)
        i = Math.max(0, Math.min(apps.length - 1, i + paso))
        elegidaId = apps[i].app.id
        lista_.positionViewAtIndex(filas.indexOf(apps[i]), ListView.Contain)
    }

    // --- Cabecera (48) ---------------------------------------------------------------------
    Item {
        id: cabecera
        width: parent.width
        height: 48
        DragHandler {
            target: null
            onActiveChanged: if (active) dialogo.startSystemMove()
        }
        Text {
            id: titulo
            x: 18
            width: controles.x - x - 12
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideMiddle
            text: dialogo.rutas.length > 1 ? "Abrir " + dialogo.rutas.length + " archivos con"
                                           : "Abrir «" + (dialogo.tipo.nombre || "") + "» con"
            font.family: "Montserrat"
            font.pixelSize: 15
            font.weight: Grosor.titulo
            color: "white"
        }
        ControlesVentana {
            id: controles
            ventana: dialogo
            // (con un motor anterior, la píldora no tiene "soloCerrar": queda con sus tres botones)
            Component.onCompleted: if ("soloCerrar" in controles) controles.soloCerrar = true
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    // --- Sin apps para este tipo -----------------------------------------------------------
    Column {
        id: sinApps
        visible: dialogo.recomendadas.length === 0
        x: 18
        y: cabecera.height + 4
        width: parent.width - 36
        spacing: 12
        bottomPadding: 12
        Text {
            width: parent.width
            wrapMode: Text.Wrap
            text: dialogo.ext ? "No hay ninguna app para abrir archivos " + dialogo.ext
                              : "No hay ninguna app para abrir este tipo de archivo"
            font.family: "Montserrat"
            font.pixelSize: 14
            font.weight: Grosor.contenido
            color: Qt.rgba(1, 1, 1, 0.8)
        }
        Boton {
            texto: "Buscar en la Tienda"
            onPulsado: { sistema.buscarEnTienda(dialogo.tipo.mime); dialogo.close() }
        }
    }

    // --- Lista de apps ---------------------------------------------------------------------
    ListView {
        id: lista_
        x: 10
        y: sinApps.visible ? sinApps.y + sinApps.height : cabecera.height
        width: parent.width - 20
        height: pie.y - y - 6
        clip: true
        focus: true
        boundsBehavior: Flickable.StopAtBounds
        model: dialogo.filas
        Keys.onPressed: (e) => {
            if (e.key === Qt.Key_Down) dialogo.mover(1)
            else if (e.key === Qt.Key_Up) dialogo.mover(-1)
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) dialogo.confirmar()
            else if (e.key === Qt.Key_Escape) dialogo.close()
            else return
            e.accepted = true
        }
        delegate: Item {
            id: fila
            required property var modelData
            width: lista_.width
            height: modelData.titulo ? 40 : 44
            readonly property bool elegida: !!modelData.app && modelData.app.id === dialogo.elegidaId

            // "Otras apps" (plegado)
            Item {
                visible: !!fila.modelData.titulo
                anchors.fill: parent
                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: (dialogo.conOtras ? "⌄  " : "›  ") + "Otras apps"
                    font.family: "Montserrat"
                    font.pixelSize: 13
                    font.weight: Grosor.boton
                    color: Qt.rgba(1, 1, 1, 0.6)
                }
                TapHandler { onTapped: dialogo.conOtras = !dialogo.conOtras }
            }
            Rectangle {
                visible: !!fila.modelData.app
                anchors.fill: parent
                radius: 12
                color: fila.elegida ? Qt.rgba(dialogo.acento.r, dialogo.acento.g, dialogo.acento.b, 0.2)
                     : encima.hovered ? Qt.rgba(1, 1, 1, 0.06) : "transparent"
                Kirigami.Icon {
                    x: 10
                    width: 28
                    height: 28
                    anchors.verticalCenter: parent.verticalCenter
                    source: fila.modelData.app ? (fila.modelData.app.icono || "application-x-executable") : ""
                    fallback: "application-x-executable"
                }
                Text {
                    x: 50
                    width: parent.width - x - 12
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: fila.modelData.app ? fila.modelData.app.nombre
                                               + (fila.modelData.app.predeterminada ? "  (predeterminada)" : "") : ""
                    font.family: "Montserrat"
                    font.pixelSize: 14
                    font.weight: Grosor.contenido
                    color: "white"
                }
                HoverHandler { id: encima }
                TapHandler {
                    onTapped: dialogo.elegidaId = fila.modelData.app.id
                    onDoubleTapped: { dialogo.elegidaId = fila.modelData.app.id; dialogo.confirmar() }
                }
            }
        }
    }

    // --- Pie: casilla y botones --------------------------------------------------------------
    Item {
        id: pie
        width: parent.width
        height: 112
        y: parent.height - height
        Rectangle {
            width: parent.width
            height: 1
            color: Qt.rgba(1, 1, 1, 0.08)
        }
        // Casilla "Usar siempre…"
        Row {
            id: casilla
            x: 18
            y: 18
            spacing: 10
            Rectangle {
                width: 20
                height: 20
                radius: 6
                anchors.verticalCenter: parent.verticalCenter
                color: dialogo.siempre ? dialogo.acento : "transparent"
                border.width: dialogo.siempre ? 0 : 2
                border.color: Qt.rgba(1, 1, 1, 0.45)
                Icono {
                    visible: dialogo.siempre
                    anchors.centerIn: parent
                    camino: "M5 12.5l4.5 4.5L19 7.5"
                    lado: 14
                    trazo: 3
                    tinta: "#171519"
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: dialogo.ext ? "Usar siempre para archivos " + dialogo.ext : "Usar siempre para este tipo de archivo"
                font.family: "Montserrat"
                font.pixelSize: 14
                font.weight: Grosor.contenido
                color: "white"
            }
            Accessible.role: Accessible.CheckBox
            Accessible.checked: dialogo.siempre
            TapHandler { onTapped: dialogo.siempre = !dialogo.siempre }
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 18
            spacing: 10
            Boton {
                texto: "Cancelar"
                onPulsado: dialogo.close()
            }
            Boton {
                texto: "Abrir"
                estilo: "p"
                opacity: dialogo.elegidaId ? 1 : 0.4
                onPulsado: dialogo.confirmar()
            }
        }
    }
}
