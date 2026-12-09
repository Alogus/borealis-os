/*
 * Borealis OS · Archivos · "«foto.jpg» ya existe en «Imágenes»" (entrega 3 § 3.2).
 * Ventana pequeña DENTRO de Archivos (es una decisión: no va en Aura). Mientras espera, Aura dice
 * "Esperando tu respuesta". Las dos versiones lado a lado (miniatura, tamaño, fecha; la más nueva
 * marcada). Botones Saltar · Reemplazar · Conservar ambos (degradado). Casilla "Hacer lo mismo con
 * los que faltan" si hay más de uno. "Esc" = Saltar (no se pierde nada).
 */
import QtQuick
import Borealis.Texto
import org.kde.kirigami as Kirigami
import "formato.js" as Formato

Item {
    id: conflicto
    property var datos: ({})
    property color acento: "#b79cfe"
    readonly property bool abierto: !!datos && !!datos.nombre
    property bool todos: false
    signal respuesta(string que, bool todos)

    anchors.fill: parent
    visible: abierto
    z: 280
    onAbiertoChanged: if (abierto) { todos = false; teclado.forceActiveFocus() }

    readonly property var origen: datos.origen || ({})
    readonly property var existente: datos.existente || ({})
    // La más nueva: "origen" (la que llega) o "existente" (la que ya está)
    readonly property string nueva: (origen.fecha || 0) > (existente.fecha || 0) ? "origen"
                                  : (existente.fecha || 0) > (origen.fecha || 0) ? "existente" : ""

    function decidir(que) { respuesta(que, todos && !!datos.varios) }

    // Fondo: oscurece y no deja tocar lo de atrás
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.45)
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onWheel: {} }
    }
    Item {
        id: teclado
        focus: true
        Keys.onPressed: (e) => {
            if (e.key === Qt.Key_Escape) conflicto.decidir("saltar")
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) conflicto.decidir("ambos")
            else return
            e.accepted = true
        }
    }

    Rectangle {
        id: caja
        anchors.centerIn: parent
        width: Math.min(560, parent.width - 40)
        height: contenido.height + 48
        radius: 24
        color: "#2a2430"
        border.color: Qt.rgba(1, 1, 1, 0.14)
        Column {
            id: contenido
            x: 24
            y: 24
            width: parent.width - 48
            spacing: 18
            Text {
                width: parent.width
                wrapMode: Text.Wrap
                text: "«" + (conflicto.datos.nombre || "") + "» ya existe en «" + (conflicto.datos.carpeta || "") + "»"
                font.family: "Montserrat"
                font.pixelSize: 17
                font.weight: Grosor.titulo
                color: "white"
            }
            Row {
                width: parent.width
                spacing: 16
                Version { titulo: "La que llega"; lado: conflicto.origen; esNueva: conflicto.nueva === "origen" }
                Version { titulo: "La que ya está"; lado: conflicto.existente; esNueva: conflicto.nueva === "existente" }
            }
            // "Hacer lo mismo con los que faltan" (solo si hay más de uno)
            Row {
                visible: !!conflicto.datos.varios
                spacing: 10
                Rectangle {
                    width: 20
                    height: 20
                    radius: 6
                    anchors.verticalCenter: parent.verticalCenter
                    color: conflicto.todos ? conflicto.acento : "transparent"
                    border.width: conflicto.todos ? 0 : 2
                    border.color: Qt.rgba(1, 1, 1, 0.45)
                    Icono {
                        visible: conflicto.todos
                        anchors.centerIn: parent
                        camino: "M5 12.5l4.5 4.5L19 7.5"
                        lado: 14
                        trazo: 3
                        tinta: "#171519"
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Hacer lo mismo con los que faltan"
                    font.family: "Montserrat"
                    font.pixelSize: 14
                    font.weight: Grosor.contenido
                    color: "white"
                }
                Accessible.role: Accessible.CheckBox
                Accessible.checked: conflicto.todos
                TapHandler { onTapped: conflicto.todos = !conflicto.todos }
            }
            Row {
                anchors.right: parent.right
                spacing: 10
                Boton { texto: "Saltar"; onPulsado: conflicto.decidir("saltar") }
                Boton { texto: "Reemplazar"; onPulsado: conflicto.decidir("reemplazar") }
                Boton { texto: "Conservar ambos"; estilo: "p"; onPulsado: conflicto.decidir("ambos") }
            }
        }
    }

    component Version: Rectangle {
        id: v
        property string titulo
        property var lado: ({})
        property bool esNueva: false
        width: (contenido.width - 16) / 2
        height: 214
        radius: 16
        color: Qt.rgba(1, 1, 1, 0.05)
        border.width: esNueva ? 2 : 0
        border.color: conflicto.acento
        Text {
            x: 14
            y: 12
            text: v.titulo
            font.family: "Montserrat"
            font.pixelSize: 13
            font.weight: Grosor.boton
            color: Qt.rgba(1, 1, 1, 0.6)
        }
        // "Más nueva"
        Rectangle {
            visible: v.esNueva
            anchors.right: parent.right
            anchors.rightMargin: 10
            y: 9
            width: textoNueva.implicitWidth + 18
            height: 22
            radius: 11
            color: Qt.rgba(conflicto.acento.r, conflicto.acento.g, conflicto.acento.b, 0.2)
            Text {
                id: textoNueva
                anchors.centerIn: parent
                text: "Más nueva"
                font.family: "Montserrat"
                font.pixelSize: 12
                font.weight: Grosor.boton
                color: conflicto.acento
            }
        }
        Item {
            id: vista
            x: (parent.width - width) / 2
            y: 42
            width: 110
            height: 110
            // El icono de su tipo (como en la cuadrícula); una foto o un video llevan su miniatura encima
            Kirigami.Icon {
                anchors.centerIn: parent
                width: 96
                height: 96
                visible: miniatura.status !== Image.Ready
                source: v.lado.icono || "text-x-generic"
                fallback: v.lado.iconoRespaldo || "text-x-generic"
            }
            Image {
                id: miniatura
                anchors.fill: parent
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                sourceSize: Qt.size(220, 220)
                readonly property bool conVista: /^(image|video)-/.test(v.lado.iconoRespaldo || "") || /^(image|video)-/.test(v.lado.icono || "")
                source: v.lado.ruta && conVista ? "image://miniatura/" + encodeURIComponent(v.lado.ruta) : ""
            }
        }
        Column {
            x: 14
            y: vista.y + vista.height + 10
            width: parent.width - 28
            spacing: 2
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: v.lado.tamano !== undefined ? Formato.tamano(v.lado.tamano) : ""
                font.family: "Montserrat"
                font.pixelSize: 13
                font.weight: Grosor.boton
                color: "white"
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: v.lado.fecha ? Formato.fecha(v.lado.fecha) : ""
                font.family: "Montserrat"
                font.pixelSize: 12
                font.weight: Grosor.contenido
                color: Qt.rgba(1, 1, 1, 0.6)
            }
        }
    }
}
