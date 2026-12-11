// Borealis OS · Archivos · Este PC "Horizonte" (ficha os-archivos v1.2 § 0.1 Discos).
// Cada disco es una tarjeta con un cielo: lo libre es cielo con estrellas y lo usado es una
// aurora (Melon → Peach → Lily) que sube al abrir Este PC (600 ms). Una línea de luz blanca
// marca hasta dónde llega. Más del 90 %: Nova y "Casi llena".
// Se acomoda a la vista elegida: muy grandes / grandes = tarjetas con el cielo arriba;
// medianos / Contenido = píldoras con el cielo a la derecha; pequeños / Detalles = filas de 48.
import QtQuick
import QtQuick.Controls.Basic as C
import QtQuick.Effects
import org.kde.kirigami as Kirigami
import Borealis.Texto
import "iconos.js" as Iconos
import "formato.js" as Formato

Flickable {
    id: hz
    property string vista: "lg"
    property color acento: Tema.base
    property var discos: []
    signal abrir(string ruta)
    signal expulsar(string ruta, string nombre)
    signal menu(string ruta, real x, real y)
    // Cambiar el nombre del disco en su tarjeta (entrega 3 § 4)
    property string editando: ""
    property string nombrando: ""
    signal nombrado(string ruta, string nuevo)
    signal sinNombrar()
    signal pedirNombre(string ruta)
    signal abrirApp(string programa)
    QtObject {
        id: puntos
        property int n: 0
        readonly property string texto: [" ·", " ··", " ···"][n]
    }
    Timer {
        interval: 350
        repeat: true
        running: hz.nombrando !== ""
        onTriggered: puntos.n = (puntos.n + 1) % 3
    }

    // xl · lg · md · sm
    readonly property string forma: vista === "xl" ? "xl" : vista === "lg" ? "lg"
                                  : (vista === "sm" || vista === "det") ? "sm" : "md"
    readonly property bool arriba: forma === "xl" || forma === "lg"       // el cielo va arriba
    readonly property int hueco: forma === "sm" ? 12 : forma === "md" ? 12 : 14
    readonly property int huecoFilas: forma === "sm" ? 8 : hueco
    readonly property int anchoUtil: width - 32
    // Columnas: grandes y muy grandes de ancho fijo; las demás se estiran entre un mínimo y un máximo
    TextMetrics {
        id: medidaEspacio
        font.family: "Montserrat"
        font.pixelSize: 12
        font.weight: Font.Bold
        text: "999 GB libres de 999 GB"
    }
    readonly property int anchoTarjeta: {
        if (forma === "xl") return 270
        if (forma === "lg") return 210
        // Medianos: fijo, con lugar para "999 GB libres de 999 GB" (de ahí pasa a TB)
        if (forma === "md") return Math.max(330, 20 + 48 + 14 + Math.ceil(medidaEspacio.advanceWidth) + 8 + 14 + 104)
        const min = forma === "sm" ? 370 : 330, max = forma === "sm" ? 430 : 370
        const n = Math.max(1, Math.floor((anchoUtil + hueco) / (min + hueco)))
        return Math.max(Math.min(min, anchoUtil), Math.min(max, Math.floor((anchoUtil - hueco * (n - 1)) / n)))
    }

    contentWidth: width
    contentHeight: flujo.height + 32
    clip: true
    interactive: false
    boundsBehavior: Flickable.StopAtBounds
    C.ScrollBar.vertical: Desplazador {}

    // La aurora sube cada vez que se abre Este PC
    property real subida: 1
    Component.onCompleted: if (visible) animar()
    function animar() {
        subir.stop()
        subida = 0
        subir.start()
    }
    NumberAnimation {
        id: subir
        target: hz
        property: "subida"
        from: 0
        to: 1
        duration: 600
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1]
    }

    // Un disco que llega mientras Este PC está abierto: entra con un brillo del énfasis (1,6 s)
    property var conocidos: ({})
    property string recien: ""
    onDiscosChanged: {
        let nuevos = {}
        let llego = ""
        for (const d of discos) {
            nuevos[d.ruta] = true
            if (Object.keys(conocidos).length > 0 && !conocidos[d.ruta])
                llego = d.ruta
        }
        conocidos = nuevos
        if (llego !== "") {
            recien = llego
            olvidar.restart()
        }
    }
    Timer { id: olvidar; interval: 1700; onTriggered: hz.recien = "" }

    Flow {
        id: flujo
        x: 16
        y: 16
        width: hz.anchoUtil
        spacing: hz.hueco
        Repeater {
            model: hz.discos
            delegate: Tarjeta {}
        }
    }

    // Pequeñas estrellas en lugares fijos (las mismas para cada disco: semilla = % usado)
    function estrellas(semilla) {
        let l = [], x = semilla
        for (let k = 0; k < 14; ++k) {
            x = (x * 9301 + 49297) % 233280
            const a = x / 233280
            x = (x * 9301 + 49297) % 233280
            const b = x / 233280
            l.push({ x: a, y: b, t: b > 0.8 ? 2 : 1.3, o: 0.3 + a * 0.55 })
        }
        return l
    }

    component Tarjeta: Item {
        id: t
        required property var modelData
        required property int index
        readonly property real usado: modelData.total > 0 ? Math.max(0, Math.min(1, 1 - modelData.libre / modelData.total)) : 0
        readonly property int pc: Math.round(usado * 100)
        readonly property bool llena: pc > 90
        readonly property bool extraible: modelData.extraible === true
        readonly property bool nueva: hz.recien === modelData.ruta
        readonly property bool nube: modelData.nube === true
        // Nube sin cuota (Dropbox, Nextcloud): solo cielo. Con cuota (pCloud, MEGA): tarjeta normal
        readonly property bool sinCuota: nube && !(modelData.total > 0)
        // La app del servicio está cerrada: no se sincroniza
        readonly property bool dormida: nube && modelData.abierta === false
        readonly property bool editando: hz.visible && hz.editando !== "" && hz.editando === modelData.ruta
        readonly property string nombreVisto: hz.nombrando !== "" && hz.nombrando === modelData.ruta
                                              ? modelData.nombre + puntos.texto : modelData.nombre
        readonly property string tipo: modelData.ruta === "equipo" ? "Disco del sistema" : nube ? "Carpeta de nube"
                                     : extraible ? "Memoria USB" : "Disco"

        width: hz.anchoTarjeta
        // Alto fijo por forma (todas iguales, con o sin Expulsar): cielo + aire + nombre 28 + tipo 16 + espacio 16
        height: hz.forma === "xl" ? 150 + 52 + 28 + 6 + 16 + 6 + 16 + 18
              : hz.forma === "lg" ? 110 + 40 + 28 + 3 + 16 + 3 + 16 + 14
              : hz.forma === "sm" ? 48 : 88
        Accessible.role: Accessible.Button
        Accessible.name: modelData.nombre + ", " + pc + " % usado"
        activeFocusOnTab: true
        Keys.onReturnPressed: hz.abrir(modelData.ruta)
        Keys.onEnterPressed: hz.abrir(modelData.ruta)

        // Llegada: aparece, sube un poco y brilla del color de énfasis
        opacity: llegada.running ? llegadaOpacidad : 1
        property real llegadaOpacidad: 1
        property real brillo: 0
        transform: Translate { y: t.desplazo }
        property real desplazo: 0
        SequentialAnimation {
            id: llegada
            running: t.nueva
            ParallelAnimation {
                NumberAnimation { target: t; property: "llegadaOpacidad"; from: 0; to: 1; duration: 400; easing.type: Easing.OutCubic }
                NumberAnimation { target: t; property: "desplazo"; from: 10; to: 0; duration: 400; easing.type: Easing.OutCubic }
                NumberAnimation { target: t; property: "brillo"; from: 1; to: 0.8; duration: 400 }
            }
            NumberAnimation { target: t; property: "brillo"; to: 0; duration: 1200; easing.type: Easing.OutCubic }
        }
        onNuevaChanged: if (nueva) { subidaPropia = 0; propia.start() }
        // La aurora de la que llega sube sola (empieza 0,25 s después)
        property real subidaPropia: 1
        SequentialAnimation {
            id: propia
            PauseAnimation { duration: 250 }
            NumberAnimation { target: t; property: "subidaPropia"; from: 0; to: 1; duration: 600; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
        }
        readonly property real nivel: usado * hz.subida * subidaPropia

        // Brillo de llegada (anillo de 2 + halo)
        Rectangle {
            visible: t.brillo > 0
            anchors.fill: fondo
            anchors.margins: -2
            radius: fondo.radius + 2
            color: "transparent"
            border.width: 2
            border.color: Qt.rgba(hz.acento.r, hz.acento.g, hz.acento.b, 0.9 * t.brillo)
        }
        Rectangle {
            visible: t.brillo > 0
            anchors.fill: fondo
            anchors.margins: -14
            radius: fondo.radius + 14
            color: "transparent"
            border.width: 14
            border.color: Qt.rgba(hz.acento.r, hz.acento.g, hz.acento.b, 0.18 * t.brillo)
        }

        Rectangle {
            id: fondo
            anchors.fill: parent
            radius: hz.forma === "md" || hz.forma === "sm" ? height / 2 : 22
            color: encima.hovered ? "#26212b" : Qt.rgba(1, 1, 1, 0.05)

            // Forma de la tarjeta para recortar el cielo (solo el cielo pasa por la capa;
            // los textos quedan fuera para que se vean nítidos)
            Rectangle {
                id: mascara
                anchors.fill: parent
                radius: parent.radius
                visible: false
                layer.enabled: true
            }
            Item {
                anchors.fill: parent
                layer.enabled: true
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: mascara
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1
                }
            // --- El cielo ---------------------------------------------------------------
            Rectangle {
                id: cielo
                x: hz.arriba ? 0 : parent.width - width
                y: 0
                width: hz.arriba ? parent.width : hz.forma === "sm" ? 72 : 104
                height: hz.arriba ? (hz.forma === "xl" ? 150 : 110) : parent.height
                clip: true
                gradient: Gradient {
                    GradientStop { position: 0; color: "#0b0912" }
                    GradientStop { position: 1; color: "#211a33" }
                }
                Repeater {
                    model: hz.forma === "sm" ? [] : hz.estrellas(t.pc * 7 + 3)
                    delegate: Rectangle {
                        required property var modelData
                        x: modelData.x * cielo.width
                        y: modelData.y * cielo.height
                        width: modelData.t
                        height: modelData.t
                        radius: modelData.t / 2
                        color: "white"
                        opacity: modelData.o
                    }
                }
                // Aurora: lo usado
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: parent.height * t.nivel
                    gradient: Gradient {
                        GradientStop { position: 0; color: t.llena ? Qt.rgba(1, 111 / 255, 111 / 255, 0.15) : Qt.rgba(183 / 255, 156 / 255, 254 / 255, 0.16) }
                        GradientStop { position: 0.55; color: t.llena ? Qt.rgba(1, 111 / 255, 111 / 255, 0.5) : Qt.rgba(233 / 255, 151 / 255, 148 / 255, 0.55) }
                        GradientStop { position: 1; color: t.llena ? Qt.rgba(1, 111 / 255, 111 / 255, 0.9) : Qt.rgba(254 / 255, 149 / 255, 101 / 255, 0.9) }
                    }
                }
                // Línea de luz
                Rectangle {
                    width: parent.width
                    height: 6
                    y: parent.height * (1 - t.nivel) - 3
                    visible: t.nivel > 0.005
                    gradient: Gradient {
                        GradientStop { position: 0; color: "transparent" }
                        GradientStop { position: 0.5; color: t.llena ? Qt.rgba(1, 111 / 255, 111 / 255, 0.45) : Qt.rgba(233 / 255, 151 / 255, 148 / 255, 0.45) }
                        GradientStop { position: 1; color: "transparent" }
                    }
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 2
                        color: t.llena ? "#ff6f6f" : "white"
                    }
                }
            }
            }
            // Lo que va escrito sobre el cielo (fuera de la capa)
            Item {
                x: cielo.x
                y: cielo.y
                width: cielo.width
                height: cielo.height
                // Porcentaje: encima de la línea; si la aurora pasa de la mitad, debajo
                Row {
                    visible: !t.sinCuota              // la nube sin cuota no dice su espacio: solo cielo
                    // Grandes y muy grandes: a la derecha (a la izquierda queda el icono del disco y lo tapaba
                    // con poco uso). Casi llena: a la izquierda, porque "Casi llena" va arriba a la derecha.
                    x: hz.arriba && !t.llena ? parent.width - width - 14 : hz.forma === "md" ? 14 : 12
                    y: Math.round(hz.forma === "sm" ? (parent.height - height) / 2
                       : t.pc > 55 ? parent.height * (1 - t.nivel) + 30 - height
                       : parent.height * (1 - t.nivel) - 6 - height)
                    Text {
                        id: numeroPc
                        text: t.pc
                        font.family: "Montserrat"
                        font.pixelSize: hz.forma === "xl" ? 26 : hz.forma === "sm" ? 14 : 20
                        font.weight: Font.Bold
                        color: "white"
                        style: Text.Raised
                        styleColor: Qt.rgba(0, 0, 0, 0.35)
                    }
                    Text {
                        anchors.baseline: numeroPc.baseline
                        text: "%"
                        font.family: "Montserrat"
                        font.pixelSize: hz.forma === "sm" ? 10 : 12
                        font.weight: Font.Bold
                        color: "white"
                    }
                }
                // Nube con su app cerrada: "Abrir Dropbox" sobre el cielo (grandes y muy grandes; en los
                // demás tamaños está en el clic derecho)
                Rectangle {
                    visible: t.dormida && !!t.modelData.abrirCon && hz.arriba
                    x: parent.width - width - 12
                    y: parent.height - height - 12
                    width: textoAbrirNube.implicitWidth + 28
                    height: 32
                    radius: 16
                    color: sobreAbrirNube.hovered ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(1, 1, 1, 0.14)
                    Accessible.role: Accessible.Button
                    Accessible.name: textoAbrirNube.text
                    Text {
                        id: textoAbrirNube
                        anchors.centerIn: parent
                        text: "Abrir " + (t.modelData.servicio || "")
                        font.family: "Montserrat"
                        font.pixelSize: 13
                        font.weight: Grosor.boton
                        color: "white"
                    }
                    HoverHandler { id: sobreAbrirNube; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: hz.abrirApp(t.modelData.abrirCon) }
                }
                // "Casi llena" sobre el cielo (grandes, muy grandes y medianos)
                Rectangle {
                    visible: t.llena && hz.forma !== "sm"
                    x: hz.forma === "md" ? (parent.width - width) / 2 : parent.width - width - 10
                    y: hz.forma === "md" ? parent.height - height - 8 : 10
                    width: casi.implicitWidth + (hz.forma === "md" ? 16 : 18)
                    height: casi.implicitHeight + 6
                    radius: 10
                    color: Qt.rgba(15 / 255, 13 / 255, 18 / 255, 0.88)
                    border.color: "#ff6f6f"
                    Text {
                        id: casi
                        anchors.centerIn: parent
                        text: "Casi llena"
                        font.family: "Montserrat"
                        font.pixelSize: hz.forma === "md" ? 10 : 11
                        font.weight: Font.Bold
                        color: "#ff8a8a"
                    }
                }
            }

            // --- Icono del disco ------------------------------------------------------------
            Kirigami.Icon {
                id: icono
                readonly property int lado: hz.forma === "xl" ? 68 : hz.forma === "lg" ? 52 : hz.forma === "sm" ? 28 : 48
                width: lado
                height: lado
                x: hz.arriba ? 14 + (hz.forma === "xl" ? 4 : 0) : hz.forma === "sm" ? 12 : 20
                y: hz.arriba ? (hz.forma === "xl" ? 116 : 82) : (parent.height - lado) / 2
                // La nube lleva el icono de su servicio (regla de terceros); en gris si su app está cerrada
                source: t.modelData.ruta === "equipo" ? "drive-harddisk" : t.nube ? (t.modelData.iconoApp || "folder-cloud") : t.modelData.icono
                fallback: t.nube ? "folder-cloud" : "drive-harddisk"
                opacity: t.dormida ? 0.45 : 1
            }
            // Solo lectura: el ojo abajo a la derecha del icono del disco (avisos y permisos § 6)
            Emblema {
                tipo: t.modelData.soloLectura === true ? "ojo" : ""
                lado: icono.lado >= 64 ? 24 : icono.lado >= 48 ? 20 : 16
                fondo: "#211e24"
                x: icono.x + icono.width + 4 - lado
                y: icono.y + icono.height + 4 - lado
                z: 3
            }

            // --- Nombre, tipo y espacio ----------------------------------------------------
            Item {
                id: zonaTexto
                x: hz.arriba ? (hz.forma === "xl" ? 18 : 14) : icono.x + icono.width + (hz.forma === "sm" ? 12 : 14)
                y: hz.arriba ? cielo.height + (hz.forma === "xl" ? 52 : 40) : 0
                width: hz.arriba ? parent.width - 2 * x : cielo.x - x - (hz.forma === "sm" ? 12 : 14)
                height: hz.arriba ? texto.implicitHeight : parent.height

                Column {
                    id: texto
                    visible: hz.forma !== "sm"
                    width: parent.width
                    // Posición calculada (no con "anclas"): al cambiar de vista, un ancla que se suelta
                    // deja el texto donde estaba y luego salta
                    y: hz.arriba ? 0 : Math.round((parent.height - height) / 2)
                    spacing: hz.forma === "xl" ? 6 : hz.forma === "lg" ? 3 : 4
                    Row {
                        z: 2                              // el aviso del campo de nombre va encima de lo de abajo
                        width: parent.width
                        height: 28                        // el alto del botón Expulsar, lo tenga o no
                        spacing: 8
                        Text {
                            id: nombre
                            HoverHandler { id: sobreNombre }
                            Etiqueta { visible: nombre.truncated && sobreNombre.hovered; text: t.modelData.nombre; acento: hz.acento }
                            width: parent.width - (t.extraible ? 36 : 0)
                            anchors.verticalCenter: parent.verticalCenter
                            text: t.nombreVisto
                            elide: Text.ElideRight          // una sola línea: la tarjeta no crece
                            font.family: "Montserrat"
                            font.pixelSize: hz.forma === "xl" ? 17 : 15
                            font.weight: Grosor.titulo
                            color: t.editando ? "transparent" : "white"
                            Loader {
                                active: t.editando && hz.forma !== "sm"      // una sola tarjeta y un solo campo a la vez
                                anchors.verticalCenter: parent.verticalCenter
                                x: -6
                                sourceComponent: CampoNombre {
                                    readonly property var reglas: Formato.reglasDisco(t.modelData.formato)
                                    texto: t.modelData.nombre !== "Memoria USB" ? t.modelData.nombre : ""
                                    carpeta: true
                                    acento: hz.acento
                                    maximo: Math.max(120, t.width - 60)
                                    limite: reglas.limite
                                    prohibidos: reglas.prohibidos
                                    mayusculas: reglas.mayusculas
                                    avisarTildes: reglas.tildes
                        formato: reglas.nombre
                                    onListo: (nuevo) => hz.nombrado(t.modelData.ruta, nuevo)
                                    onCancelado: hz.sinNombrar()
                                }
                            }
                        }
                        BotonExpulsar { visible: t.extraible; lado: 28; ruta: t.modelData.ruta; nombre: t.modelData.nombre }
                    }
                    Text {
                        width: parent.width
                        height: 16
                        verticalAlignment: Text.AlignVCenter
                        text: t.tipo
                        elide: Text.ElideRight
                        font.family: "Montserrat"
                        font.pixelSize: 12
                        font.weight: Grosor.contenido
                        color: Qt.rgba(1, 1, 1, 0.55)
                    }
                    Text {
                        width: parent.width
                        height: 16
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                        textFormat: Text.StyledText
                        text: t.dormida ? "Abre " + t.modelData.servicio + " para sincronizar"
                              : t.sinCuota ? "Se sincroniza con su app"
                              : "<b>" + Formato.tamano(t.modelData.libre) + " libres</b> de " + Formato.tamano(t.modelData.total)
                        font.family: "Montserrat"
                        font.pixelSize: 12
                        font.weight: Grosor.contenido
                        color: Qt.rgba(1, 1, 1, 0.65)
                    }
                }
                // Pequeños: todo en una fila
                Row {
                    visible: hz.forma === "sm"
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    spacing: 10
                    Text {
                        id: nombreFila
                        HoverHandler { id: sobreNombreFila }
                        Etiqueta { visible: nombreFila.truncated && sobreNombreFila.hovered; text: t.modelData.nombre; acento: hz.acento }
                        width: parent.width - espacioFila.width - (t.extraible ? 36 : 0) - 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: t.nombreVisto
                        elide: Text.ElideRight
                        font.family: "Montserrat"
                        font.pixelSize: 14
                        font.weight: Grosor.titulo
                        color: t.editando ? "transparent" : "white"
                        Loader {
                                active: t.editando && hz.forma === "sm"
                                anchors.verticalCenter: parent.verticalCenter
                                x: -6
                                sourceComponent: CampoNombre {
                                    readonly property var reglas: Formato.reglasDisco(t.modelData.formato)
                                    texto: t.modelData.nombre !== "Memoria USB" ? t.modelData.nombre : ""
                                    carpeta: true
                                    acento: hz.acento
                                    maximo: Math.max(120, t.width - 60)
                                    limite: reglas.limite
                                    prohibidos: reglas.prohibidos
                                    mayusculas: reglas.mayusculas
                                    avisarTildes: reglas.tildes
                        formato: reglas.nombre
                                    onListo: (nuevo) => hz.nombrado(t.modelData.ruta, nuevo)
                                    onCancelado: hz.sinNombrar()
                                }
                            }
                    }
                    BotonExpulsar { visible: t.extraible; lado: 26; ruta: t.modelData.ruta; nombre: t.modelData.nombre }
                    Text {
                        id: espacioFila
                        anchors.verticalCenter: parent.verticalCenter
                        textFormat: Text.StyledText
                        text: t.dormida ? "Sin sincronizar" : t.sinCuota ? "Nube" : "<b>" + Formato.tamano(t.modelData.libre) + "</b> de " + Formato.tamano(t.modelData.total)
                        font.family: "Montserrat"
                        font.pixelSize: 12
                        font.weight: Grosor.contenido
                        color: Qt.rgba(1, 1, 1, 0.65)
                    }
                }
            }
        }
        Aro {
            visible: encima.hovered || t.activeFocus
            radio: fondo.radius
        }

        HoverHandler { id: encima }
        TapHandler {
            enabled: !t.editando
            acceptedButtons: Qt.LeftButton
            onTapped: t.forceActiveFocus()
            onDoubleTapped: hz.abrir(t.modelData.ruta)
        }
        // "F2" con la tarjeta elegida: cambiar el nombre
        Keys.onPressed: (e) => {
            if (e.key === Qt.Key_F2) {
                hz.pedirNombre(t.modelData.ruta)
                e.accepted = true
            }
        }
        TapHandler {
            acceptedButtons: Qt.RightButton
            onTapped: (p) => { const q = t.mapToItem(hz, p.position.x, p.position.y); hz.menu(t.modelData.ruta, q.x, q.y) }
        }

    }

    component BotonExpulsar: Rectangle {
        id: ej
        property int lado: 28
        property string ruta: ""
        property string nombre: ""
        width: lado
        height: lado
        radius: lado / 2
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
        color: Qt.rgba(1, 1, 1, sobre.hovered ? 0.16 : 0.08)
        Accessible.role: Accessible.Button
        Accessible.name: "Expulsar"
        Icono {
            anchors.centerIn: parent
            camino: Iconos.expulsar
            lado: 14
            trazo: 2
        }
        HoverHandler { id: sobre }
        TapHandler {
            gesturePolicy: TapHandler.WithinBounds     // que no abra el disco por detrás
            onTapped: hz.expulsar(ej.ruta, ej.nombre)
        }
        Etiqueta { visible: sobre.hovered; text: "Expulsar"; acento: hz.acento }
    }
}
