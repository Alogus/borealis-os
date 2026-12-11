// EN CURSO · una tarea: "Copiando 248 archivos a «USB» · 42 %" 14/600 + barra con el degradado dúo.
// Entrega 3 de Archivos § 3 y respuestas de diseño § 5:
//  - botón redondo "×" a la derecha, SIEMPRE visible, etiqueta "Cancelar", sin confirmar;
//  - clic en la fila: el detalle (archivo actual, velocidad en palabras, Pausar y Cancelar).
// Las tareas que ya terminaron siguen un momento en la lista de Plasma: aquí no ocupan lugar.
import QtQuick
import Borealis.Texto
import org.kde.kirigami as Kirigami

Item {
    id: fila
    required property var model
    required property int index
    property var aura

    // jobState: 0 detenida (terminó) · 1 en curso · 2 en pausa
    readonly property int estado: model.jobState || 0
    readonly property bool activa: estado === 1 || estado === 2
    readonly property bool enPausa: estado === 2
    readonly property int porcentaje: Math.round(model.percentage || 0)
    readonly property var det: model.jobDetails || null
    property bool abierta: false

    width: ListView.view ? ListView.view.width : 476
    height: activa ? (abierta ? 52 + detalle.height + 12 : 52) : 0
    visible: activa
    clip: true
    Accessible.role: Accessible.ProgressBar
    Accessible.name: titulo.text

    function velocidadTexto(bps) {
        if (!bps || bps <= 0)
            return ""
        const u = [["GB", 1e9], ["MB", 1e6], ["KB", 1e3]]
        for (const [n, v] of u)
            if (bps >= v)
                return (bps / v >= 10 ? Math.round(bps / v) : (bps / v).toFixed(1).replace(".", ",")) + " " + n + " por segundo"
        return Math.round(bps) + " bytes por segundo"
    }
    function nombreDe(t) {
        const s = String(t || "").replace(/\/+$/, "")
        return decodeURIComponent(s.substring(s.lastIndexOf("/") + 1))
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: encima.hovered ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(1, 1, 1, 0.07)
    }
    HoverHandler { id: encima }
    TapHandler { onTapped: fila.abierta = !fila.abierta }

    Rectangle {
        id: caja
        x: 14
        y: 10
        width: 32
        height: 32
        radius: 10
        color: Qt.rgba(1, 1, 1, 0.09)
        Kirigami.Icon {
            anchors.centerIn: parent
            width: 20
            height: 20
            source: fila.model.applicationIconName || "view-process-system"
        }
    }
    Column {
        x: caja.x + caja.width + 12
        y: 13
        width: cancelar.x - x - 12
        spacing: 7
        Text {
            id: titulo
            width: parent.width
            elide: Text.ElideRight
            text: (fila.model.summary || fila.model.applicationName || "Tarea") + " · " + fila.porcentaje + " %"
                  + (fila.enPausa ? " · En pausa" : "")
            font.family: "Montserrat"
            font.pixelSize: 14
            font.weight: Grosor.contenido
            color: "white"
        }
        // BarraProgreso: riel `track` + degradado dúo
        Rectangle {
            width: parent.width
            height: 4
            radius: 2
            color: Qt.rgba(1, 1, 1, 0.28)
            Rectangle {
                width: parent.width * fila.porcentaje / 100
                height: parent.height
                radius: 2
                opacity: fila.enPausa ? 0.5 : 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Tema.uno }
                    GradientStop { position: 1; color: Tema.multicolor ? "#e99794" : Tema.dos }
                }
            }
        }
    }

    // "×" Cancelar: siempre visible (también para quien usa teclado)
    Rectangle {
        id: cancelar
        x: parent.width - width - 12
        y: 12
        width: 28
        height: 28
        radius: 14
        color: sobreCancelar.hovered || cancelar.activeFocus ? "#ff6f6f" : Qt.rgba(1, 1, 1, 0.1)
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Cancelar"
        Accessible.onPressAction: fila.aura.cancelarTarea(fila.index)
        Keys.onReturnPressed: fila.aura.cancelarTarea(fila.index)
        Keys.onSpacePressed: fila.aura.cancelarTarea(fila.index)
        Icono {
            anchors.centerIn: parent
            camino: "M7 7l10 10M17 7L7 17"
            tamano: 14
            grosor: 2.2
            color: sobreCancelar.hovered || cancelar.activeFocus ? "#171519" : "white"
        }
        HoverHandler { id: sobreCancelar }
        TapHandler { onTapped: fila.aura.cancelarTarea(fila.index) }
        // Etiqueta emergente "Cancelar": a la izquierda del botón, dentro de la fila (la lista recorta
        // lo que sale por arriba). Tapa el final del texto solo mientras el ratón está encima.
        Rectangle {
            visible: sobreCancelar.hovered
            anchors.right: parent.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            width: textoCancelar.implicitWidth + 30
            height: 30
            radius: 15
            color: "#2a2430"
            border.color: Qt.rgba(183 / 255, 156 / 255, 254 / 255, 0.65)
            Text {
                id: textoCancelar
                anchors.centerIn: parent
                text: "Cancelar"
                font.family: "Montserrat"
                font.pixelSize: 13
                font.weight: Grosor.boton
                color: "white"
            }
        }
    }

    // Detalle: archivo actual · velocidad · Pausar / Seguir · Cancelar
    Column {
        id: detalle
        visible: fila.abierta
        x: caja.x + caja.width + 12
        y: 52
        width: parent.width - x - 14
        spacing: 10
        Text {
            width: parent.width
            elide: Text.ElideMiddle
            visible: text !== ""
            text: {
                const d = fila.det
                const actual = d ? fila.nombreDe(d.descriptionValue1) : ""
                const vel = d && !fila.enPausa ? fila.velocidadTexto(d.speed) : ""
                return [actual, vel].filter(x => x).join(" · ")
            }
            font.family: "Montserrat"
            font.pixelSize: 13
            font.weight: Grosor.contenido
            color: Qt.rgba(1, 1, 1, 0.7)
        }
        Row {
            spacing: 8
            BotonTarjeta {
                visible: fila.model.suspendable !== false
                texto: fila.enPausa ? "Seguir" : "Pausar"
                onClic: fila.aura.pausarTarea(fila.index, !fila.enPausa)
            }
            BotonTarjeta {
                texto: "Cancelar"
                onClic: fila.aura.cancelarTarea(fila.index)
            }
        }
    }
}
