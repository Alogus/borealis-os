/*
 * Borealis OS · Subpanel del Centro rápido: redes Wi‑Fi o dispositivos Bluetooth
 * (ficha os-centro-rapido § 4; prototipo: crece dentro del panel, título centrado y "Volver").
 * Cubre el panel entero: radio 28, fondo #1b1720, relleno 18.
 */
import QtQuick
import Borealis.Texto
import "iconos.js" as Iconos

Item {
    id: sub
    property var centro
    property string tipo: ""              // "wifi" · "bluetooth" · "app" (menú de una app en segundo plano)
    property bool abierto: false
    property string modoBt: "lista"       // "lista" · "buscando" · "emparejando"
    property string emparejando: ""
    signal volver()

    // Crece dentro del Centro rápido
    opacity: abierto ? 1 : 0
    scale: abierto ? 1 : 0.94
    visible: opacity > 0
    transformOrigin: Item.TopLeft
    Behavior on opacity { NumberAnimation { duration: 200 } }
    Behavior on scale { NumberAnimation { duration: 280; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }

    function abrir(cual) {
        tipo = cual
        modoBt = "lista"
        abierto = true
        if (cual === "wifi")
            centro.buscarRedes()
        Qt.callLater(() => {
            const l = enfocables()
            ;(l.length > 1 ? l[1] : l[0]).forceActiveFocus(Qt.TabFocusReason)
        })
    }
    function cerrar() {
        if (modoBt === "buscando")
            centro.dejarDeBuscar()
        abierto = false
        volver()
    }

    function enfocables() {
        const l = [atras]
        for (let i = 0; i < filas.count; i++) {
            const f = filas.itemAt(i)
            if (f && f.visible && f.enfocable)
                l.push(f)
        }
        if (mas.visible)
            l.push(mas)
        return l
    }
    function mover(abajo) {
        const l = enfocables()
        let i = l.findIndex(x => x.activeFocus)
        i = Math.max(0, Math.min(l.length - 1, i + (abajo ? 1 : -1)))
        l[i].forceActiveFocus(Qt.TabFocusReason)
        lista.mostrar(l[i])
    }
    Keys.onPressed: (e) => {
        if (e.key === Qt.Key_Escape) {
            if (modoBt === "buscando" || modoBt === "emparejando") {
                centro.dejarDeBuscar()
                modoBt = "lista"
            } else {
                cerrar()
            }
            e.accepted = true
        } else if (e.key === Qt.Key_Down || e.key === Qt.Key_Up) {
            mover(e.key === Qt.Key_Down)
            e.accepted = true
        } else if (e.key === Qt.Key_Left || e.key === Qt.Key_Right) {
            e.accepted = true
        }
    }

    // --- Lo que se muestra ------------------------------------------------------------------
    // Cada fila: { clase: "red"|"grupo"|"nota"|"dispositivo"|"agregar"|"cancelar"|"buscando"|"esperando", ... }
    readonly property var filasDatos: {
        if (tipo === "wifi") {
            if (!centro.wifi)
                return [{ clase: "nota", texto: "El Wi‑Fi está apagado. Enciéndelo para ver las redes cerca de ti." }]
            const r = centro.redes.map(n => Object.assign({ clase: "red" }, n))
            return r.length ? r : [{ clase: "nota", texto: "Buscando redes cerca de ti…" }]
        }
        if (tipo === "app") {
            const f = centro.menuFilas
            if (f === null)
                return [{ clase: "nota", texto: "Cargando…" }]
            return f.length ? f : [{ clase: "nota", texto: "Esta app no tiene opciones." }]
        }
        if (tipo === "bluetooth") {
            if (!centro.bluetooth)
                return [{ clase: "nota", texto: "El Bluetooth está apagado. Enciéndelo para ver tus dispositivos." }]
            if (modoBt === "emparejando")
                return [{ clase: "esperando", texto: "Emparejando con " + emparejando + "…" }]
            const d = centro.dispositivos
            if (modoBt === "buscando") {
                const nuevos = d.filter(x => !x.emparejado && x.nombre)
                const r = [{ clase: "buscando", texto: "Buscando cerca de ti…" }]
                if (nuevos.length)
                    nuevos.forEach(x => r.push({ clase: "dispositivo", modo: "nuevo", objeto: x.objeto, nombre: x.nombre }))
                else
                    r.push({ clase: "nota", texto: "Pon tu dispositivo en modo de emparejar." })
                r.push({ clase: "cancelar", texto: "Cancelar" })
                return r
            }
            const conectados = d.filter(x => x.conectado)
            const antes = d.filter(x => x.emparejado && !x.conectado)
            const r = [{ clase: "grupo", texto: "Conectados", neptune: true }]
            if (conectados.length)
                conectados.forEach(x => r.push({ clase: "dispositivo", modo: "conectado", objeto: x.objeto, nombre: x.nombre, bateria: x.bateria }))
            else
                r.push({ clase: "nota", texto: "Nada conectado." })
            if (antes.length) {
                r.push({ clase: "grupo", texto: "Emparejados antes" })
                antes.forEach(x => r.push({ clase: "dispositivo", modo: "antes", objeto: x.objeto, nombre: x.nombre }))
            }
            r.push({ clase: "agregar", texto: "Agregar un dispositivo" })
            return r
        }
        return []
    }

    function activar(f) {
        if (f.clase === "opcion")
            centro.elegirOpcion(f)
        else if (f.clase === "red")
            centro.conectarRed(f)
        else if (f.clase === "agregar") {
            modoBt = "buscando"
            centro.buscarDispositivos()
        } else if (f.clase === "cancelar") {
            centro.dejarDeBuscar()
            modoBt = "lista"
        } else if (f.clase === "dispositivo") {
            if (f.modo === "conectado")
                centro.desconectar(f.objeto)
            else if (f.modo === "antes")
                centro.conectar(f.objeto)
            else if (f.modo === "nuevo") {
                emparejando = f.nombre
                modoBt = "emparejando"
                centro.emparejar(f.objeto, () => { sub.modoBt = "lista" })
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 28
        color: "#1b1720"
        MouseArea { anchors.fill: parent; onPressed: sub.forceActiveFocus() }
    }

    // Cabecera: "Volver" y el título centrado (Montserrat 700, 19; tipografía 2026-11-29)
    Item {
        id: cabecera
        x: 18
        y: 18
        width: parent.width - 36
        height: 40
        Item {
            id: atras
            anchors.verticalCenter: parent.verticalCenter
            width: filaAtras.implicitWidth + 22
            height: 34
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: "Volver"
            readonly property bool resaltada: areaAtras.containsMouse || activeFocus
            readonly property bool enfocable: true
            Rectangle { anchors.fill: parent; radius: 17; color: atras.resaltada ? "#26212b" : Qt.rgba(1, 1, 1, 0.08) }
            Row {
                id: filaAtras
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Icono { anchors.verticalCenter: parent.verticalCenter; tamano: 18; caminos: [{ d: "M15 6l-6 6 6 6" }] }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Volver"
                    font.family: "Montserrat"
                    font.pixelSize: 13
                    font.weight: Grosor.contenido
                    color: "white"
                }
            }
            Aro { visible: atras.resaltada; radio: 17 }
            MouseArea { id: areaAtras; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: sub.cerrar() }
            Keys.onPressed: (e) => {
                if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                    sub.cerrar()
                    e.accepted = true
                }
            }
        }
        Text {
            anchors.centerIn: parent
            width: parent.width - 2 * (atras.width + 8)
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: sub.tipo === "wifi" ? "Wi-Fi" : sub.tipo === "bluetooth" ? "Bluetooth"
                : (centro.appMenu ? centro.appMenu.nombre : "")
            font.family: "Montserrat"
            font.weight: Grosor.titulo
            font.pixelSize: 19
            color: "white"
        }
    }

    // La lista
    Flickable {
        id: lista
        x: 12
        y: cabecera.y + cabecera.height + 6
        width: parent.width - 24
        height: mas.y - y - 8
        contentHeight: columnaFilas.height + 12
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        function mostrar(item) {
            if (!item || item === atras || item === mas)
                return
            const p = item.mapToItem(lista.contentItem, 0, 0)
            if (p.y - 6 < contentY)
                contentY = p.y - 6
            else if (p.y + item.height + 6 > contentY + height)
                contentY = p.y + item.height + 6 - height
        }

        Column {
            id: columnaFilas
            x: 6
            y: 6
            width: lista.width - 12
            spacing: 8
            Repeater {
                id: filas
                model: sub.filasDatos
                Item {
                    id: fila
                    readonly property var datos: modelData
                    readonly property bool enfocable: ["red", "dispositivo", "agregar", "cancelar", "opcion"].includes(datos.clase)
                    opacity: datos.clase === "opcion" && !datos.habilitada ? 0.45 : 1
                    readonly property bool resaltada: enfocable && (areaF.containsMouse || activeFocus)
                    readonly property bool esActual: (datos.clase === "red" && datos.conectada) || (datos.clase === "dispositivo" && datos.modo === "conectado")
                    width: columnaFilas.width
                    height: datos.clase === "grupo" ? 34 : datos.clase === "nota" ? 40
                          : datos.clase === "esperando" ? 160 : 48
                    activeFocusOnTab: enfocable
                    Accessible.role: enfocable ? Accessible.Button : Accessible.StaticText
                    Accessible.name: datos.clase === "red" ? datos.nombre + (datos.conectada ? ", conectada" : datos.abierta ? ", abierta" : ", con contraseña")
                                   : datos.clase === "dispositivo" ? datos.nombre + (datos.modo === "conectado" ? ", conectado, desconectar" : datos.modo === "antes" ? ", conectar" : ", emparejar")
                                   : datos.clase === "opcion" ? datos.texto + (datos.marcada ? ", marcada" : "")
                                   : (datos.texto || "")

                    Rectangle {
                        anchors.fill: parent
                        visible: fila.enfocable
                        radius: 16
                        color: fila.resaltada ? "#26212b"
                             : fila.esActual ? (datos.clase === "red" ? Qt.rgba(183 / 255, 156 / 255, 254 / 255, 0.16) : Qt.rgba(125 / 255, 184 / 255, 1, 0.14))
                             : "transparent"
                    }

                    // Grupo: "CONECTADOS" (Neptune) · "EMPAREJADOS ANTES"; también "Buscando cerca de ti…"
                    Row {
                        visible: datos.clase === "grupo" || datos.clase === "buscando"
                        x: 12
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 6
                        spacing: 10
                        Rectangle {
                            id: giro
                            visible: datos.clase === "buscando"
                            width: 18; height: 18; radius: 9
                            color: "transparent"
                            border.width: 2
                            border.color: Qt.rgba(1, 1, 1, 0.2)
                            Rectangle { width: 6; height: 2; color: "#b79cfe"; x: 6; y: 0 }
                            RotationAnimation on rotation { running: giro.visible; from: 0; to: 360; duration: 900; loops: Animation.Infinite }
                        }
                        Text {
                            text: datos.clase === "grupo" ? (datos.texto || "").toUpperCase() : (datos.texto || "")
                            font.family: "Montserrat"
                            font.pixelSize: 12
                            font.weight: Grosor.titulo
                            font.letterSpacing: datos.clase === "grupo" ? 12 * 0.08 : 0
                            color: datos.neptune || datos.clase === "buscando" ? "#7db8ff" : Qt.rgba(1, 1, 1, 0.6)
                        }
                    }

                    // Nota
                    Text {
                        visible: datos.clase === "nota"
                        x: 12
                        width: parent.width - 24
                        anchors.verticalCenter: parent.verticalCenter
                        wrapMode: Text.WordWrap
                        text: datos.texto || ""
                        font.family: "Montserrat"
                        font.weight: Grosor.contenido
                        font.pixelSize: 13
                        color: Qt.rgba(1, 1, 1, 0.7)
                    }

                    // Emparejando
                    Column {
                        visible: datos.clase === "esperando"
                        anchors.centerIn: parent
                        width: parent.width - 24
                        spacing: 14
                        Rectangle {
                            id: giroGrande
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 34; height: 34; radius: 17
                            color: "transparent"
                            border.width: 3
                            border.color: Qt.rgba(1, 1, 1, 0.2)
                            Rectangle { width: 12; height: 3; color: "#b79cfe"; x: 11; y: 0 }
                            RotationAnimation on rotation { running: giroGrande.visible; from: 0; to: 360; duration: 900; loops: Animation.Infinite }
                        }
                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: datos.texto || ""
                            font.family: "Montserrat"
                            font.pixelSize: 16
                            font.weight: Grosor.titulo
                            color: "white"
                        }
                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.WordWrap
                            text: "Si tu dispositivo muestra un código, revisa que sea el mismo que aparece en la pantalla."
                            font.family: "Montserrat"
                            font.weight: Grosor.contenido
                            font.pixelSize: 13
                            color: Qt.rgba(1, 1, 1, 0.7)
                        }
                    }

                    // Red, dispositivo, agregar o cancelar
                    Row {
                        visible: fila.enfocable && datos.clase !== "cancelar" && datos.clase !== "opcion"
                        x: 12
                        width: parent.width - 24
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 12
                        Icono {
                            anchors.verticalCenter: parent.verticalCenter
                            caminos: datos.clase === "red" ? Iconos.senal(datos.nivel || 1)
                                   : datos.clase === "agregar" ? [{ d: "M12 5v14M5 12h14" }]
                                   : Iconos.bluetooth(true)
                            color: datos.clase === "agregar" ? Qt.rgba(1, 1, 1, 0.75)
                                 : datos.modo === "conectado" ? "#7db8ff"
                                 : datos.modo === "antes" ? Qt.rgba(1, 1, 1, 0.6) : "white"
                        }
                        Text {
                            id: nombreFila
                            anchors.verticalCenter: parent.verticalCenter
                            // icono 20 + dos espacios de 12: así lo de la derecha queda a 12 del borde
                            width: parent.width - 20 - 24 - extra.width
                            elide: Text.ElideRight
                            text: datos.nombre || datos.texto || ""
                            font.family: "Montserrat"
                            font.pixelSize: 14
                            font.weight: Grosor.contenido
                            color: datos.modo === "antes" ? Qt.rgba(1, 1, 1, 0.85) : "white"
                        }
                        // A la derecha: "Conectada" · candado · "Abierta" · batería + "Desconectar" · "Conectar" · "Emparejar"
                        Row {
                            id: extra
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 8
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: text.length > 0
                                text: datos.clase === "red" ? (datos.conectada ? "Conectada" : datos.abierta ? "Abierta" : "")
                                    : datos.modo === "conectado" ? (datos.bateria >= 0 ? datos.bateria + " %" : "")
                                    : datos.modo === "antes" ? "Conectar" : ""
                                font.family: "Montserrat"
                                font.pixelSize: 12
                                font.weight: Grosor.contenido
                                color: datos.clase === "red" ? (datos.conectada ? "#b79cfe" : "#fe9565") : Qt.rgba(1, 1, 1, 0.7)
                            }
                            Icono {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: datos.clase === "red" && !datos.conectada && !datos.abierta
                                tamano: 15
                                caminos: [{ d: "M7.5 11V8a4.5 4.5 0 0 1 9 0v3M6 11h12a1 1 0 0 1 1 1v7a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1v-7a1 1 0 0 1 1-1zM12 14.5v2" }]
                                color: Qt.rgba(1, 1, 1, 0.55)
                            }
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: datos.modo === "conectado" || datos.modo === "nuevo"
                                width: textoAccion.implicitWidth + 24
                                height: 28
                                radius: 14
                                color: Qt.rgba(1, 1, 1, 0.08)
                                Text {
                                    id: textoAccion
                                    anchors.centerIn: parent
                                    text: datos.modo === "conectado" ? "Desconectar" : "Emparejar"
                                    font.family: "Montserrat"
                                    font.pixelSize: 12
                                    font.weight: Grosor.contenido
                                    color: "white"
                                }
                            }
                        }
                    }
                    // Opción del menú de una app (✓ si está marcada)
                    Text {
                        visible: datos.clase === "opcion"
                        x: 12
                        width: parent.width - 48
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: datos.texto || ""
                        font.family: "Montserrat"
                        font.pixelSize: 14
                        font.weight: Grosor.contenido
                        color: "white"
                    }
                    Icono {
                        visible: datos.clase === "opcion" && !!datos.marcada
                        x: parent.width - 30
                        anchors.verticalCenter: parent.verticalCenter
                        tamano: 16
                        caminos: Iconos.marca()
                        color: "#b79cfe"
                    }
                    Text {
                        visible: datos.clase === "cancelar"
                        anchors.centerIn: parent
                        text: "Cancelar"
                        font.family: "Montserrat"
                        font.pixelSize: 14
                        font.weight: Grosor.contenido
                        color: Qt.rgba(1, 1, 1, 0.75)
                    }

                    Aro { visible: fila.resaltada; radio: 16 }
                    MouseArea {
                        id: areaF
                        anchors.fill: parent
                        enabled: fila.enfocable
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: sub.activar(fila.datos)
                    }
                    Keys.onPressed: (e) => {
                        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                            sub.activar(fila.datos)
                            e.accepted = true
                        }
                    }
                }
            }
        }
    }

    // Al pie: "Más ajustes de Wi‑Fi" / "Más ajustes de Bluetooth" (por ahora, los Ajustes de Plasma)
    Item {
        id: mas
        x: 18
        y: parent.height - 18 - height
        width: parent.width - 36
        height: sub.tipo === "app" ? 0 : 44
        visible: sub.tipo !== "app"
        activeFocusOnTab: visible
        Accessible.role: Accessible.Link
        Accessible.name: textoMas.text
        readonly property bool resaltada: areaMas.containsMouse || activeFocus
        Rectangle { anchors.fill: parent; radius: 14; color: mas.resaltada ? "#26212b" : "transparent" }
        Text {
            id: textoMas
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: sub.tipo === "wifi" ? "Más ajustes de Wi‑Fi" : "Más ajustes de Bluetooth"
            font.family: "Montserrat"
            font.pixelSize: 13
            font.weight: Grosor.contenido
            color: Qt.rgba(1, 1, 1, 0.8)
        }
        Aro { visible: mas.resaltada; radio: 14 }
        MouseArea { id: areaMas; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: centro.masAjustes(sub.tipo) }
        Keys.onPressed: (e) => {
            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                centro.masAjustes(sub.tipo)
                e.accepted = true
            }
        }
    }
}
