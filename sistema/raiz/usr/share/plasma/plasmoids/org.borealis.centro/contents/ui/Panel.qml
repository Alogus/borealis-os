/*
 * Borealis OS · El panel del Centro rápido (ficha os-centro-rapido § 3 a § 5; prototipo
 * docs/prototipos/centro/prototipo.html, que manda).
 * Ancho 400, radio 28, fondo rgba(23,21,25,0.92), borde 1 px blanco 14 %, relleno 18.
 * Crece desde su esquina de la Barra (320 ms, curva de entrada) y se cierra al revés.
 */
import QtQuick
import Borealis.Texto
import org.kde.kirigami as Kirigami
import "iconos.js" as Iconos

Item {
    id: panel
    property var centro
    property bool abierto: false
    property string confirmar: ""         // "apagar" · "reiniciar" · "sesion"
    property bool listaSalidas: false
    signal cerrado()

    width: 400
    height: caja.height
    focus: true

    function abrir(conTeclado) {
        subpanel.abierto = false
        confirmar = ""
        listaSalidas = false
        abierto = true
        if (conTeclado)
            Qt.callLater(() => botonWifi.forceActiveFocus(Qt.TabFocusReason))
        else
            panel.forceActiveFocus()
    }
    function cerrar() {
        if (!abierto)
            return
        abierto = false
        fin.restart()
    }
    Timer { id: fin; interval: 260; onTriggered: panel.cerrado() }

    // --- Navegación espacial con las flechas (como el prototipo) -------------------------
    function enfocables() {
        const l = [engrane, botonWifi, botonWifi.flecha, botonBluetooth, botonBluetooth.flecha,
                   botonAvion, botonCalida, botonAhorro, botonMicro, altavoz, sonido, salida]
        for (let i = 0; i < filasSalida.count; i++)
            l.push(filasSalida.itemAt(i))
        if (brillo.habilitado)
            l.push(brillo)
        for (let k = 0; k < filaApps.count; k++)
            l.push(filaApps.itemAt(k))
        if (confirmar)
            l.push(cancelar, aceptar)
        else
            for (let j = 0; j < filaApagado.count; j++)
                l.push(filaApagado.itemAt(j))
        return l.filter(x => x && x.visible)
    }
    function mover(tecla) {
        const lista = enfocables()
        const actual = lista.find(x => x.activeFocus)
        if (!actual) {
            lista[0].forceActiveFocus(Qt.TabFocusReason)
            return
        }
        const c = actual.mapToItem(panel, actual.width / 2, actual.height / 2)
        let mejor = null, distancia = 1e9
        for (const x of lista) {
            if (x === actual)
                continue
            const p = x.mapToItem(panel, x.width / 2, x.height / 2)
            const dx = p.x - c.x, dy = p.y - c.y
            const ok = tecla === Qt.Key_Left ? dx < -4 && Math.abs(dy) < actual.height / 2 + 4
                     : tecla === Qt.Key_Right ? dx > 4 && Math.abs(dy) < actual.height / 2 + 4
                     : tecla === Qt.Key_Up ? dy < -4 : dy > 4
            if (!ok)
                continue
            const d = (tecla === Qt.Key_Up || tecla === Qt.Key_Down) ? Math.abs(dy) + Math.abs(dx) * 2
                                                                     : Math.abs(dx) + Math.abs(dy) * 3
            if (d < distancia) {
                distancia = d
                mejor = x
            }
        }
        if (mejor)
            mejor.forceActiveFocus(Qt.TabFocusReason)
    }
    Keys.onPressed: (e) => {
        if (e.key === Qt.Key_Escape) {
            if (listaSalidas) {
                listaSalidas = false
                salida.forceActiveFocus(Qt.TabFocusReason)
            } else if (confirmar) {
                cancelarConfirmacion()
            } else {
                cerrar()
            }
            e.accepted = true
        } else if (e.key === Qt.Key_Left || e.key === Qt.Key_Right || e.key === Qt.Key_Up || e.key === Qt.Key_Down) {
            mover(e.key)
            e.accepted = true
        }
    }

    // Subpanel de Wi‑Fi o Bluetooth; al volver, el foco queda en su flecha
    function abrirSubpanel(cual) {
        confirmar = ""
        subpanel.abrir(cual)
        centro.decir(cual === "wifi" ? "Redes Wi‑Fi" : cual === "bluetooth" ? "Dispositivos Bluetooth"
                     : "Menú de " + (centro.appMenu ? centro.appMenu.nombre : "la app"))
    }
    function alVolver() {
        if (subpanel.tipo === "app") {
            for (let k = 0; k < filaApps.count; k++) {
                const a = filaApps.itemAt(k)
                if (a && centro.appMenu && a.servicio === centro.appMenu.servicio) {
                    a.forceActiveFocus(Qt.TabFocusReason)
                    return
                }
            }
            panel.forceActiveFocus()
            return
        }
        const flecha = subpanel.tipo === "wifi" ? botonWifi.flecha : botonBluetooth.flecha
        flecha.forceActiveFocus(Qt.TabFocusReason)
    }

    function pedirConfirmacion(accion) {
        confirmar = accion
        Qt.callLater(() => cancelar.forceActiveFocus(Qt.TabFocusReason))
        centro.decir(textoConfirmar.text + " Cancelar")
    }
    function cancelarConfirmacion() {
        const antes = confirmar
        confirmar = ""
        Qt.callLater(() => {
            for (let j = 0; j < filaApagado.count; j++)
                if (filaApagado.itemAt(j).accion === antes)
                    filaApagado.itemAt(j).forceActiveFocus(Qt.TabFocusReason)
        })
    }

    // --- La caja --------------------------------------------------------------------------
    Rectangle {
        id: caja
        width: 400
        height: columna.height + 36
        radius: 28
        color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.92)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.14)

        // Crece desde su esquina de la Barra (abajo a la derecha)
        transformOrigin: Item.BottomRight
        opacity: panel.abierto ? 1 : 0
        scale: panel.abierto ? 1 : 0.6
        transform: Translate { y: panel.abierto ? 0 : 20; Behavior on y { NumberAnimation { duration: panel.abierto ? 320 : 260; easing.type: Easing.BezierSpline; easing.bezierCurve: panel.abierto ? [0.22, 1, 0.36, 1, 1, 1] : [0.4, 0, 0.2, 1, 1, 1] } } }
        Behavior on opacity { NumberAnimation { duration: panel.abierto ? 180 : 200 } }
        Behavior on scale {
            NumberAnimation {
                duration: panel.abierto ? 320 : 260
                easing.type: Easing.BezierSpline
                easing.bezierCurve: panel.abierto ? [0.22, 1, 0.36, 1, 1, 1] : [0.4, 0, 0.2, 1, 1, 1]
            }
        }

        // Un clic en el fondo del panel (no en un control) le quita el foco a los controles
        MouseArea { anchors.fill: parent; onPressed: panel.forceActiveFocus() }

        Subpanel {
            id: subpanel
            anchors.fill: parent
            z: 10
            centro: panel.centro
            onVolver: panel.alVolver()
        }

        Column {
            id: columna
            x: 18
            y: 18
            width: 364

            // 1. Cabecera: batería y tiempo + engrane
            Item {
                width: parent.width
                height: 54
                Row {
                    x: 4
                    y: 2
                    spacing: 10
                    height: 40
                    Icono {
                        anchors.verticalCenter: parent.verticalCenter
                        tamano: 26
                        caminos: centro.hayBateria ? Iconos.bateria(centro.nivel, centro.cargando) : Iconos.enchufe()
                        color: centro.colorBateria
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Text {
                            text: centro.tituloBateria
                            font.family: "Montserrat"
                            font.pixelSize: 15
                            font.weight: Grosor.titulo
                            color: centro.colorBateria
                        }
                        Text {
                            visible: text.length > 0
                            text: centro.detalleBateria
                            font.family: "Montserrat"
                            font.pixelSize: 13
                            font.weight: Grosor.contenido
                            color: Qt.rgba(1, 1, 1, 0.7)
                        }
                    }
                }
                Redondo {
                    id: engrane
                    x: parent.width - width - 4
                    y: 2
                    caminos: Iconos.engrane()
                    nombre: "Ajustes"
                    onClic: centro.abrirAjustes()
                }
            }

            // 2. Seis botones del mismo ancho, en 2 columnas
            Grid {
                columns: 2
                spacing: 10
                readonly property real ancho: (parent.width - 10) / 2
                Boton {
                    id: botonWifi
                    width: parent.ancho
                    nombre: "Wi‑Fi"
                    habilitado: centro.hayWifi
                    encendido: centro.wifi && centro.hayWifi
                    estado: !centro.hayWifi ? "No disponible" : !centro.wifi ? "Apagado" : (centro.redWifi || "Sin conectar")
                    caminos: Iconos.wifi(encendido)
                    conFlecha: true
                    onClic: centro.ponerWifi(!centro.wifi)
                    onAbrirFlecha: panel.abrirSubpanel("wifi")
                }
                Boton {
                    id: botonBluetooth
                    width: parent.ancho
                    nombre: "Bluetooth"
                    habilitado: centro.hayBluetooth
                    encendido: centro.bluetooth && centro.hayBluetooth
                    estado: !centro.hayBluetooth ? "No disponible" : !centro.bluetooth ? "Apagado" : (centro.dispositivoBluetooth || "Encendido")
                    caminos: Iconos.bluetooth(encendido)
                    tinta: "#7db8ff"
                    suave: Qt.rgba(125 / 255, 184 / 255, 1, 0.16)
                    conFlecha: true
                    onClic: centro.ponerBluetooth(!centro.bluetooth)
                    onAbrirFlecha: panel.abrirSubpanel("bluetooth")
                }
                Boton {
                    id: botonAvion
                    width: parent.ancho
                    nombre: "Modo avión"
                    encendido: centro.avion
                    estado: centro.avion ? "Sin conexiones" : "Apagado"
                    caminos: Iconos.avion()
                    tinta: "#7db8ff"
                    suave: Qt.rgba(125 / 255, 184 / 255, 1, 0.16)
                    onClic: centro.ponerAvion(!centro.avion)
                }
                Boton {
                    id: botonCalida
                    width: parent.ancho
                    nombre: "Luz cálida"
                    encendido: centro.calida
                    estado: centro.calida ? "Encendida" : "Apagada"
                    caminos: Iconos.calida()
                    tinta: "#e99794"
                    suave: Qt.rgba(233 / 255, 151 / 255, 148 / 255, 0.18)
                    onClic: centro.ponerCalida(!centro.calida)
                }
                Boton {
                    id: botonAhorro
                    width: parent.ancho
                    nombre: "Ahorro"
                    Accessible.name: "Ahorro de energía, interruptor, " + (encendido ? "encendido" : "apagado")
                    habilitado: centro.hayAhorro
                    encendido: centro.ahorro
                    estado: !centro.hayAhorro ? "No disponible" : centro.ahorro ? "Batería rinde más" : "Apagado"
                    caminos: Iconos.ahorro()
                    tinta: "#7db8ff"
                    suave: Qt.rgba(125 / 255, 184 / 255, 1, 0.16)
                    onClic: centro.ponerAhorro(!centro.ahorro)
                }
                Boton {
                    id: botonMicro
                    width: parent.ancho
                    nombre: "Micrófono"
                    habilitado: centro.hayMicrofono
                    encendido: centro.microfono && centro.hayMicrofono
                    estado: !centro.hayMicrofono ? "No disponible" : centro.microfono ? "Disponible" : "Silenciado"
                    caminos: Iconos.microfono(encendido)
                    onClic: centro.ponerMicrofono(!centro.microfono)
                }
            }

            Item { width: 1; height: 12 }
            Rectangle { x: 4; width: parent.width - 8; height: 1; color: Qt.rgba(1, 1, 1, 0.14) }
            Item { width: 1; height: 12 }

            // 3. Sonido: altavoz (silencio) · deslizador · pastilla de salida
            Item {
                width: parent.width
                height: 52
                Redondo {
                    id: altavoz
                    x: 4
                    anchors.verticalCenter: parent.verticalCenter
                    caminos: Iconos.sonido(centro.volumenVisible)
                    nombre: centro.silencio ? "Quitar silencio" : "Silenciar"
                    onClic: centro.alternarSilencio()
                }
                Deslizador {
                    id: sonido
                    anchors.left: altavoz.right
                    anchors.leftMargin: 12
                    anchors.right: salida.left
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    nombre: "Sonido"
                    habilitado: centro.haySalida
                    valor: centro.volumenVisible
                    onCambiar: (v) => centro.ponerVolumen(v)
                }
                // Pastilla de salida: 30 de alto, radio 15
                Item {
                    id: salida
                    x: parent.width - width - 4
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(130, filaSalida.implicitWidth + 24)
                    height: 30
                    visible: centro.haySalida
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: "Salida de sonido: " + centro.nombreSalida
                    readonly property bool resaltada: areaSalida.containsMouse || activeFocus
                    Rectangle {
                        anchors.fill: parent
                        radius: 15
                        color: salida.resaltada ? "#26212b" : Qt.rgba(1, 1, 1, 0.08)
                    }
                    Row {
                        id: filaSalida
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            width: Math.min(implicitWidth, 86)
                            elide: Text.ElideRight
                            anchors.verticalCenter: parent.verticalCenter
                            text: centro.nombreSalida
                            font.family: "Montserrat"
                            font.pixelSize: 12
                            font.weight: Grosor.contenido
                            color: "white"
                        }
                        Icono { anchors.verticalCenter: parent.verticalCenter; tamano: 14; caminos: Iconos.abajo() }
                    }
                    Aro { visible: salida.resaltada; radio: 15 }
                    MouseArea {
                        id: areaSalida
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: centro.elegirSalida(panel)
                    }
                    Keys.onPressed: (e) => {
                        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                            centro.elegirSalida(panel)
                            e.accepted = true
                        }
                    }
                }
            }

            // Lista de salidas (cuando hay más de dos)
            Column {
                width: parent.width
                visible: panel.listaSalidas
                Repeater {
                    id: filasSalida
                    model: panel.listaSalidas ? centro.salidas : []
                    Item {
                        id: filaS
                        width: parent.width
                        height: 44
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: modelData.nombre + (modelData.actual ? ", en uso" : "")
                        readonly property bool resaltada: areaFila.containsMouse || activeFocus
                        Rectangle {
                            anchors.fill: parent
                            radius: 14
                            color: filaS.resaltada ? "#26212b" : modelData.actual ? Qt.rgba(183 / 255, 156 / 255, 254 / 255, 0.16) : "transparent"
                        }
                        Text {
                            x: 14
                            width: parent.width - 52
                            elide: Text.ElideRight
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.nombre
                            font.family: "Montserrat"
                            font.pixelSize: 14
                            font.weight: Grosor.contenido
                            color: "white"
                        }
                        Icono {
                            visible: modelData.actual
                            x: parent.width - 30
                            anchors.verticalCenter: parent.verticalCenter
                            tamano: 16
                            caminos: Iconos.marca()
                            color: "#b79cfe"
                        }
                        Aro { visible: filaS.resaltada; radio: 14 }
                        MouseArea {
                            id: areaFila
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { centro.usarSalida(modelData.objeto); panel.listaSalidas = false }
                        }
                        Keys.onPressed: (e) => {
                            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                                centro.usarSalida(modelData.objeto)
                                panel.listaSalidas = false
                                salida.forceActiveFocus(Qt.TabFocusReason)
                                e.accepted = true
                            }
                        }
                    }
                }
            }

            // 4. Brillo
            Item {
                width: parent.width
                height: 52
                Redondo {
                    id: sol
                    x: 4
                    anchors.verticalCenter: parent.verticalCenter
                    soloIcono: true
                    caminos: Iconos.brillo()
                    nombre: "Brillo"
                    opacity: brillo.habilitado ? 1 : 0.45
                }
                Deslizador {
                    id: brillo
                    anchors.left: sol.right
                    anchors.leftMargin: 12
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    nombre: "Brillo"
                    habilitado: centro.hayBrillo
                    valor: centro.brillo
                    onCambiar: (v) => centro.ponerBrillo(v)
                }
            }

            Item { width: 1; height: 12 }
            Rectangle { x: 4; width: parent.width - 8; height: 1; color: Qt.rgba(1, 1, 1, 0.14) }
            Item { width: 1; height: 12 }

            // Apps en segundo plano (ficha § 7): solo si hay alguna. Iconos de 28; clic = su menú.
            Column {
                width: parent.width
                visible: centro.appsFondo.length > 0
                Text {
                    x: 4
                    height: 26
                    text: "APPS EN SEGUNDO PLANO"
                    font.family: "Montserrat"
                    font.pixelSize: 12
                    font.weight: Grosor.titulo
                    font.letterSpacing: 12 * 0.08
                    color: Qt.rgba(1, 1, 1, 0.6)
                }
                Flow {
                    x: 4
                    width: parent.width - 8
                    spacing: 10
                    Repeater {
                        id: filaApps
                        model: centro.appsFondo
                        Item {
                            id: app
                            readonly property string servicio: modelData.servicio
                            width: 44
                            height: 44
                            activeFocusOnTab: true
                            Accessible.role: Accessible.Button
                            Accessible.name: modelData.nombre
                            readonly property bool resaltada: areaApp.containsMouse || activeFocus
                            Rectangle { anchors.fill: parent; radius: 14; color: app.resaltada ? "#26212b" : Qt.rgba(1, 1, 1, 0.08) }
                            Kirigami.Icon {
                                anchors.centerIn: parent
                                width: 28
                                height: 28
                                source: modelData.icono
                                fallback: modelData.respaldo
                            }
                            Aro { visible: app.resaltada; radio: 14 }
                            MouseArea {
                                id: areaApp
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                cursorShape: Qt.PointingHandCursor
                                onClicked: centro.menuApp(modelData, panel)
                            }
                            Keys.onPressed: (e) => {
                                if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space || e.key === Qt.Key_Menu) {
                                    centro.menuApp(modelData, panel)
                                    e.accepted = true
                                }
                            }
                        }
                    }
                }
                Item { width: 1; height: 12 }
            }

            // 5. Fila de apagado: Apagar · Reiniciar · Suspender · Bloquear · Cerrar sesión
            Item {
                width: parent.width
                height: 44
                Row {
                    visible: !panel.confirmar
                    x: 4
                    width: parent.width - 8
                    spacing: (width - 5 * 44) / 4
                    Repeater {
                        id: filaApagado
                        model: [
                            { accion: "apagar", nombre: "Apagar", caminos: Iconos.apagar() },
                            { accion: "reiniciar", nombre: "Reiniciar", caminos: Iconos.reiniciar() },
                            { accion: "suspender", nombre: "Suspender", caminos: Iconos.suspender() },
                            { accion: "bloquear", nombre: "Bloquear", caminos: Iconos.bloquear() },
                            { accion: "sesion", nombre: "Cerrar sesión", caminos: Iconos.sesion() }
                        ]
                        Redondo {
                            readonly property string accion: modelData.accion
                            lado: 44
                            etiqueta: true
                            nombre: modelData.nombre
                            caminos: modelData.caminos
                            onClic: {
                                if (accion === "bloquear" || accion === "suspender")
                                    centro.apagado(accion)
                                else
                                    panel.pedirConfirmacion(accion)
                            }
                        }
                    }
                }
                // Confirmar en la misma fila, con el foco en "Cancelar"
                Row {
                    visible: !!panel.confirmar
                    x: 4
                    width: parent.width - 8
                    height: 44
                    spacing: 10
                    Text {
                        id: textoConfirmar
                        width: parent.width - cancelar.width - aceptar.width - 20
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: panel.confirmar === "apagar" ? "¿Apagar el PC?"
                            : panel.confirmar === "reiniciar" ? "¿Reiniciar el PC?"
                            : "¿Cerrar sesión?"
                        font.family: "Montserrat"
                        font.pixelSize: 14
                        font.weight: Grosor.contenido
                        color: "white"
                    }
                    Pastilla {
                        id: cancelar
                        anchors.verticalCenter: parent.verticalCenter
                        texto: "Cancelar"
                        onClic: panel.cancelarConfirmacion()
                    }
                    Pastilla {
                        id: aceptar
                        anchors.verticalCenter: parent.verticalCenter
                        principal: true
                        texto: panel.confirmar === "apagar" ? (panel.centro.hayActualizacion ? "Actualizar y apagar" : "Apagar")
                            : panel.confirmar === "reiniciar" ? "Reiniciar" : "Cerrar sesión"
                        onClic: {
                            const a = panel.confirmar
                            panel.confirmar = ""
                            centro.apagado(a)
                        }
                    }
                }
            }
        }
    }
}
