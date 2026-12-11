// Panel izquierdo de Archivos (ficha os-archivos § 1): TUS CARPETAS, DISCOS y la Papelera.
// Filas de 30 con 8 entre ellas; nombres largos con "…"; la carpeta abierta en el color de énfasis.
import QtQuick
import Borealis.Texto
import QtQuick.Shapes
import QtQuick.Controls.Basic as C
import "formato.js" as Formato
import "iconos.js" as Iconos

Flickable {
    id: lateral
    property string actual: ""             // la carpeta abierta
    property color acento: Tema.base
    signal ir(string ruta)
    // Discos (entrega 3 § 4): clic derecho, cambiar el nombre en el lugar
    property var discos: lugares.discos
    property string editando: ""           // ruta del disco cuyo nombre se edita
    property bool editandoAqui: true       // false si el nombre se edita en su tarjeta de Este PC
    property string nombrando: ""          // ruta del disco que está cambiando de nombre (tres puntos)
    signal menuDisco(var disco, real x, real y)
    signal nombrado(string ruta, string nuevo)
    signal sinNombrar()
    // Soltaron algo sobre una fila (mueve, copia a otro disco o manda a la Papelera)
    signal soltaron(var urls, string ruta, bool copiar)
    signal arrastreSobre(var urls, string ruta, real x, real y)
    signal arrastreFuera(string ruta)

    contentHeight: columna.height + 8
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    // ¿Esta fila es la carpeta abierta (o la contiene)? Inicio y Este PC solo si es justo esa
    function abierta(ruta) {
        if (actual === ruta)
            return true
        if (ruta === lugares.casa || ruta === "equipo")
            return false
        return actual.indexOf(ruta + "/") === 0
    }

    // "…" animado mientras el disco cambia de nombre
    QtObject {
        id: puntos
        property int n: 0
        readonly property string texto: [" ·", " ··", " ···"][n]
    }
    Timer {
        interval: 350
        repeat: true
        running: lateral.nombrando !== ""
        onTriggered: puntos.n = (puntos.n + 1) % 3
    }

    component Titulo: Text {
        leftPadding: 10
        topPadding: 12
        font.family: "Montserrat"
        font.pixelSize: 12
        font.weight: Grosor.titulo
        font.letterSpacing: 12 * 0.08
    }

    component Fila: Item {
        id: fila
        property string nombre: ""
        property string ruta: ""
        property string icono: ""
        property string extra: ""          // a la derecha (número de la Papelera)
        property real usado: -1            // discos: espacio ocupado (0 a 1), como un aro alrededor del icono
        property string etiqueta: ""       // discos: "Este PC · 247 GB libres de 924 GB" (+ "· casi llena")
        property var disco: null           // discos: su entrada de lugares.discos
        readonly property bool editando: disco !== null && lateral.editando === ruta && ruta !== "" && lateral.editandoAqui
        readonly property bool esperando: disco !== null && lateral.nombrando === ruta && ruta !== ""
        readonly property bool casiLlena: usado > 0.9
        readonly property bool esAbierta: lateral.abierta(ruta)
        width: columna.width
        height: 30
        z: editando ? 2 : 0                // el aviso del campo de nombre va encima de la fila de abajo
        Accessible.role: Accessible.Button
        Accessible.name: nombre
        activeFocusOnTab: true

        Rectangle {
            anchors.fill: parent
            radius: 15
            color: soltarAqui.resaltada ? Qt.tint("#26212b", Qt.rgba(lateral.acento.r, lateral.acento.g, lateral.acento.b, 0.32))
                 : fila.esAbierta || encima.hovered ? "#26212b" : "transparent"
        }
        Aro {
            visible: encima.hovered || fila.activeFocus
            radio: 15
            aire: 1
        }
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            Item {
                width: 18
                height: 18
                anchors.verticalCenter: parent.verticalCenter
                Icono {
                    anchors.centerIn: parent
                    camino: Iconos.lugares[fila.icono] || Iconos.carpeta
                    lado: fila.usado >= 0 ? 13 : 18
                    trazo: fila.usado >= 0 ? 2 : 1.8
                    tinta: fila.esAbierta ? lateral.acento
                         : fila.disco && fila.disco.nube && fila.disco.abierta === false ? Qt.rgba(1, 1, 1, 0.4) : "white"
                }
                // Discos (v1.2): el espacio usado es un aro de 24, trazo 2,4, en el énfasis; Nova si pasa del 90 %
                Shape {
                    visible: fila.usado >= 0
                    anchors.centerIn: parent
                    width: 24
                    height: 24
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: Qt.rgba(1, 1, 1, 0.16)
                        strokeWidth: 2.4
                        fillColor: "transparent"
                        PathAngleArc { centerX: 12; centerY: 12; radiusX: 10.8; radiusY: 10.8; startAngle: 0; sweepAngle: 360 }
                    }
                    ShapePath {
                        strokeColor: fila.casiLlena ? "#ff6f6f" : lateral.acento
                        strokeWidth: 2.4
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        PathAngleArc { centerX: 12; centerY: 12; radiusX: 10.8; radiusY: 10.8; startAngle: -90; sweepAngle: 360 * Math.max(0.001, Math.min(1, fila.usado)) }
                    }
                }
                // Solo lectura: el ojo (avisos y permisos § 6), solo en el disco
                Emblema {
                    tipo: fila.disco && fila.disco.soloLectura && !fila.casiLlena ? "ojo" : ""
                    lado: 16
                    fondo: "#171519"
                    x: parent.width / 2 + 12 + 5 - lado
                    y: parent.height / 2 + 12 + 5 - lado
                }
                // Casi llena: además un "!" en Nova (círculo de 10 abajo a la derecha), para que no dependa
                // solo del color (con Mars el aro se parecería al normal). Parche de énfasis § 5.
                Rectangle {
                    visible: fila.usado >= 0 && fila.casiLlena
                    x: parent.width / 2 + 12 - 7
                    y: parent.height / 2 + 12 - 7
                    width: 10
                    height: 10
                    radius: 5
                    color: "#ff6f6f"
                    border.width: 1
                    border.color: "#171519"
                    Text {
                        anchors.centerIn: parent
                        text: "!"
                        font.family: "Montserrat"
                        font.pixelSize: 8
                        font.weight: Font.Black
                        color: "#171519"
                    }
                }
            }
            Text {
                id: texto
                width: parent.width - 28 - (derecha.visible ? derecha.width + 10 : 0)
                anchors.verticalCenter: parent.verticalCenter
                text: fila.esperando ? fila.nombre + puntos.texto : fila.nombre
                elide: Text.ElideRight
                font.family: "Montserrat"
                font.pixelSize: 14
                font.weight: Grosor.contenido
                color: fila.editando ? "transparent" : fila.esAbierta ? lateral.acento : "white"
                // Cambiar el nombre en el lugar (como un archivo): "Enter" guarda, "Esc" cancela
                Loader {
                    active: fila.editando
                    anchors.verticalCenter: parent.verticalCenter
                    x: -6
                    sourceComponent: CampoNombre {
                        readonly property var reglas: Formato.reglasDisco(fila.disco ? fila.disco.formato : "")
                        texto: fila.disco && fila.disco.nombre !== "Memoria USB" ? fila.disco.nombre : ""
                        carpeta: true
                        acento: lateral.acento
                        maximo: columna.width - 40
                        limite: reglas.limite
                        prohibidos: reglas.prohibidos
                        mayusculas: reglas.mayusculas
                        avisarTildes: reglas.tildes
                        formato: reglas.nombre
                        onListo: (nuevo) => lateral.nombrado(fila.ruta, nuevo)
                        onCancelado: lateral.sinNombrar()
                    }
                }
            }
            Item {
                id: derecha
                visible: fila.extra !== ""
                width: numero.implicitWidth
                height: 20
                anchors.verticalCenter: parent.verticalCenter
                Text {
                    id: numero
                    visible: fila.extra !== ""
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: fila.extra
                    font.family: "Montserrat"
                    font.pixelSize: 12
                    font.weight: Grosor.contenido
                    color: Qt.rgba(1, 1, 1, 0.55)
                }
            }
        }
        HoverHandler { id: encima }
        TapHandler { onTapped: if (!fila.editando) lateral.ir(fila.ruta) }
        TapHandler {
            enabled: fila.disco !== null
            acceptedButtons: Qt.RightButton
            onTapped: (p) => {
                const q = fila.mapToItem(lateral, p.position.x, p.position.y)
                lateral.menuDisco(fila.disco, q.x, q.y)
            }
        }
        // Etiqueta emergente de los discos (píldora #2A2430, borde Lily 65 %, 13)
        C.ToolTip {
            visible: fila.etiqueta !== "" && encima.hovered
            delay: 350
            text: fila.etiqueta
            padding: 0
            leftPadding: 16
            rightPadding: 16
            topPadding: 9
            bottomPadding: 9
            contentItem: Text {
                text: fila.etiqueta
                font.family: "Montserrat"
                font.pixelSize: 13
                font.weight: Grosor.boton
                color: "white"
            }
            background: Rectangle {
                radius: height / 2
                color: "#2a2430"
                border.color: Qt.rgba(lateral.acento.r, lateral.acento.g, lateral.acento.b, 0.65)
            }
        }
        SoltarAqui {
            id: soltarAqui
            anchors.fill: parent
            enabled: fila.ruta !== "equipo"
            ruta: fila.ruta
            onAbrir: lateral.ir(fila.ruta)
            onSoltaron: (urls) => lateral.soltaron(urls, fila.ruta, false)
            onSobre: (urls, x, y) => lateral.arrastreSobre(urls, fila.ruta, x, y)
            onFuera: lateral.arrastreFuera(fila.ruta)
        }
        Keys.onReturnPressed: lateral.ir(fila.ruta)
        Keys.onSpacePressed: lateral.ir(fila.ruta)
    }

    Column {
        id: columna
        x: 12
        width: lateral.width - 24
        spacing: 8

        Titulo { text: "TUS CARPETAS"; color: lateral.acento }      // en el color de énfasis (grosor del texto § 3)
        Repeater {
            model: lugares.carpetas
            delegate: Fila {
                required property var modelData
                nombre: modelData.nombre
                ruta: modelData.ruta
                icono: modelData.icono
            }
        }
        Titulo { text: "DISCOS"; color: lateral.acento }
        Repeater {
            model: lateral.discos
            delegate: Fila {
                required property var modelData
                nombre: modelData.nombre
                ruta: modelData.ruta
                icono: modelData.icono
                disco: modelData
                usado: modelData.total > 0 ? 1 - modelData.libre / modelData.total : -1
                etiqueta: modelData.total > 0 ? modelData.nombre + " · " + Formato.tamano(modelData.libre) + " libres de "
                                                + Formato.tamano(modelData.total) + (usado > 0.9 ? " · casi llena" : "") : ""
            }
        }
        Item {
            width: columna.width
            height: 9
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                x: 10
                width: parent.width - 20
                height: 1
                color: Qt.rgba(1, 1, 1, 0.12)
            }
        }
        Fila {
            nombre: "Papelera"
            ruta: lugares.papelera
            icono: "user-trash"
            extra: lugares.enPapelera > 0 ? String(lugares.enPapelera) : ""
        }
    }
}
