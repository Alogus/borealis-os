/*
 * Borealis OS · Ajustes › Apariencia (os-ajustes § 7.1 y § 8; os-fondo-propio § 1; os-parche-color-enfasis § 6;
 * os-fondos-pantalla § 5).
 * FONDOS › "Fondo del escritorio": fila con el nombre del elegido; abre un subpanel con miniaturas (§ 7.1):
 *   primero "Tu imagen" (elegir o arrastrar una imagen), luego tus imágenes (la más reciente primero, con
 *   "×" para quitarlas) y luego los fondos de Borealis. La elegida con fondo #3C3448 y un check con el
 *   degradado de la mezcla. "Enfocar = ver": ratón encima o foco de teclado pone ese fondo en el escritorio
 *   real (sin guardar); al salir vuelve el elegido. Clic, "Enter" o "Espacio" lo elige y lo guarda.
 *   Flechas en las 4 direcciones; "Suprimir" quita una imagen tuya.
 * "Tu imagen" (os-fondo-propio § 1.2): vista previa con la imagen ya en el escritorio, Llenar · Completa,
 *   aviso si es pequeña, Cancelar · Usar como fondo. Borealis guarda una copia (comando borealis-fondo).
 * COLOR › "Color de énfasis": una mezcla que se ve en todo el sistema (menú flotante con los círculos).
 * Fondo de bloqueo, protector, sonidos y efectos llegan con su ficha.
 */
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import QtQuick.Dialogs
import QtCore
import Borealis.Texto
import "../iconos.js" as Iconos
import "../fondos.js" as Fondos
import ".."

Item {
    id: ap
    width: parent ? parent.width : 0
    height: ajustes.sub === "fondos" ? subFondos.height : ajustes.sub === "propia" ? subPropia.height : principal.height

    readonly property string cruz: "M7 7l10 10M17 7L7 17"
    readonly property string mas: "M12 5v14M5 12h14"

    // --- Fondos -------------------------------------------------------------------------------
    // El fondo elegido: una carpeta de /usr/share/wallpapers o la ruta de una imagen tuya
    property string fondo: sistema.leer("borealisrc", "Apariencia", "Fondo", Fondos.predeterminado)
    property string fondoMostrado: fondo
    property string fondoPedido: ""
    // Tus imágenes: [{ ruta, modo }], la más reciente primero (las lee borealis-fondo)
    property var propias: []
    readonly property var modelo: [{ tipo: "agregar", carpeta: "+", nombre: "Tu imagen", linea: "Desde tus archivos" }]
        .concat(propias.map(p => ({ tipo: "propia", carpeta: p.ruta, modo: p.modo, nombre: ap.nombreArchivo(p.ruta, false), linea: "Tuya" })))
        .concat(Fondos.lista.map(f => ({ tipo: "borealis", carpeta: f.carpeta, nombre: f.nombre, linea: "" })))
    readonly property string nombreFondo: {
        if (fondo.startsWith("/"))
            return nombreArchivo(fondo, false)
        const f = Fondos.lista.find(x => x.carpeta === fondo)
        return f ? f.nombre : fondo
    }
    property string errorFondo: ""

    function nombreArchivo(ruta, conExtension) {
        const n = String(ruta).split("/").pop()
        return conExtension || n.lastIndexOf(".") <= 0 ? n : n.substring(0, n.lastIndexOf("."))
    }
    function modoDe(ruta) {
        const p = propias.find(x => x.ruta === ruta)
        return p ? p.modo : "llenar"
    }
    function cargarPropias() { sistema.preguntar("fondo-propias", "borealis-fondo", ["propias"]) }
    Component.onCompleted: {
        cargarPropias()
        if (ajustes.pedidoFondo !== "")
            Qt.callLater(ap.atenderPedido)
    }
    // Ajustes abierto con "fondo:<ruta>": la vista previa de esa imagen (con su modo si ya es tuya)
    function atenderPedido() {
        const ruta = ajustes.pedidoFondo
        ajustes.pedidoFondo = ""
        if (ruta.startsWith("/"))
            abrirPrevia(ruta, modoDe(ruta))
    }
    Connections {
        target: ajustes
        function onPedidoFondoChanged() {
            if (ajustes.pedidoFondo !== "" && ajustes.seccion === "apariencia")
                Qt.callLater(ap.atenderPedido)
        }
    }

    function argumentos(id, guardar) {
        const a = id.startsWith("/") ? ["imagen", id, modoDe(id)] : [id]
        if (!guardar)
            a.push("vista")
        return a
    }
    function mostrarFondo(id, guardar) {
        if (id === fondoMostrado && !guardar)
            return
        if (id === fondoMostrado) {
            sistema.escribir("borealisrc", "Apariencia", "Fondo", id)
            return
        }
        fondoMostrado = id
        sistema.ejecutar("borealis-fondo", argumentos(id, guardar))
    }
    function pedirFondo(id) {
        fondoPedido = id
        esperaFondo.restart()
    }
    // Un respiro antes de mostrarlo: pasar el ratón de largo no cambia el escritorio
    Timer {
        id: esperaFondo
        interval: 250
        onTriggered: ap.mostrarFondo(ap.fondoPedido !== "" ? ap.fondoPedido : ap.fondo, false)
    }
    // Al salir de los fondos (o cerrar Ajustes) en plena vista previa, vuelve el elegido
    Connections {
        target: ajustes
        function onSubChanged() {
            if (ajustes.sub !== "fondos" && ajustes.sub !== "propia") {
                ap.fondoPedido = ""
                ap.previa = ""
                esperaFondo.stop()
                ap.mostrarFondo(ap.fondo, false)
            }
        }
    }
    Component.onDestruction: {
        if (fondoMostrado !== fondo)
            sistema.ejecutar("borealis-fondo", argumentos(fondo, false))
    }
    Connections {
        target: sistema
        function onRespuesta(id, texto) {
            if (id === "fondo-propias") {
                ap.propias = String(texto).split("\n").filter(l => l.indexOf("\t") > 0)
                    .map(l => ({ ruta: l.split("\t")[0], modo: l.split("\t")[1] }))
            } else if (id === "fondo-usar") {
                const destino = String(texto).trim()
                if (!destino.startsWith("/")) {
                    ap.errorFondo = "No pudimos abrir esa imagen. Prueba con otra."
                    ap.volverALaCuadricula("+")
                    return
                }
                ap.fondo = destino
                ap.fondoMostrado = destino
                ap.previa = ""
                ap.cargarPropias()
                ap.volverALaCuadricula(destino)
            } else if (id === "fondo-quitar") {
                ap.cargarPropias()
            }
        }
    }

    function abrirFondos() {
        ajustes.abrirSub("fondos", "Fondo del escritorio", filaFondo)
        enfocarTarjeta(fondo)
    }
    function enfocarTarjeta(id) {
        // El foco va a la miniatura pedida (tras armarse la cuadrícula)
        Qt.callLater(() => {
            const t = cuadricula.tarjeta(ap.modelo.findIndex(x => x.carpeta === id))
            if (t) ajustes.enfocarFila(t)
        })
    }
    function volverALaCuadricula(id) {
        ajustes.volverA = null
        ajustes.abrirSub("fondos", "Fondo del escritorio", filaFondo)
        if (ap.fondoMostrado !== ap.fondo)
            ap.mostrarFondo(ap.fondo, false)
        // Espera a que la lista nueva de tus imágenes llegue antes de enfocar
        enfocarLuego.id = id
        enfocarLuego.restart()
    }
    Timer {
        id: enfocarLuego
        property string id: ""
        interval: 250
        onTriggered: ap.enfocarTarjeta(id)
    }

    // --- Tu imagen ----------------------------------------------------------------------------
    property string previa: ""                  // la imagen que se está viendo (original o copia tuya)
    property string previaModo: "llenar"
    readonly property var extensiones: ["jpg", "jpeg", "png", "webp", "heic", "heif", "avif", "bmp"]
    function recibir(url) {
        errorFondo = ""
        const ruta = decodeURIComponent(String(url).replace(/^file:\/\//, ""))
        const ext = ruta.indexOf(".") > 0 ? ruta.split(".").pop().toLowerCase() : ""
        if (!ruta.startsWith("/") || extensiones.indexOf(ext) < 0) {
            errorFondo = "Eso no es una imagen. Prueba con una foto JPG, PNG o WebP."
            return
        }
        abrirPrevia(ruta, "llenar")
    }
    function abrirPrevia(ruta, modo) {
        previa = ruta
        previaModo = modo
        esperaFondo.stop()
        ajustes.abrirSub("propia", "Tu imagen", filaFondo)
        ajustes.volverA = () => ap.cancelarPrevia()
        mostrarPrevia()
    }
    function mostrarPrevia() {
        fondoMostrado = "previa"
        sistema.ejecutar("borealis-fondo", ["imagen", previa, previaModo, "vista"])
    }
    function cancelarPrevia() {
        const era = previa
        previa = ""
        volverALaCuadricula(era.startsWith("/") && propias.find(x => x.ruta === era) ? era : "+")
    }
    function usarPrevia() {
        sistema.preguntar("fondo-usar", "borealis-fondo", ["usar", previa, previaModo])
    }
    function quitar(ruta) {
        if (fondo === ruta) {
            fondo = Fondos.predeterminado
            fondoMostrado = fondo
        }
        propias = propias.filter(x => x.ruta !== ruta)
        sistema.preguntar("fondo-quitar", "borealis-fondo", ["quitar", ruta])
    }
    FileDialog {
        id: elegirArchivo
        title: "Elige una imagen"
        nameFilters: ["Imágenes (*.jpg *.jpeg *.png *.webp *.heic *.heif *.avif *.bmp *.JPG *.JPEG *.PNG *.WEBP *.HEIC)"]
        currentFolder: StandardPaths.writableLocation(StandardPaths.PicturesLocation)
        onAccepted: ap.recibir(selectedFile)
    }

    Column {
        id: principal
        visible: ajustes.sub === ""
        width: parent.width

        Seccion { titulo: "Fondos"; tinta: Tema.deSeccion(ajustes.lily, Tema.mezcla); separador: false }
        Fila {
            id: filaFondo
            titulo: "Fondo del escritorio"
            valor: ap.nombreFondo
            conFlecha: true
            Accessible.name: "Fondo del escritorio, " + ap.nombreFondo
            onActivar: ap.abrirFondos()
        }

        Seccion { titulo: "Color"; tinta: Tema.deSeccion(ajustes.melon, Tema.mezcla) }
        Fila {
            id: filaMezcla
            titulo: "Color de énfasis"
            detalle: "Todo el sistema"
            Accessible.name: "Color de énfasis, " + Tema.mezcla + ", lista"
            onActivar: ajustes.abrirMenu(filaMezcla, Tema.mezclas.map(m => ({ valor: m.nombre, texto: m.nombre, mezcla: m })),
                                         Tema.mezcla, (v) => Tema.mezcla = v)
            // "● Neptune ⌄" en una pastilla
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: contenido.implicitWidth + 26
                height: 36
                radius: 18
                color: Qt.rgba(1, 1, 1, 0.08)
                Row {
                    id: contenido
                    x: 14
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 14
                        height: 14
                        radius: 7
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: Tema.uno }
                            GradientStop { position: 0.55; color: Tema.medio }
                            GradientStop { position: 1; color: Tema.dos }
                        }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Tema.mezcla
                        font.family: "Montserrat"
                        font.pixelSize: 15
                        font.weight: Grosor.contenido
                        color: "white"
                    }
                    Icono {
                        anchors.verticalCenter: parent.verticalCenter
                        camino: Iconos.abajo
                        lado: 16
                        trazo: 2
                        tinta: Qt.rgba(1, 1, 1, 0.7)
                    }
                }
            }
        }
    }

    // Subpanel: Fondo del escritorio (§ 7.1 y os-fondo-propio § 1.1)
    Column {
        id: subFondos
        visible: ajustes.sub === "fondos"
        width: parent.width
        Text {
            x: 20
            width: parent.width - 40
            topPadding: 4
            bottomPadding: ap.errorFondo !== "" ? 6 : 16
            wrapMode: Text.Wrap
            text: "Pasa el ratón para verlo detrás de Ajustes · clic para elegirlo · o arrastra aquí una imagen"
            font.family: "Montserrat"
            font.pixelSize: 15
            font.weight: Grosor.contenido
            color: Qt.rgba(1, 1, 1, 0.74)
        }
        Text {
            visible: ap.errorFondo !== ""
            x: 20
            width: parent.width - 40
            bottomPadding: 14
            wrapMode: Text.Wrap
            text: ap.errorFondo
            font.family: "Montserrat"
            font.pixelSize: 14
            font.weight: Grosor.contenido
            color: "#fe9565"
        }
        Flow {
            id: cuadricula
            x: 20
            width: parent.width - 40
            spacing: 16
            bottomPadding: 20
            // 4 por fila que llenan el ancho (pedido de Andrés: sin espacio sobrante a la derecha); si el
            // panel es angosto y no caben de al menos 160, 3 (o menos)
            readonly property int porFila: Math.max(1, Math.min(4, Math.floor((width + spacing) / (160 + spacing))))
            readonly property real anchoTarjeta: Math.floor((width - (porFila - 1) * spacing) / porFila)
            function tarjeta(i) {
                return i >= 0 && i < repetidor.count ? repetidor.itemAt(i) : null
            }
            Repeater {
                id: repetidor
                model: ap.modelo
                delegate: Item {
                    id: tarjeta
                    required property var modelData
                    required property int index
                    readonly property bool esAgregar: modelData.tipo === "agregar"
                    readonly property bool esPropia: modelData.tipo === "propia"
                    // Para el teclado de Ajustes: es una "fila" del panel
                    readonly property bool esFila: true
                    readonly property bool fija: false
                    readonly property bool elegida: !esAgregar && modelData.carpeta === ap.fondo
                    readonly property bool enfocada: ajustes.porTeclado && ajustes.filaActual === tarjeta && ajustes.region === "panel"
                    readonly property bool encima: zona.containsMouse || enfocada || quitarZona.containsMouse
                    signal activar()
                    onActivar: {
                        ap.errorFondo = ""
                        if (esAgregar) {
                            elegirArchivo.open()
                            return
                        }
                        esperaFondo.stop()
                        ap.fondo = modelData.carpeta
                        ap.mostrarFondo(modelData.carpeta, true)
                    }
                    function suprimir() { if (esPropia) ap.quitar(modelData.carpeta) }
                    function ir(i) {
                        const t = cuadricula.tarjeta(i)
                        if (t) ajustes.enfocarFila(t)
                        return !!t
                    }
                    function izquierda() { if (index > 0) ir(index - 1); return true }
                    function derecha() { ir(index + 1); return true }
                    function arriba() { ir(index - cuadricula.porFila); return true }
                    function abajo() { ir(index + cuadricula.porFila); return true }
                    // Enfocar con el teclado también lo muestra en el escritorio
                    onEnfocadaChanged: if (enfocada && !esAgregar) ap.pedirFondo(modelData.carpeta)
                    Accessible.role: esAgregar ? Accessible.Button : Accessible.RadioButton
                    Accessible.name: esAgregar ? "Tu imagen, agregar una imagen desde tus archivos"
                                               : modelData.nombre + (esPropia ? ", tuya" : "") + (elegida ? ", elegido" : "")
                    Accessible.onPressAction: activar()

                    width: cuadricula.anchoTarjeta
                    height: 10 + miniatura.height + 8 + nombre.implicitHeight + (linea.visible ? 2 + linea.implicitHeight : 0) + 10

                    Rectangle {
                        anchors.fill: parent
                        radius: 18
                        color: tarjeta.elegida ? "#3c3448" : Qt.rgba(1, 1, 1, 0.06)
                        Behavior on color { ColorAnimation { duration: 180 } }
                        Aro { visible: tarjeta.encima; radio: 18 }
                    }
                    Item {
                        id: miniatura
                        x: 10
                        y: 10
                        width: tarjeta.width - 20
                        height: Math.round(width * 9 / 16)

                        // "Tu imagen": recuadro punteado con "+" y "Agregar una imagen"
                        Rectangle {
                            visible: tarjeta.esAgregar
                            anchors.fill: parent
                            radius: 12
                            color: Qt.rgba(1, 1, 1, 0.03)
                        }
                        Shape {
                            visible: tarjeta.esAgregar
                            anchors.fill: parent
                            preferredRendererType: Shape.CurveRenderer
                            ShapePath {
                                strokeColor: Qt.rgba(1, 1, 1, 0.3)
                                strokeWidth: 2
                                strokeStyle: ShapePath.DashLine
                                dashPattern: [3, 3]
                                fillColor: "transparent"
                                PathRectangle { x: 1; y: 1; width: miniatura.width - 2; height: miniatura.height - 2; radius: 11 }
                            }
                        }
                        Column {
                            visible: tarjeta.esAgregar
                            anchors.centerIn: parent
                            spacing: 6
                            Icono {
                                anchors.horizontalCenter: parent.horizontalCenter
                                camino: ap.mas
                                lado: 22
                                trazo: 2
                                tinta: Qt.rgba(1, 1, 1, 0.8)
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "Agregar una imagen"
                                font.family: "Montserrat"
                                font.pixelSize: 12
                                font.weight: Grosor.boton
                                color: Qt.rgba(1, 1, 1, 0.8)
                            }
                        }

                        // Fondos e imágenes tuyas: la miniatura (las tuyas respetan Llenar o Completa)
                        Rectangle {
                            visible: !tarjeta.esAgregar
                            anchors.fill: parent
                            radius: 12
                            color: tarjeta.esPropia && tarjeta.modelData.modo === "completa" ? "#171519" : Qt.rgba(1, 1, 1, 0.06)
                        }
                        Image {
                            visible: !tarjeta.esAgregar
                            anchors.fill: parent
                            source: tarjeta.esAgregar ? ""
                                  : tarjeta.esPropia ? "file://" + tarjeta.modelData.carpeta
                                  : "file:///usr/share/wallpapers/" + tarjeta.modelData.carpeta + "/contents/screenshot.png"
                            sourceSize: Qt.size(480, 270)
                            fillMode: tarjeta.esPropia && tarjeta.modelData.modo === "completa" ? Image.PreserveAspectFit : Image.PreserveAspectCrop
                            asynchronous: true
                            layer.enabled: status === Image.Ready
                            layer.effect: MultiEffect { maskEnabled: true; maskSource: mascara }
                        }
                        Rectangle { id: mascara; anchors.fill: parent; radius: 12; visible: false; layer.enabled: true }
                        // Check de la elegida: círculo de 26 con el degradado de la mezcla, check en Night
                        Rectangle {
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.margins: 7
                            width: 26
                            height: 26
                            radius: 13
                            scale: tarjeta.elegida ? 1 : 0.6
                            opacity: tarjeta.elegida ? 1 : 0
                            Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
                            Behavior on opacity { NumberAnimation { duration: 160 } }
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: Tema.uno }
                                GradientStop { position: 0.55; color: Tema.medio }
                                GradientStop { position: 1; color: Tema.dos }
                            }
                            Icono {
                                anchors.centerIn: parent
                                camino: Iconos.check
                                lado: 14
                                trazo: 2.6
                                tinta: "#171519"
                            }
                        }
                    }
                    Text {
                        id: nombre
                        x: 10
                        anchors.top: miniatura.bottom
                        anchors.topMargin: 8
                        width: tarjeta.width - 20
                        text: tarjeta.modelData.nombre
                        elide: Text.ElideRight
                        font.family: "Montserrat"
                        font.pixelSize: 14
                        font.weight: Grosor.boton
                        color: "white"
                    }
                    Text {
                        id: linea
                        visible: tarjeta.modelData.linea !== ""
                        x: 10
                        anchors.top: nombre.bottom
                        anchors.topMargin: 2
                        width: tarjeta.width - 20
                        text: tarjeta.modelData.linea
                        elide: Text.ElideRight
                        font.family: "Montserrat"
                        font.pixelSize: 11
                        font.weight: Grosor.contenido
                        color: Qt.rgba(1, 1, 1, 0.6)
                    }
                    MouseArea {
                        id: zona
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onContainsMouseChanged: if (!tarjeta.esAgregar) ap.pedirFondo(containsMouse ? tarjeta.modelData.carpeta : "")
                        onClicked: (m) => {
                            ajustes.enfocarFila(tarjeta)
                            if (m.button === Qt.RightButton) {
                                // Tus imágenes: "Cómo se acomoda…" abre de nuevo la vista previa
                                if (tarjeta.esPropia)
                                    ajustes.abrirMenu(tarjeta, [{ valor: "acomodar", texto: "Cómo se acomoda…" }], "",
                                                      (v) => ap.abrirPrevia(tarjeta.modelData.carpeta, tarjeta.modelData.modo))
                                return
                            }
                            tarjeta.activar()
                        }
                    }
                    // Tus imágenes: "×" arriba a la izquierda (círculo de 24, Night al 85 %) para quitarla
                    Rectangle {
                        visible: tarjeta.esPropia && tarjeta.encima
                        x: miniatura.x + 7
                        y: miniatura.y + 7
                        width: 24
                        height: 24
                        radius: 12
                        color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, quitarZona.containsMouse ? 1 : 0.85)
                        Icono {
                            anchors.centerIn: parent
                            camino: ap.cruz
                            lado: 12
                            trazo: 2
                            tinta: "white"
                        }
                        MouseArea {
                            id: quitarZona
                            anchors.fill: parent
                            anchors.margins: -4
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ap.quitar(tarjeta.modelData.carpeta)
                        }
                        // Etiqueta emergente
                        Rectangle {
                            visible: quitarZona.containsMouse
                            x: 0
                            y: parent.height + 6
                            width: etiqueta.implicitWidth + 20
                            height: 28
                            radius: 14
                            color: "#2a2430"
                            Text {
                                id: etiqueta
                                anchors.centerIn: parent
                                text: "Quitar de la lista"
                                font.family: "Montserrat"
                                font.pixelSize: 12
                                font.weight: Grosor.contenido
                                color: "white"
                            }
                        }
                    }
                }
            }
        }
        // Arrastrar una imagen sobre el subpanel hace lo mismo que "Tu imagen"
    }
    DropArea {
        id: soltar
        visible: ajustes.sub === "fondos"
        anchors.fill: subFondos
        onEntered: (d) => { d.accepted = d.hasUrls }
        onDropped: (d) => { if (d.hasUrls && d.urls.length) ap.recibir(d.urls[0]) }
        // Mientras se arrastra encima: borde punteado Lily de 2
        Shape {
            visible: soltar.containsDrag
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "#b79cfe"
                strokeWidth: 2
                strokeStyle: ShapePath.DashLine
                dashPattern: [3, 3]
                fillColor: Qt.rgba(183 / 255, 156 / 255, 254 / 255, 0.04)
                PathRectangle { x: 1; y: 1; width: soltar.width - 2; height: soltar.height - 2; radius: 18 }
            }
        }
    }

    // Subpanel: Tu imagen (os-fondo-propio § 1.2)
    Column {
        id: subPropia
        visible: ajustes.sub === "propia"
        width: parent.width
        spacing: 0
        // Tamaño de la pantalla en píxeles reales, para avisar si la imagen es pequeña
        readonly property int pantallaAncho: Math.round(Screen.width * Screen.devicePixelRatio)
        readonly property int pantallaAlto: Math.round(Screen.height * Screen.devicePixelRatio)
        readonly property bool pequena: medida.status === Image.Ready
                                        && (medida.implicitWidth < pantallaAncho || medida.implicitHeight < pantallaAlto)
        // La imagen a su tamaño real (solo para leer sus medidas)
        Image {
            id: medida
            visible: false
            width: 0
            height: 0
            source: ap.previa !== "" ? "file://" + ap.previa : ""
            asynchronous: true
            onStatusChanged: {
                if (status === Image.Error && ajustes.sub === "propia") {
                    ap.errorFondo = "No pudimos abrir esa imagen. Prueba con otra."
                    ap.cancelarPrevia()
                }
            }
        }
        Text {
            x: 20
            width: parent.width - 40
            topPadding: 4
            bottomPadding: 16
            wrapMode: Text.Wrap
            text: "Así se ve en tu escritorio. Míralo también detrás de Ajustes."
            font.family: "Montserrat"
            font.pixelSize: 15
            font.weight: Grosor.contenido
            color: Qt.rgba(1, 1, 1, 0.74)
        }
        // Vista grande: todo el ancho menos 40, alto 270, radio 16, borde blanco 12 %
        Item {
            x: 20
            width: parent.width - 40
            height: 270
            Rectangle {
                anchors.fill: parent
                radius: 16
                color: ap.previaModo === "completa" ? "#171519" : Qt.rgba(1, 1, 1, 0.06)
            }
            Image {
                anchors.fill: parent
                source: ap.previa !== "" ? "file://" + ap.previa : ""
                sourceSize: Qt.size(1280, 720)
                fillMode: ap.previaModo === "completa" ? Image.PreserveAspectFit : Image.PreserveAspectCrop
                asynchronous: true
                layer.enabled: status === Image.Ready
                layer.effect: MultiEffect { maskEnabled: true; maskSource: mascaraGrande }
            }
            Rectangle { id: mascaraGrande; anchors.fill: parent; radius: 16; visible: false; layer.enabled: true }
            Rectangle {
                anchors.fill: parent
                radius: 16
                color: "transparent"
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.12)
            }
        }
        Item { width: 1; height: 12 }
        FilaSelector {
            titulo: "Cómo se acomoda"
            detalle: ap.previaModo === "completa" ? "Se ve completa; lo que sobra a los lados va en Night."
                                                  : "Llena la pantalla; puede recortar un poco los bordes."
            opciones: [{ valor: "llenar", texto: "Llenar" }, { valor: "completa", texto: "Completa" }]
            actual: ap.previaModo
            onElegir: (v) => { ap.previaModo = v; ap.mostrarPrevia() }
        }
        // Imagen pequeña: franja Melon (no bloquea)
        Item {
            visible: subPropia.pequena
            width: parent.width
            height: franja.height + 12
            Rectangle {
                id: franja
                x: 20
                y: 6
                width: parent.width - 40
                height: textoFranja.implicitHeight + 24
                radius: 16
                color: Qt.rgba(254 / 255, 149 / 255, 101 / 255, 0.14)
                border.width: 1
                border.color: Qt.rgba(254 / 255, 149 / 255, 101 / 255, 0.45)
                Text {
                    id: textoFranja
                    x: 16
                    y: 12
                    width: parent.width - 32
                    wrapMode: Text.Wrap
                    text: "Esta imagen es pequeña para tu pantalla (" + subPropia.pantallaAncho + " × " + subPropia.pantallaAlto
                          + ") y puede verse borrosa. Puedes usarla igual."
                    font.family: "Montserrat"
                    font.pixelSize: 14
                    font.weight: Grosor.contenido
                    color: "white"
                }
            }
        }
        Text {
            x: 20
            width: parent.width - 40
            topPadding: 8
            bottomPadding: 16
            wrapMode: Text.Wrap
            text: ap.nombreArchivo(ap.previa, true)
                  + (medida.status === Image.Ready ? " · " + medida.implicitWidth + " × " + medida.implicitHeight : "")
                  + ". Borealis guarda una copia: puedes mover o borrar el archivo original."
            font.family: "Montserrat"
            font.pixelSize: 13
            font.weight: Grosor.contenido
            color: Qt.rgba(1, 1, 1, 0.55)
        }
        Row {
            x: 20
            spacing: 12
            bottomPadding: 20
            Boton { texto: "Cancelar"; onActivar: ajustes.volverDeSub() }
            Boton { texto: "Usar como fondo"; principal: true; onActivar: ap.usarPrevia() }
        }
    }
}
