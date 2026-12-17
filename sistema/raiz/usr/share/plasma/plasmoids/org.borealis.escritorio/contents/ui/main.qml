/*
 * Borealis OS · Iconos del escritorio (ficha os-ventanas v1 § 6; el prototipo manda).
 * Papelera (encendida) · Este PC · Mi carpeta (apagados), en una columna a la derecha:
 * a 20 px del borde y desde y 20, cada 104 px. Aura queda libre arriba a la izquierda.
 * Cada icono: zona de 92 de ancho y radio 16; icono Orbit de 52 con sombra (tema de iconos
 * Orbit, ficha borealis-iconos-orbit § 6); nombre 13/600 con sombra. Ratón encima: blanco 14 % + aro.
 * Elegido: tinte del color de énfasis. Clic elige; doble clic abre en Archivos; clic en otro
 * lugar quita la elección. La Papelera muestra si está vacía o tiene cosas.
 * Se dibuja en una capa propia sobre el fondo (debajo de las ventanas), pegada arriba a la derecha.
 */
import QtQuick
import Borealis.Texto
import QtQuick.Effects
import QtCore
import Qt.labs.folderlistmodel
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.layershell as LayerShell
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: raiz

    // La pieza en sí no ocupa lugar: todo va en la capa de la columna
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    fullRepresentation: Item {
        implicitWidth: 1
        implicitHeight: 1
    }

    readonly property color enfasis: Tema.base
    readonly property string casa: StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().replace("file://", "")

    // La Papelera: vacía o con cosas
    FolderListModel {
        id: papelera
        folder: "file://" + raiz.casa + "/.local/share/Trash/files"
        showDirs: true
        showHidden: true
        showDotAndDotDot: false
    }
    readonly property bool papeleraConCosas: papelera.count > 0

    readonly property var iconos: {
        const l = []
        if (Plasmoid.configuration.papelera)
            l.push({ id: "papelera", nombre: "Papelera", abrir: "trash:/" })
        if (Plasmoid.configuration.estePC)
            l.push({ id: "pc", nombre: "Este PC", abrir: "/" })
        if (Plasmoid.configuration.miCarpeta)
            l.push({ id: "casa", nombre: "Mi carpeta", abrir: raiz.casa })
        return l
    }
    property string elegido: ""
    // Clic en la Barra (lo avisa la Barra por el archivo compartido de Borealis): se quita la elección
    Settings {
        id: compartido
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/borealis-aura.conf"
        category: "Aura"
    }
    property string ultimoClicBarra: ""
    Timer {
        interval: 150
        repeat: true
        running: raiz.elegido !== ""
        onRunningChanged: if (running) raiz.ultimoClicBarra = String(compartido.value("clicEnBarra", ""))
        onTriggered: {
            const v = String(compartido.value("clicEnBarra", ""))
            if (v !== raiz.ultimoClicBarra)
                raiz.elegido = ""
        }
    }
    // Clic en una ventana o cambio de app: se quita la elección
    TaskManager.TasksModel {
        id: tareas
        onActiveTaskChanged: raiz.elegido = ""
    }

    P5Support.DataSource {
        id: ejecutar
        engine: "executable"
        connectedSources: []
        onNewData: (fuente, datos) => disconnectSource(fuente)
    }
    // Cambio de mezcla: el tema de iconos (carpetas del color) llega 1 a 3 s después, y Plasma no
    // vuelve a pedir un icono cuyo nombre no cambió (quedaba con la mezcla anterior). Igual que en
    // Archivos: se atenúan, se espera a que kdeglobals tenga el tema nuevo, se vacían un instante y
    // se vuelven a pedir; luego aparecen con el color nuevo.
    property bool iconosOcultos: false
    property bool recargandoIconos: false
    property string temaAntes: ""
    readonly property string mezclaVista: Tema.mezcla
    onMezclaVistaChanged: {
        raiz.iconosOcultos = true
        raiz.temaAntes = ""
        esperaIconos.vueltas = 0
        raiz.leerTemaIconos()
        esperaIconos.restart()
    }
    function leerTemaIconos() {
        leerTema.connectSource("kreadconfig6 --file kdeglobals --group Icons --key Theme")
    }
    P5Support.DataSource {
        id: leerTema
        engine: "executable"
        connectedSources: []
        onNewData: (fuente, datos) => {
            disconnectSource(fuente)
            const t = String(datos.stdout || "").trim()
            if (raiz.temaAntes === "")
                raiz.temaAntes = t || "-"
            else if (t !== raiz.temaAntes && esperaIconos.running) {
                esperaIconos.stop()
                recargaIconos.restart()
            }
        }
    }
    Timer {
        id: esperaIconos
        property int vueltas: 0
        interval: 400
        repeat: true
        onTriggered: {
            vueltas++
            // Si el tema no cambia (p. ej. dos mezclas con las mismas carpetas), a los 8 s se recarga igual
            if (vueltas > 20) {
                stop()
                recargaIconos.restart()
            } else {
                raiz.leerTemaIconos()
            }
        }
    }
    Timer {
        id: recargaIconos
        // Un respiro para que Plasma tome el tema nuevo antes de volver a pedir los iconos
        interval: 450
        onTriggered: {
            raiz.recargandoIconos = true
            Qt.callLater(() => {
                raiz.recargandoIconos = false
                raiz.iconosOcultos = false
            })
        }
    }

    // Abre en Archivos (Este PC abre la vista de discos)
    function abrir(icono) {
        raiz.elegido = ""
        const donde = icono.id === "pc" ? "equipo" : icono.abrir
        // "setsid -f": Archivos queda aparte y el comando termina al instante (si no, mientras la
        // ventana sigue abierta, el mismo pedido no se vuelve a correr)
        ejecutar.connectSource("setsid -f borealis-archivos '" + donde.replace(/'/g, "") + "'")
    }

    Window {
        id: columna
        visible: raiz.iconos.length > 0
        color: "transparent"
        flags: Qt.FramelessWindowHint
        // Columna: 20 arriba, 104 por icono y aire abajo para el aro (va 6 px por fuera del icono).
        // Con un icono elegido, la capa cubre todo el escritorio (debajo de las ventanas): así un
        // clic en el escritorio vacío llega aquí y quita la elección.
        width: raiz.elegido ? Screen.width : 20 + 92 + 20
        height: raiz.elegido ? Screen.height : 20 + raiz.iconos.length * 104
        LayerShell.Window.scope: "borealis-escritorio"
        // Sobre el fondo y debajo de las ventanas
        LayerShell.Window.layer: LayerShell.Window.LayerBottom
        LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorRight
        LayerShell.Window.exclusionZone: -1
        LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityOnDemand
        LayerShell.Window.activateOnShow: false
        // Clic en el escritorio vacío: se quita la elección
        MouseArea {
            anchors.fill: parent
            enabled: raiz.elegido !== ""
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onPressed: raiz.elegido = ""
        }

        Item {
            id: lista
            x: parent.width - 20 - 92
            y: 20
            width: 92
            height: parent.height - 20
            focus: true
            Keys.onReturnPressed: {
                const i = raiz.iconos.find(c => c.id === raiz.elegido)
                if (i)
                    raiz.abrir(i)
            }
            Keys.onEscapePressed: raiz.elegido = ""

            Repeater {
                model: raiz.iconos
                delegate: Item {
                    id: icono
                    required property var modelData
                    required property int index
                    readonly property bool encima: zona.containsMouse
                    readonly property bool esElegido: raiz.elegido === modelData.id
                    y: index * 104
                    width: 92
                    height: 92

                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.nombre + (modelData.id === "papelera" ? (raiz.papeleraConCosas ? ", con archivos" : ", vacía") : "")

                    // Fondo: encima blanco 14 %; elegido, tinte del color de énfasis
                    Rectangle {
                        anchors.fill: parent
                        radius: 16
                        color: icono.esElegido
                               ? Qt.rgba(raiz.enfasis.r * 0.26 + 0.74 * 23 / 255, raiz.enfasis.g * 0.26 + 0.74 * 21 / 255, raiz.enfasis.b * 0.26 + 0.74 * 25 / 255, 0.7)
                               : (icono.encima ? Qt.rgba(1, 1, 1, 0.14) : "transparent")
                    }
                    Aro {
                        visible: icono.encima
                        radio: 16
                    }

                    // Icono Orbit de 52 (lienzo «Kit de iconos» › En uso · F3), con sombra para no
                    // perderse en fondos claros (ficha Orbit § 6). La Papelera cambia si tiene cosas.
                    // La sombra va solo por fuera del dibujo: la Papelera es de cristal y, si no, la
                    // sombra se veía a través de ella.
                    Item {
                        id: cuadro
                        readonly property string nombreIcono: icono.modelData.id === "papelera"
                                ? (raiz.papeleraConCosas ? "user-trash-full" : "user-trash")
                                : (icono.modelData.id === "pc" ? "computer" : "user-home")
                        x: (parent.width - 52) / 2
                        y: 10
                        width: 52
                        height: 52
                        opacity: raiz.iconosOcultos ? 0.35 : 1
                        Behavior on opacity { NumberAnimation { duration: raiz.iconosOcultos ? 320 : 480; easing.type: Easing.InOutQuad } }

                        // Sombra: el dibujo en negro, desenfocado y 2 px más abajo, recortado donde está
                        // el dibujo. Sombra y recorte se dibujan en el mismo lienzo de 72 (10 de aire
                        // por lado), así quedan alineados exactos.
                        Item {
                            id: fuenteSombra
                            x: -10; y: -10; width: 72; height: 72
                            visible: false
                            layer.enabled: true
                            Kirigami.Icon { x: 10; y: 12; width: 52; height: 52; source: raiz.recargandoIconos ? "" : cuadro.nombreIcono }
                        }
                        Item {
                            id: molde
                            x: -10; y: -10; width: 72; height: 72
                            visible: false
                            layer.enabled: true
                            Kirigami.Icon { x: 10; y: 10; width: 52; height: 52; source: raiz.recargandoIconos ? "" : cuadro.nombreIcono }
                        }
                        MultiEffect {
                            x: -10; y: -10; width: 72; height: 72
                            source: fuenteSombra
                            autoPaddingEnabled: false
                            brightness: -1
                            blurEnabled: true
                            blurMax: 10
                            blur: 0.45
                            opacity: 0.55
                            maskEnabled: true
                            maskInverted: true
                            maskSource: molde
                            maskThresholdMin: 0.02
                            maskSpreadAtMin: 0
                        }
                        Kirigami.Icon {
                            anchors.fill: parent
                            source: raiz.recargandoIconos ? "" : cuadro.nombreIcono
                        }
                    }

                    // Nombre con sombra para leerse sobre cualquier fondo
                    Text {
                        id: nombre
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: cuadro.y + cuadro.height + 6
                        width: parent.width - 8
                        horizontalAlignment: Text.AlignHCenter
                        text: icono.modelData.nombre
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        lineHeight: 1.25
                        font.family: "Montserrat"
                        font.pixelSize: 13
                        font.weight: Grosor.contenido
                        color: "white"
                        layer.enabled: true
                        layer.effect: MultiEffect {
                            shadowEnabled: true
                            shadowColor: Qt.rgba(0, 0, 0, 0.8)
                            shadowBlur: 0.5
                            shadowVerticalOffset: 1
                            shadowHorizontalOffset: 0
                        }
                    }

                    MouseArea {
                        id: zona
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            raiz.elegido = icono.modelData.id
                            columna.requestActivate()
                            lista.forceActiveFocus()
                        }
                        onDoubleClicked: raiz.abrir(icono.modelData)
                    }
                }
            }
        }
    }
}
