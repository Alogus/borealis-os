/*
 * Borealis OS · Iconos del escritorio (ficha os-ventanas v1 § 6; el prototipo manda).
 * Papelera (encendida) · Este PC · Mi carpeta (apagados), en una columna a la derecha:
 * a 20 px del borde y desde y 20, cada 104 px. Aura queda libre arriba a la izquierda.
 * Cada icono: zona de 92 de ancho y radio 16; cuadro de 56 de vidrio oscuro con el icono de línea
 * de 30 en el color de énfasis; nombre 13/600 con sombra. Ratón encima: blanco 14 % + aro.
 * Elegido: tinte del color de énfasis. Clic elige; doble clic abre en Archivos; clic en otro
 * lugar quita la elección. La Papelera muestra si está vacía o tiene cosas.
 * Se dibuja en una capa propia sobre el fondo (debajo de las ventanas), pegada arriba a la derecha.
 */
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import QtCore
import Qt.labs.folderlistmodel
import org.kde.plasma.plasmoid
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

    readonly property color enfasis: "#b79cfe"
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

    // Iconos de línea del prototipo
    readonly property var dibujos: ({
        papelera: "M5 7h14M9.5 7V5a1 1 0 0 1 1-1h3a1 1 0 0 1 1 1v2M6.5 7l.8 11.5a1.5 1.5 0 0 0 1.5 1.5h6.4a1.5 1.5 0 0 0 1.5-1.5L17.5 7",
        papeleraCosas: "M10 11v5M14 11v5",
        pc: "M5 5h14a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2zM9 20.5h6M12 17v3.5",
        casa: "M4 11l8-6.5 8 6.5v8a1.5 1.5 0 0 1-1.5 1.5h-13A1.5 1.5 0 0 1 4 19zM9.5 20.5V14h5v6.5"
    })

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
    // Abre en Archivos (Dolphin mientras no exista la app Archivos de Borealis)
    function abrir(icono) {
        raiz.elegido = ""
        ejecutar.connectSource("dolphin --new-window '" + icono.abrir.replace(/'/g, "") + "'")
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

                    // Cuadro de vidrio oscuro con el icono en el color de énfasis
                    Rectangle {
                        id: cuadro
                        x: (parent.width - 56) / 2
                        y: 8
                        width: 56
                        height: 56
                        radius: 16
                        color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.62)
                        Shape {
                            anchors.centerIn: parent
                            width: 30
                            height: 30
                            preferredRendererType: Shape.CurveRenderer
                            ShapePath {
                                scale: Qt.size(30 / 24, 30 / 24)
                                strokeColor: raiz.enfasis
                                strokeWidth: 1.6
                                capStyle: ShapePath.RoundCap
                                joinStyle: ShapePath.RoundJoin
                                fillColor: "transparent"
                                PathSvg {
                                    path: raiz.dibujos[icono.modelData.id]
                                          + (icono.modelData.id === "papelera" && raiz.papeleraConCosas ? " " + raiz.dibujos.papeleraCosas : "")
                                }
                            }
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
                        font.weight: Font.DemiBold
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
