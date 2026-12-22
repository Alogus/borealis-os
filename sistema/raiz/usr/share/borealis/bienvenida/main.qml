/*
 * Borealis OS · Bienvenida (ficha os-bienvenida v3; el prototipo manda salvo en lo marcado 🆕).
 * La v3 parte el primer uso en dos: la Bienvenida (6 pasos, Preparando y Tu PC está listo) y la app
 * Conoce Borealis (fondo, color, Barra, escritorio, recorrido, privacidad y Apoya; entrega aparte).
 * Modos (sistema.modo):
 *   completa  los 6 pasos; en Preparando se aplica lo elegido en la sesión: tamaño de la Barra (según el
 *             ancho, ya con la escala nueva), negrita y reducir movimiento; lo demás (ciudad, texto grande,
 *             contraste, lector, teclado en pantalla) queda guardado en ~/.config/borealisrc [Bienvenida]
 *             hasta que exista su ajuste. La escala se aplica al elegirla en el paso 6.
 *   repetir   Ajustes › Sistema › Repetir la bienvenida: el recorrido de la v2.1 (privacidad, fondo,
 *             tamaño, Conoce, Apoya y Todo listo) hasta que exista la app Conoce Borealis.
 *   ensayo    se recorre entera sin cambiar nada; arriba, pastillas para saltar y "Cerrar ensayo".
 *   primera   primer arranque, en la sesión especial: pasos 1 a 5 con el Wi-Fi de verdad; al terminar el 5
 *             pone idioma, teclado y hora, crea la cuenta (pantalla "cuenta") y sale de la sesión.
 *   continuar al entrar por primera vez a la cuenta nueva: paso 6 (escala), Preparando y Tu PC está
 *             listo, con lo elegido en 1 a 5.
 * Accesibilidad cambia la Bienvenida al instante (Texto grande, negrita, contraste, reducir movimiento).
 */
import QtQuick
import QtQuick.Window
import QtQuick.Effects
import Borealis.Texto
import "datos.js" as Datos

Window {
    id: bv
    visible: true
    visibility: Window.FullScreen
    width: Screen.width
    height: Screen.height
    color: "#171519"
    title: "Bienvenida"

    // ── Cómo se ve (Accesibilidad, paso 1) ──
    property bool teclado: false                 // la persona usa el teclado: se ven los aros y "Enter"
    property bool grande: false
    property bool negrita: false
    property bool contraste: false
    property bool lector: false
    property bool reducir: false
    property bool tecladoPantalla: false         // encendido = Siempre; apagado = Automático
    readonly property int pesoContenido: negrita ? 700 : Grosor.contenido
    readonly property int pesoBoton: negrita ? 700 : Grosor.boton
    readonly property int pesoTitulo: 700
    function tam(n) { return Math.round(n * (grande ? 1.15 : 1)) }
    function ms(n) { return reducir ? 0 : n }
    function blanco(a) { return Qt.rgba(1, 1, 1, contraste ? Math.max(a, 0.95) : a) }

    // ── Lo que la persona elige ──
    property int ciudad: 0
    property string idioma: "es"
    property string distribucion: "Español (Latinoamérica)"
    property string red: ""
    property int avatar: 0
    property string nombre: ""
    property string modoClave: "clave"           // clave · pin
    property string clave: ""                    // solo en memoria, hasta crear la cuenta
    property int fondo: 0
    property bool fondoCambiado: false           // repetir: si no lo toca, se queda su fondo (aunque sea una imagen suya)
    onFondoChanged: fondoCambiado = true
    property string tamano: "normal"
    readonly property string modo: sistema.modo  // completa · repetir · ensayo
    readonly property var textos: Datos.textos[idioma] || Datos.textos.es
    readonly property string saludo: "Buenos días" + (nombre.trim() ? ", " + nombre.trim() : "")
    readonly property string carpetaFondo: Datos.fondos[fondo].carpeta
    Component.onCompleted: {
        tamFondo = tamFondo                      // fija la medida del fondo (deja de seguir a la pantalla)
        // 🆕 Compacto viene elegido si el ancho lógico de la pantalla es menor a 1440 (§ 3 › 8)
        tamano = Screen.width < 1440 ? "compacto" : "normal"
        if (modo === "repetir") {
            // Sin crear la cuenta ni pedir la ciudad: su nombre, su fondo y su tamaño de ahora
            nombre = sistema.nombreReal
            tamano = sistema.leer("borealisrc", "Escritorio", "Tamano", "Normal").toLowerCase() === "compacto" ? "compacto" : "normal"
            const guardado = sistema.leer("borealisrc", "Apariencia", "Fondo", Datos.predeterminado)
            for (let i = 0; i < Datos.fondos.length; i++)
                if (Datos.fondos[i].carpeta === guardado)
                    fondo = i
            fondoCambiado = false
            actual = mostrado = "p6"
        }
        if (modo === "continuar") {
            // Lo elegido en los pasos 1 a 5, antes de entrar a la cuenta
            const e = sistema.elegidoAntes()
            nombre = e.nombre || sistema.nombreReal
            ciudad = e.ciudad || 0
            idioma = e.idioma || "es"
            avatar = e.avatar || 0
            grande = !!e.grande; negrita = !!e.negrita; contraste = !!e.contraste
            lector = !!e.lector; reducir = !!e.reducir; tecladoPantalla = !!e.tecladoPantalla
            red = e.red || ""
            fondoCambiado = false
            actual = mostrado = "escala"
        }
        pagina.source = archivo(mostrado)
    }

    // ── Las pantallas, en orden ──
    readonly property var orden: modo === "primera" ? ["p1", "p2", "p3", "p4", "p5", "cuenta"]
                               : modo === "repetir" ? ["p6", "p7", "p8", "preparando", "c1", "c2", "c3", "c4", "apoya", "listo"]
                               : (modo === "continuar" ? [] : ["p1", "p2", "p3", "p4", "p5"]).concat(["escala", "preparando", "listo"])
    readonly property int totalPasos: modo === "repetir" ? 8 : 6      // los puntos de arriba y el lector
    readonly property var nombres: ({ p1: "1 Bienvenida", p2: "2 Tu lugar", p3: "3 Nombre", p4: "4 Conexión",
                                      p5: "5 Protege", escala: "6 Escala", p6: "6 Privacidad", p7: "7 Fondo", p8: "8 Tamaño",
                                      preparando: "Preparando", c1: "Conoce 1", c2: "Conoce 2", c3: "Conoce 3",
                                      c4: "Conoce 4", apoya: "Apoya", listo: modo === "repetir" ? "Todo listo" : "Tu PC está listo" })
    property string actual: "p1"                 // a dónde va
    property string mostrado: "p1"               // lo que se ve (cambia a mitad del cambio de paso)
    property bool accesibilidad: false
    readonly property bool enVentana: mostrado !== "preparando" && mostrado !== "listo" && mostrado !== "cuenta"

    function archivo(id) {
        if (/^c[1-4]$/.test(id))       // c1 a c4 (ojo: "cuenta" también empieza con c)
            return "Conoce.qml"
        return ({ p1: "Paso1.qml", p2: "Paso2.qml", p3: "Paso3.qml", p4: "Paso4.qml", p5: "Paso5.qml",
                  escala: "Escala.qml", p6: "Paso6.qml", p7: "Paso7.qml", p8: "Paso8.qml", preparando: "Preparando.qml",
                  apoya: "Apoya.qml", listo: "Listo.qml", cuenta: "Cuenta.qml" })[id]
    }
    function ir(id) {
        if (id === actual && !cambio.running)
            return
        accesibilidad = false
        actual = id
        cambio.restart()
    }
    function siguiente() {
        const i = orden.indexOf(actual)
        if (i < orden.length - 1)
            ir(orden[i + 1])
    }
    function atras() {
        if (actual === orden[0] || actual === "preparando" || actual === "listo" || actual === "cuenta")
            return
        if (actual === "c1")
            return ir("p8")
        ir(orden[orden.indexOf(actual) - 1])
    }
    function terminar() {
        // "Ir al escritorio" (o "Empezar" en repetir): aplica la escala, se cierra y Aura saluda (en el
        // ensayo solo se cierra)
        if (aplicandoEscala || saliendo)
            return
        if (modo === "repetir") {
            cerrar()
            return
        }
        // Sin cortes: 1) se desvanece el contenido y queda el fondo desenfocado y oscuro (si KDE lo estira
        // un momento al cambiar la escala, no se nota); 2) cambia la escala y se espera a que todo, también
        // el escritorio de atrás, se redibuje; 3) el fondo se aclara y enfoca (el mismo del escritorio) y
        // la Bienvenida se cierra
        saliendo = true
        antesDeSalir.start()
    }
    property bool saliendo: false
    property bool revelando: false
    Timer {
        id: antesDeSalir
        interval: bv.ms(340)
        onTriggered: bv.aplicarEscala()
    }
    Timer {
        id: redibujar                            // deja que la Bienvenida y el escritorio se redibujen
        interval: 600
        onTriggered: {
            bv.revelando = true
            alCerrar.start()
        }
    }
    Timer {
        id: alCerrar                             // el fondo termina de enfocarse
        interval: bv.ms(480)
        onTriggered: bv.cerrar()
    }
    onEscalaLista: if (saliendo) redibujar.start()
    function cerrar() {
        sistema.pedirSaludo()
        if (modo !== "repetir" && typeof sistema.abrirConoce === "function")
            sistema.abrirConoce()
        Qt.quit()
    }

    // ── Paso 6 · ¿Cómo lo ves mejor? (escala global de kscreen) ──
    // En el paso 6 solo cambia la Bienvenida: crece o se encoge desde su centro hasta el tamaño exacto que
    // tendrá (zoomVista). La escala de verdad, que cambia todo el PC, se aplica una sola vez al tocar
    // "Ir al escritorio". Aplicarla en el paso 6 dejaba ver detrás el escritorio y la Barra cambiando
    // (KDE estira por medio segundo la imagen vieja de la ventana) antes de que la persona llegue ahí
    // (prueba en la VM, 2026-12-19; anotado para diseño).
    property int escala: 0                       // -1 Más espacio · 0 Recomendada · 1 Más grande
    property var escalaBase: null                // [{ nombre, escala, recomendada }], al llegar al paso 6
    property real escalaInicial: 0               // la escala que tenía la pantalla al llegar al paso 6
    property real escalaAplicada: 0              // la escala que tiene la pantalla ahora (0: sin leer)
    property bool aplicandoEscala: false
    function leerEscala() {
        // (el programa de antes no sabe leer las pantallas: con borealis-prueba solo se simula)
        if (escalaBase === null) {
            escalaBase = typeof sistema.pantallas === "function" ? sistema.pantallas() : []
            // "Recomendada" es la que KDE calcula para la pantalla (no la que tiene ahora: puede haber
            // quedado de antes); la Bienvenida se ve desde ya a ese tamaño
            escalaInicial = escalaAplicada = escalaBase.length > 0 ? escalaBase[0].escala : 1
            // Si ya tiene elegida una de las tres (por ejemplo, al repetirla), esa viene marcada
            for (const e of [-1, 1])
                if (Math.abs(factorEscala(e) - escalaInicial) < 0.01)
                    escala = e
        }
    }
    // La imagen del fondo se carga una sola vez, a la medida real de la pantalla: con la escala nueva no
    // se vuelve a cargar (se notaba el fondo cambiando al ir al escritorio)
    property size tamFondo: Qt.size(Math.round(Screen.width * Screen.devicePixelRatio),
                                             Math.round(Screen.height * Screen.devicePixelRatio))
    // El desenfoque se mide en tamaños de la interfaz: con la escala nueva se compensa para verse igual
    readonly property real compensaEscala: escalaAplicada > 0 ? escalaInicial / escalaAplicada : 1
    function factorEscala(e) {
        const b = escalaBase && escalaBase.length > 0 ? (escalaBase[0].recomendada || escalaBase[0].escala) : 1
        return Math.max(0.75, b + 0.25 * e)      // siempre las tres opciones (Andrés, 2026-12-19): al 100 %, Más espacio es 75 %
    }
    // Cuánto se agranda la Bienvenida para verse como se verá con la escala elegida
    readonly property real zoomVista: sistema.ensayo ? [0.92, 1, 1.08][escala + 1]
                                    : escalaAplicada > 0 ? factorEscala(escala) / escalaAplicada : 1
    function elegirEscala(e) {
        if (e !== escala && !aplicandoEscala)
            escala = e
    }
    // "Ir al escritorio": aplica la escala elegida a todo el PC y después cierra
    function aplicarEscala() {
        const args = []
        if (!sistema.ensayo && Math.abs(factorEscala(escala) - escalaAplicada) > 0.01)
            for (const p of escalaBase || [])
                args.push("output." + p.nombre + ".scale." + Math.max(0.75, (p.recomendada || p.escala) + 0.25 * escala))
        if (args.length === 0) {
            Qt.callLater(escalaLista)
            return
        }
        aplicandoEscala = true
        esperaEscala.restart()
        sistema.correr("escala", "kscreen-doctor", args)
    }
    signal escalaLista()
    function terminarEscala() {
        if (!aplicandoEscala)
            return
        esperaEscala.stop()
        // La pantalla ya tiene la escala nueva: la Bienvenida vuelve a su tamaño normal (sin animar)
        escalaAplicada = factorEscala(escala)
        aplicandoEscala = false
        escalaLista()
    }
    // La escala nueva se nota en que la pantalla cambia de medida lógica
    onWidthChanged: if (aplicandoEscala) terminarEscala()
    onHeightChanged: if (aplicandoEscala) terminarEscala()
    Timer {
        id: esperaEscala                         // si la escala no llega, la Bienvenida igual se cierra
        interval: 3000
        onTriggered: bv.terminarEscala()
    }

    // ── Aplicar lo elegido (lo llama Preparando). En el ensayo no cambia nada. ──
    property int pendientes: 0
    signal aplicado()
    function aplicar() {
        // Fuera de repetir, el tamaño de la Barra se elige en Conoce Borealis; mientras, Compacto si el
        // ancho lógico (ya con la escala nueva) es menor a 1440
        if (modo !== "repetir")
            tamano = Screen.width * (escalaAplicada > 0 ? escalaAplicada / factorEscala(escala) : 1) < 1440 ? "compacto" : "normal"
        const tareas = [["tamano", "borealis-barra", [tamano]]]
        // El fondo solo si lo cambió (repetir); si no, queda el predeterminado o el suyo
        if (fondoCambiado)
            tareas.push(["fondo", "borealis-fondo", [carpetaFondo]])
        if (modo === "completa" || modo === "continuar") {
            if (negrita && !sistema.ensayo)
                Grosor.nivel = "negrita"
            if (reducir)
                sistema.guardar("kdeglobals", "KDE", "AnimationDurationFactor", "0", true)
            // Guardado para cuando exista su ajuste (y la ciudad, para el clima de Aura)
            const c = Datos.ciudades[ciudad]
            sistema.guardar("borealisrc", "Bienvenida", "Ciudad", c[0] + ", " + c[1])
            sistema.guardar("borealisrc", "Bienvenida", "ZonaHoraria", c[2])
            sistema.guardar("borealisrc", "Bienvenida", "TextoGrande", grande ? "true" : "false")
            sistema.guardar("borealisrc", "Bienvenida", "AltoContraste", contraste ? "true" : "false")
            sistema.guardar("borealisrc", "Bienvenida", "Lector", lector ? "true" : "false")
            sistema.guardar("borealisrc", "Bienvenida", "TecladoPantalla", tecladoPantalla ? "Siempre" : "Automatico")
        }
        sistema.guardar("borealisrc", "Bienvenida", "Hecha", "true")
        const conAvatar = modo === "continuar"
        pendientes = tareas.length + (conAvatar ? 1 : 0)
        for (const t of tareas)
            sistema.correr(t[0], t[1], t[2])
        // El avatar elegido en el paso 3 pasa a ser la foto de tu cuenta
        if (conAvatar) {
            fotoAvatar.grabToImage(r => {
                const ruta = sistema.rutaAvatar()
                if (r.saveToFile(ruta))
                    sistema.ponerAvatar(ruta)
                bv.tareaHecha("avatar", true)
            }, Qt.size(256, 256))
        }
    }
    function tareaHecha(id, bien) {
        if (!bien)
            console.warn("Bienvenida: no se pudo aplicar", id)
        pendientes--
        if (pendientes <= 0)
            aplicado()
    }
    Connections {
        target: sistema
        function onTerminado(id, bien) {
            if (id === "escala") {
                if (!bien) {
                    console.warn("Bienvenida: no se pudo cambiar la escala")
                    bv.terminarEscala()
                }
                return                           // si salió bien, se espera a que la pantalla cambie de medida
            }
            bv.tareaHecha(id, bien)
        }
    }

    // Lo elegido en los pasos 1 a 5 que sigue en la cuenta nueva (la clave no va aquí)
    function elegido() {
        return { nombre: nombre.trim(), ciudad: ciudad, idioma: idioma, avatar: avatar, red: red,
                 grande: grande, negrita: negrita, contraste: contraste, lector: lector, reducir: reducir,
                 tecladoPantalla: tecladoPantalla }
    }
    // Al terminar el paso 5 (primer arranque): idioma, teclado y hora de todo el equipo
    function aplicarRegion() {
        const c = Datos.ciudades[ciudad]
        const k = Datos.xkb[distribucion] || ["us", ""]
        sistema.aplicarRegion(Datos.locale(idioma, c), k[0], k[1], c[2])
    }

    // Cambio de paso: el contenido sale bajando 12 px (200 ms) y el nuevo entra subiendo 12 px (380 ms)
    SequentialAnimation {
        id: cambio
        ParallelAnimation {
            NumberAnimation { target: capa; property: "opacity"; to: 0; duration: bv.ms(200); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.4, 0, 0.2, 1, 1, 1] }
            NumberAnimation { target: capa; property: "corrida"; to: 12; duration: bv.ms(200); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.4, 0, 0.2, 1, 1, 1] }
        }
        ScriptAction {
            script: {
                bv.mostrado = bv.actual
                pagina.source = ""
                if (bv.enVentana)
                    pagina.source = bv.archivo(bv.mostrado)
                capa.corrida = 12
                bv.enfocarPagina()
            }
        }
        ParallelAnimation {
            NumberAnimation { target: capa; property: "opacity"; to: 1; duration: bv.ms(380); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
            NumberAnimation { target: capa; property: "corrida"; to: 0; duration: bv.ms(380); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
        }
    }
    function enfocarPagina() {
        const p = pagina.item
        if (p && p.primerFoco)
            p.primerFoco.forceActiveFocus()
        else
            raizTeclas.forceActiveFocus()
    }

    FocusScope {
        id: raizTeclas
        anchors.fill: parent
        focus: true

        Keys.onPressed: (e) => {
            if (e.key === Qt.Key_Tab || e.key === Qt.Key_Backtab) {
                bv.teclado = true
                return
            }
            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                bv.teclado = true
                e.accepted = true
                if (cambio.running)
                    return
                if (bv.accesibilidad) {
                    bv.accesibilidad = false
                    bv.enfocarPagina()
                } else {
                    const p = bv.enVentana ? pagina.item : completa.item
                    if (p && typeof p.alPrincipal === "function")
                        p.alPrincipal()
                }
            } else if (e.key === Qt.Key_Escape) {
                bv.teclado = true
                e.accepted = true
                if (bv.accesibilidad) {
                    bv.accesibilidad = false
                    bv.enfocarPagina()
                } else {
                    bv.atras()
                }
            }
        }

        // ── Fondo: el predeterminado; desde el paso 7, el elegido (enfocar = ver) ──
        Rectangle { anchors.fill: parent; color: "#171519" }
        Item {
            id: capaFondo
            anchors.fill: parent
            property string fuente: sistema.imagen(bv.carpetaFondo)
            // Cambio de fondo con fundido: la imagen nueva aparece sobre la anterior (400 ms)
            onFuenteChanged: {
                aparecer.stop()
                imgAnterior.source = imgActual.source
                imgActual.opacity = 0
                imgActual.source = fuente
                if (imgActual.status === Image.Ready)
                    aparecer.restart()
            }
            Image {
                id: imgAnterior
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                sourceSize: bv.tamFondo
                asynchronous: true
            }
            Image {
                id: imgActual
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                sourceSize: bv.tamFondo
                asynchronous: true
                Component.onCompleted: source = capaFondo.fuente
                onStatusChanged: if (status === Image.Ready) aparecer.restart()
                NumberAnimation on opacity {
                    id: aparecer
                    running: false
                    to: 1
                    duration: bv.ms(400)
                    easing.type: Easing.InOutQuad
                }
            }
        }

        // Preparando y Tu PC está listo: sin ventana, sobre el fondo oscurecido
        MultiEffect {
            anchors.fill: parent
            source: capaFondo
            blurEnabled: true
            blur: 1
            blurMax: Math.round(64 * bv.compensaEscala)
            autoPaddingEnabled: false
            opacity: bv.enVentana || bv.revelando ? 0 : 1
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: bv.ms(bv.revelando ? 440 : 320) } }
        }
        // La capa oscura va aparte (dentro del efecto no se dibujaba): Night al 60 % sobre el desenfoque (prototipo: 55 %)
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.6)
            opacity: bv.enVentana || bv.revelando ? 0 : 1
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: bv.ms(bv.revelando ? 440 : 320) } }
        }

        // ── La ventana: 960 × 608 centrada, radio 28, vidrio al 78 % con desenfoque ──
        Item {
            id: ventana
            scale: bv.zoomVista                  // paso 6: crece o se encoge desde su centro
            Behavior on scale {
                enabled: !bv.aplicandoEscala     // con la escala nueva vuelve a 1 de golpe (ya se ve igual)
                NumberAnimation { duration: bv.ms(400); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
            }
            width: 960
            height: 608
            x: Math.round((parent.width - width) / 2)
            y: Math.round((parent.height - height) / 2)
            opacity: bv.enVentana ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: bv.ms(260) } }

            // Sombra 0 18 44 negro 40 %
            Rectangle {
                anchors.fill: parent
                radius: 28
                color: "black"
                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: Qt.rgba(0, 0, 0, 0.4)
                    shadowBlur: 1
                    blurMax: 44
                    shadowVerticalOffset: 18
                }
            }
            ShaderEffectSource {
                id: recorte
                anchors.fill: parent
                sourceItem: capaFondo
                sourceRect: Qt.rect(ventana.x, ventana.y, ventana.width, ventana.height)
                visible: false
            }
            Rectangle {
                id: mascara
                anchors.fill: parent
                radius: 28
                visible: false
                layer.enabled: true
            }
            MultiEffect {
                anchors.fill: parent
                source: recorte
                blurEnabled: true
                blur: 1
                blurMax: 48
                autoPaddingEnabled: false
                maskEnabled: true
                maskSource: mascara
            }
            Rectangle {
                anchors.fill: parent
                radius: 28
                color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, bv.contraste ? 0.96 : 0.78)
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, bv.contraste ? 0.4 : 0.14)
            }

            // Arriba: 6 puntos (pasos 1 a 6; en repetir, 8) o 4 segmentos (Conoce, solo en repetir)
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 30
                height: 14
                spacing: 8
                visible: !!pagina.item && pagina.item.paso > 0
                Repeater {
                    model: bv.totalPasos
                    Rectangle {
                        required property int index
                        readonly property int paso: pagina.item ? pagina.item.paso : 0
                        anchors.verticalCenter: parent.verticalCenter
                        width: index + 1 === paso ? 26 : 8
                        height: 8
                        radius: 4
                        color: index + 1 < paso ? Qt.rgba(1, 1, 1, 0.7) : Qt.rgba(1, 1, 1, 0.25)
                        gradient: index + 1 === paso ? degradadoPunto : null
                        Behavior on width { NumberAnimation { duration: bv.ms(200) } }
                        Degradado { id: degradadoPunto }
                    }
                }
            }
            Segmentos {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 34
                visible: !!pagina.item && pagina.item.segmento > 0
                actual: pagina.item ? pagina.item.segmento : 0
            }

            // El contenido del paso
            Item {
                id: capa
                property real corrida: 0
                x: 48
                y: 44 + corrida
                width: 960 - 96
                height: 496 - 44
                Loader {
                    id: pagina
                    anchors.fill: parent
                }
            }

            // Pie: "Atrás" (o "Accesibilidad") · "Enter" · acción · botón principal
            Item {
                id: pie
                x: 48
                y: 496
                width: 960 - 96
                height: 52
                opacity: capa.opacity
                visible: !!pagina.item && !bv.accesibilidad
                Boton {
                    id: secundario
                    visible: !!pagina.item && pagina.item.secundario !== ""
                    texto: pagina.item ? pagina.item.secundario : ""
                    onActivar: pagina.item.alSecundario()
                }
                Rectangle {
                    anchors.centerIn: parent
                    visible: bv.teclado
                    height: 34
                    radius: 17
                    width: filaEnter.implicitWidth + 28
                    color: Qt.rgba(1, 1, 1, 0.08)
                    Row {
                        id: filaEnter
                        anchors.centerIn: parent
                        spacing: 6
                        Text { text: "\"Enter\""; color: "white"; font.family: "Montserrat"; font.pixelSize: bv.tam(13); font.weight: 700 }
                        Text { text: "· " + (pagina.item ? pagina.item.principal : ""); color: bv.blanco(0.74); font.family: "Montserrat"; font.pixelSize: bv.tam(13); font.weight: bv.pesoContenido }
                    }
                }
                Boton {
                    id: principal
                    anchors.right: parent.right
                    principal: true
                    texto: pagina.item ? pagina.item.principal : ""
                    onActivar: pagina.item.alPrincipal()
                }
            }
            // Bajo el pie (13/400, blanco 55 %) o un enlace
            Item {
                x: 48
                y: 554
                width: 960 - 96
                height: 26
                opacity: capa.opacity
                visible: !bv.accesibilidad
                Text {
                    anchors.centerIn: parent
                    visible: !!pagina.item && pagina.item.debajoTexto !== ""
                    text: pagina.item ? pagina.item.debajoTexto : ""
                    font.family: "Montserrat"
                    font.pixelSize: bv.tam(13)
                    font.weight: bv.pesoContenido
                    color: bv.blanco(0.55)
                }
                Loader {
                    anchors.centerIn: parent
                    sourceComponent: pagina.item ? pagina.item.debajo : null
                }
            }

            // Paso 1 › Accesibilidad: subpanel que crece desde el botón, dentro de la ventana
            Accesibilidad {
                anchors.fill: parent
            }
        }

        // Para guardar el avatar como foto de la cuenta (fuera de la vista)
        AvatarDibujo {
            id: fotoAvatar
            x: -400
            width: 256
            height: 256
            indice: bv.avatar
            visible: bv.modo === "continuar"
        }

        // Preparando tu PC y Tu PC está listo ocupan toda la pantalla
        Loader {
            id: completa
            anchors.fill: parent
            opacity: bv.saliendo ? 0 : capa.opacity
            Behavior on opacity { enabled: bv.saliendo; NumberAnimation { duration: bv.ms(300) } }
            active: !bv.enVentana
            scale: bv.zoomVista                  // Preparando y Tu PC está listo, al tamaño elegido
            source: bv.enVentana ? "" : bv.archivo(bv.mostrado)
        }

        // Al usar el ratón se quitan los aros de teclado (sin tapar nada: así se ve la manito)
        HoverHandler {
            onPointChanged: if (bv.teclado && point.velocity.x !== 0) bv.teclado = false
        }
        PointHandler {
            acceptedButtons: Qt.AllButtons
            onActiveChanged: if (active) bv.teclado = false
        }

        // Solo para revisar en GitHub (BOREALIS_CAPTURAS): una foto de cada pantalla y se cierra
        Timer {
            id: capturador
            readonly property var lista: ["p1", "accesibilidad"].concat(bv.orden.slice(1)).concat(["cuenta"])
            property int i: 0
            interval: 2800
            running: sistema.capturas !== ""
            repeat: true
            onTriggered: {
                const id = lista[i]
                const nombre = sistema.capturas + "/" + (i < 10 ? "0" : "") + i + "-" + id + ".png"
                bv.contentItem.grabToImage(r => r.saveToFile(nombre))
                i++
                if (i >= lista.length) {
                    stop()
                    salir.start()
                    return
                }
                siguienteCaptura.start()
            }
        }
        Timer {
            id: siguienteCaptura
            interval: 300
            onTriggered: {
                const id = capturador.lista[capturador.i]
                if (id === "accesibilidad") {
                    bv.accesibilidad = true
                } else {
                    bv.accesibilidad = false
                    if (id === "p4") bv.nombre = "Andrea"
                    bv.ir(id)
                }
            }
        }
        Timer { id: salir; interval: 800; onTriggered: Qt.quit() }

        // ── Solo en el ensayo: saltar a cualquier pantalla y cerrar ──
        Row {
            visible: sistema.ensayo
            z: 101
            anchors.horizontalCenter: parent.horizontalCenter
            y: 10
            spacing: 6
            Repeater {
                model: bv.orden.concat(["cerrar"])
                Rectangle {
                    required property string modelData
                    readonly property bool esActual: modelData === bv.actual
                    height: 26
                    width: rotulo.implicitWidth + 20
                    radius: 13
                    color: modelData === "cerrar" ? Qt.rgba(254 / 255, 149 / 255, 101 / 255, salto.containsMouse ? 0.4 : 0.25)
                                                  : (esActual ? "#3c3448" : Qt.rgba(23 / 255, 21 / 255, 25 / 255, salto.containsMouse ? 0.85 : 0.6))
                    Text {
                        id: rotulo
                        anchors.centerIn: parent
                        text: parent.modelData === "cerrar" ? "Cerrar ensayo" : bv.nombres[parent.modelData]
                        font.family: "Montserrat"
                        font.pixelSize: 11
                        font.weight: 600
                        color: "white"
                    }
                    MouseArea {
                        id: salto
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: parent.modelData === "cerrar" ? Qt.quit() : bv.ir(parent.modelData)
                    }
                }
            }
        }
    }
}
