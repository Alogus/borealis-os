/*
 * Borealis OS · Tarjeta de Aura (escalón 3, ficha os-aura v2 § 2).
 * Cuelga de la píldora (debajo en el escritorio; encima de la Barra a 12 px): el mensaje
 * completo y sus acciones. Ancho igual al de Aura en el escritorio (470; 400 en Compacto), radio 24, fondo 93 %, relleno 16 18.
 * Dos clases: un aviso (con sus botones) o el canal de una app (sus avisos sin ver).
 * Alarmas, llamadas y batería crítica: borde Nova, sin tiempo, hasta que la persona responde.
 */
import QtQuick

import Borealis.Texto
Item {
    id: tarjeta

    property var aura
    property var datos: null            // { tipo: "aviso" | "app", aviso, app, urgente }
    property bool haciaArriba: false
    property bool mostrar: false

    readonly property bool esApp: !!datos && datos.tipo === "app"
    readonly property var aviso: datos && datos.aviso ? datos.aviso : ({})
    readonly property var app: datos && datos.app ? datos.app : ({ nombre: "", icono: "", cuantos: 0, mensajes: [] })
    readonly property bool urgente: !!datos && !!datos.urgente
    // Botones: los de la app que envió el aviso; si solo tiene "abrir", un botón "Abrir"
    readonly property var botones: {
        if (!datos)
            return []
        if (esApp) {
            const b = [{ id: "vistos", etiqueta: "Marcar como vistos" }]
            if (app.puedeAbrir)
                b.push({ id: "abrirApp", etiqueta: "Abrir " + app.nombre })
            return b
        }
        const b = (aviso.acciones || []).slice()
        if (b.length === 0 && aviso.puedeAbrir)
            b.push({ id: "default", etiqueta: aviso.etiquetaAbrir || "Abrir" })
        return b
    }

    // El mismo ancho que Aura en el escritorio (decisión de Andrés; el prototipo dice 440)
    width: aura && aura.compacto ? 400 : 470
    height: columna.implicitHeight + 32
    focus: true
    // La columna se acomoda tarde (y nada, si la ventana está escondida): antes de colgar la tarjeta
    // se le pide acomodarse ya, para medir su alto real
    function medir() {
        columna.forceLayout()
        return height
    }
    Keys.onEscapePressed: aura.cerrarTarjeta()

    // Aparece: sube (o baja) 10 px y crece de 97 % a 100 % (300 ms, curva de entrada); fundido 180 ms
    opacity: mostrar ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 180 } }
    transform: [
        Translate {
            y: tarjeta.mostrar ? 0 : (tarjeta.haciaArriba ? 10 : -10)
            Behavior on y { NumberAnimation { duration: 300; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
        },
        Scale {
            origin.x: tarjeta.haciaArriba ? tarjeta.width * 0.8 : tarjeta.width * 0.2
            origin.y: tarjeta.haciaArriba ? tarjeta.height : 0
            xScale: tarjeta.mostrar ? 1 : 0.97
            yScale: xScale
            Behavior on xScale { NumberAnimation { duration: 300; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
        }
    ]

    Rectangle {
        anchors.fill: parent
        radius: 24
        color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.93)
        border.width: tarjeta.urgente ? 2 : 1
        border.color: tarjeta.urgente ? "#ff6f6f" : Qt.rgba(1, 1, 1, 0.14)
    }
    // La tarjeta no deja pasar clics a lo de atrás
    MouseArea { anchors.fill: parent }

    // Los urgentes no se cierran con clic fuera ni con tiempo: llevan una "×" arriba a la derecha
    Item {
        id: equis
        visible: tarjeta.urgente
        z: 1
        width: 28
        height: 28
        anchors.right: parent.right
        anchors.rightMargin: 14
        y: 14
        Accessible.role: Accessible.Button
        Accessible.name: "Cerrar"
        Accessible.onPressAction: tarjeta.aura.accionTarjeta("cerrar")
        Rectangle {
            anchors.fill: parent
            radius: 14
            color: zonaEquis.containsMouse ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(1, 1, 1, 0.08)
        }
        Icono {
            anchors.centerIn: parent
            tamano: 14
            relleno: false
            camino: "M6.5 6.5l11 11M17.5 6.5l-11 11"
            color: "white"
        }
        MouseArea {
            id: zonaEquis
            anchors.fill: parent
            hoverEnabled: true
            onClicked: tarjeta.aura.accionTarjeta("cerrar")
        }
    }

    Column {
        id: columna
        x: 18
        y: 16
        width: parent.width - 36
        spacing: 0

        // Cabecera: icono · app (o quién) · cuándo
        Row {
            spacing: 10
            height: 24
            CajaIcono {
                icono: tarjeta.esApp ? (tarjeta.app.icono || "") : (tarjeta.aviso.icono || "")
                camino: tarjeta.esApp ? "" : (tarjeta.aviso.camino || "")
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: tarjeta.esApp ? tarjeta.app.nombre : (tarjeta.aviso.titulo || "")
                font.family: "Montserrat"
                font.pixelSize: 13
                font.weight: Grosor.contenido
                color: "white"
                elide: Text.ElideRight
                width: Math.min(implicitWidth, columna.width - 24 - 10 - cuando.implicitWidth - 10
                                               - (tarjeta.urgente ? 38 : 0))
            }
            Text {
                id: cuando
                anchors.verticalCenter: parent.verticalCenter
                text: tarjeta.esApp ? tarjeta.app.cuantos + " sin ver"
                                    : (tarjeta.aviso.cuando ? tarjeta.aura.haceCuanto(tarjeta.aviso.cuando) : "ahora")
                font.family: "Montserrat"
                font.pixelSize: 12
                font.weight: Grosor.contenido
                color: Qt.rgba(1, 1, 1, 0.6)
            }
        }

        // El mensaje completo (o hasta 3 avisos de la app)
        Item { width: 1; height: 10 }
        Repeater {
            model: tarjeta.esApp ? (tarjeta.app.mensajes || []).slice(0, 3) : [tarjeta.aviso.completo || ""]
            Text {
                required property string modelData
                required property int index
                width: columna.width
                topPadding: index > 0 ? 10 : 0
                text: modelData
                wrapMode: Text.Wrap
                maximumLineCount: tarjeta.esApp ? 2 : 8
                elide: Text.ElideRight
                textFormat: Text.PlainText
                lineHeight: 1.4
                font.family: "Montserrat"
                font.pixelSize: 15
                font.weight: Grosor.contenido
                color: Qt.rgba(1, 1, 1, 0.92)
            }
        }

        // Acciones, a la derecha; la última es la principal
        Item { width: 1; height: tarjeta.botones.length > 0 ? 14 : 0 }
        Item {
            width: columna.width
            height: tarjeta.botones.length > 0 ? 36 : 0
            Row {
                anchors.right: parent.right
                spacing: 8
                Repeater {
                    model: tarjeta.botones
                    BotonTarjeta {
                        required property var modelData
                        required property int index
                        texto: modelData.etiqueta
                        principal: index === tarjeta.botones.length - 1
                        onClic: tarjeta.aura.accionTarjeta(modelData.id)
                    }
                }
            }
        }
    }
}
