/*
 * Borealis OS · Archivos v1.1 (fichas os-archivos y os-archivos-velocidad; el prototipo manda).
 * Entrega 1: ver y moverse rápido. Entrega 2: elegir y actuar (§ 3): elegir varios (clic, "Shift",
 * "Ctrl", flechas, recuadro), menú del clic derecho, copiar · cortar · pegar, cambiar nombre,
 * carpeta nueva, Papelera (restaurar, eliminar para siempre, vaciar, con franja para confirmar),
 * arrastrar y soltar, Vista rápida y panel de Detalles.
 * Cabecera compartida de nuestras apps (sin barra del marco): Atrás · Adelante · ruta en pastillas ·
 * "Buscar aquí" al centro · Carpeta nueva · Cuadrícula/Lista · Detalles · píldora de controles.
 * Panel izquierdo (206, ajustable de 170 a 360) · panel de archivos (radio 22) · Detalles (230).
 * Fondo al 92 % con desenfoque (maximizada 97 %; sin desenfoque 100 %), como Ajustes.
 */
import QtQuick
import Borealis.Texto
import QtQuick.Controls.Basic as C
import QtQuick.Effects
import Borealis.Archivos
import "iconos.js" as Iconos
import "formato.js" as Formato
import "../comun"

Window {
    id: ventana
    title: lugares.nombreDe(carpeta.ruta)
    color: "transparent"
    minimumWidth: 720
    minimumHeight: 440

    Component.onCompleted: {
        const w = parseInt(sistema.leer("Ventana", "ancho", "0"))
        const h = parseInt(sistema.leer("Ventana", "alto", "0"))
        const libreW = Screen.desktopAvailableWidth
        const libreH = Screen.desktopAvailableHeight
        width = w >= 720 ? Math.min(w, libreW) : Math.min(1060, Math.round(libreW * 0.86))
        height = h >= 440 ? Math.min(h, libreH) : Math.min(640, Math.round(libreH * 0.8))
        if (sistema.leer("Ventana", "maximizada", "false") === "true")
            showMaximized()
        else
            show()
        if (sistema.medir)
            sistema.empiezaCarpeta()
        app.ir(sistema.rutaInicial)
        if (sistema.elegirInicial)                    // pidieron un archivo: su carpeta, con él elegido
            carpeta.elegirAlLlegar(sistema.elegirInicial, false)
        vistaActual().forceActiveFocus()
    }
    onClosing: {
        const maxi = visibility === Window.Maximized
        sistema.escribir("Ventana", "maximizada", maxi ? "true" : "false")
        if (!maxi) {
            sistema.escribir("Ventana", "ancho", String(width))
            sistema.escribir("Ventana", "alto", String(height))
        }
    }

    function vistaActual() {
        return app.enLista ? lista : cuadricula
    }

    // Al cambiar la mezcla, los iconos se atenúan enseguida y vuelven cuando llega el tema de carpetas
    // nuevo (un momento después): así el cambio no se ve de golpe
    property string mezclaVista: Tema.mezcla
    onMezclaVistaChanged: if (sistema.prepararCambioDeIconos) sistema.prepararCambioDeIconos()

    ModeloCarpeta {
        id: carpeta
        // Ancla: el elemento elegido (o el de arriba) se queda en su lugar en pantalla al reordenar
        property string anclaNombre: ""
        property real anclaY: 0
        onModelAboutToBeReset: {
            const v = ventana.vistaActual()
            const i = v.currentIndex >= 0 ? v.currentIndex : (v.contentY > -v.topMargin ? v.indexAt(8, v.contentY + 8) : -1)
            if (i >= 0 && listo === false) {
                const it = v.itemAtIndex(i)
                anclaNombre = it ? it.nombre : ""
                anclaY = it ? it.y - v.contentY : 0
            } else {
                anclaNombre = ""
            }
        }
        onOrdenado: (tarde) => {
            const v = ventana.vistaActual()
            if (app.volviendo) {
                // "Atrás": la misma posición y lo mismo elegido
                v.contentY = app.volviendo.y
                v.currentIndex = app.volviendo.nombre ? filaDe(app.volviendo.nombre) : -1
                app.volviendo = null
            } else if (anclaNombre) {
                const fila = filaDe(anclaNombre)
                if (fila >= 0) {
                    v.positionViewAtIndex(fila, ListView.Beginning)
                    const it = v.itemAtIndex(fila)
                    if (it)
                        v.contentY = Math.max(-v.topMargin, it.y - anclaY)
                    if (v.currentIndex >= 0)
                        v.currentIndex = fila
                }
                anclaNombre = ""
            } else {
                v.positionViewAtBeginning()
                v.currentIndex = -1
            }
            if (tarde)
                fundido.restart()
            if (sistema.medir)
                medida.esperando = true
            app.avisarVisibles()
        }
        // Carpeta nueva o nombre cambiado: se elige y (si toca) se abre el campo para escribir
        onIrAFila: (fila) => {
            const v = ventana.vistaActual()
            v.currentIndex = fila
            v.positionViewAtIndex(fila, ListView.Contain)
        }
        onParaNombrar: (fila) => app.renombrando = rutaDe(fila)
        onEleccionChanged: app.revision++
        // Otra carpeta: se cierra lo que quedaba a medias
        onRutaChanged: {
            app.vista = app.vistaDe(carpeta.ruta)      // cada carpeta recuerda su vista
            app.renombrando = ""
            franja.abierta = false
            app.alConfirmar = null
            menu.cerrar()
        }
        onDataChanged: app.revision++
        // Lo nuevo que entra arriba de lo que se ve no empuja (en la lista se compensa la altura)
        onLlegaron: (primera, cantidad) => {
            if (app.enLista && primera < lista.indexAt(8, lista.contentY + 8))
                lista.contentY += app.altoFila * cantidad
        }
    }
    // Medición: la carpeta quedó pintada en el siguiente cuadro
    Connections {
        id: medida
        property bool esperando: false
        target: ventana
        function onFrameSwapped() {
            if (medida.esperando) {
                medida.esperando = false
                sistema.carpetaPintada(carpeta.total)
            }
        }
    }

    Item {
        id: app
        anchors.fill: parent

        // Color de énfasis: el color base de la mezcla (parche de color de énfasis). Cambia en vivo.
        readonly property color acento: Tema.base
        // Vistas (v1.2 § 0.1): xl · lg · md · sm (cuadrícula) · det · cont (lista). Se recuerda por carpeta.
        property string vista: "md"
        readonly property bool enLista: vista === "det" || vista === "cont"
        // Medidas de cada vista (las usan el recuadro para elegir y el desplazamiento)
        readonly property real anchoElemento: vista === "xl" ? 196 : vista === "lg" ? 136 : vista === "sm" ? 230 : 112
        readonly property real altoElemento: vista === "xl" ? 194 : vista === "lg" ? 146 : vista === "sm" ? 40 : 122
        readonly property real altoFila: vista === "cont" ? 74 : 50
        readonly property var vistas: [
            { v: "xl", t: "Iconos muy grandes" }, { v: "lg", t: "Iconos grandes" },
            { v: "md", t: "Iconos medianos" }, { v: "sm", t: "Iconos pequeños" },
            { v: "det", t: "Detalles" }, { v: "cont", t: "Contenido" }
        ]
        // La primera vez: Imágenes, Videos y Este PC en grandes; el resto en medianos (o lo que se eligió
        // antes de la v1.2: cuadrícula = medianos, lista = Detalles)
        function vistaPorDefecto(ruta) {
            if (ruta === "equipo")
                return "lg"
            for (const c of lugares.carpetas)
                if (c.ruta === ruta && (c.icono === "folder-pictures" || c.icono === "folder-videos"))
                    return "lg"
            return sistema.leer("Vista", "tipo", "cuadricula") === "lista" ? "det" : "md"
        }
        function vistaDe(ruta) {
            const v = sistema.leer("Vistas", Qt.md5(ruta), "")
            return vistas.some(x => x.v === v) ? v : vistaPorDefecto(ruta)
        }
        function menuVista(x, y) {
            let l = []
            for (let i = 0; i < vistas.length; ++i) {
                if (i === 4)
                    l.push({ linea: true })
                const e = vistas[i]
                l.push({ t: e.t, icono: Iconos.vistas[e.v], punto: vista === e.v, hacer: () => cambiarVista(e.v) })
            }
            l.push({ linea: true }, { nota: "\"Ctrl\" + rueda cambia el tamaño" })
            menu.abrir(l, x, y)
        }
        // "Ctrl" + rueda: pequeños · medianos · grandes · muy grandes
        function cambiarTamano(paso) {
            const orden = ["sm", "md", "lg", "xl"]
            const i = orden.indexOf(vista)
            const j = i < 0 ? (paso > 0 ? 0 : -1) : Math.max(0, Math.min(orden.length - 1, i + paso))
            if (j >= 0 && orden[j] !== vista)
                cambiarVista(orden[j])
        }
        property var columnas: JSON.parse(sistema.leer("Vista", "columnas", '["tamano","cambiado"]'))
        property int anchoLateral: parseInt(sistema.leer("Vista", "lateral", "206"))
        property var historial: []
        property int posicion: -1
        property var volviendo: null
        readonly property bool enPapelera: carpeta.ruta === lugares.papelera || carpeta.ruta.indexOf(lugares.papelera + "/") === 0
        readonly property bool enEquipo: carpeta.ruta === "equipo"
        // En una memoria USB no hay Papelera: borrar es para siempre (ficha § 3)
        readonly property bool enExtraible: {
            for (const d of lugares.discos) {
                if (d.extraible && (carpeta.ruta === d.ruta || carpeta.ruta.indexOf(d.ruta + "/") === 0))
                    return true
            }
            return false
        }
        // Fuera del disco de tu carpeta personal (USB, carpeta compartida de la máquina virtual, otro
        // disco) no hay Papelera: "Mover a la Papelera" avisa que se borra para siempre
        readonly property bool sinPapelera: enExtraible || (!enEquipo && !enPapelera && carpeta.ruta !== ""
                                                            && !acciones.mismoDisco(carpeta.ruta, lugares.casa))
        property string renombrando: ""            // la ruta que se está renombrando
        property bool conDetalles: sistema.leer("Vista", "detalles", "false") === "true"
        property int revision: 0                   // sube cuando cambia lo elegido o sus datos
        property int pendienteSolo: -1             // clic sin "Ctrl" sobre algo ya elegido: al soltar queda solo
        property string uris: ""                   // lo que se lleva al arrastrar

        // --- Elegir con el ratón ---------------------------------------------------------------
        function presionEn(fila, mods, boton, x, y) {
            const v = ventana.vistaActual()
            v.forceActiveFocus()
            v.currentIndex = fila
            pendienteSolo = -1
            const ctrl = (mods & Qt.ControlModifier) !== 0
            const shift = (mods & Qt.ShiftModifier) !== 0
            if (boton === Qt.RightButton) {
                if (!carpeta.estaElegida(fila))
                    carpeta.elegir(fila, 0)
                menuDe(fila, x, y)
                return
            }
            if (ctrl && shift)
                carpeta.elegir(fila, 3)
            else if (ctrl)
                carpeta.elegir(fila, 1)
            else if (shift)
                carpeta.elegir(fila, 2)
            else if (!carpeta.estaElegida(fila))
                carpeta.elegir(fila, 0)
            else
                pendienteSolo = fila
            uris = acciones.urisDe(carpeta.rutasElegidas())
        }
        function clicEn(fila, mods) {
            if (pendienteSolo === fila && (mods & (Qt.ControlModifier | Qt.ShiftModifier)) === 0)
                carpeta.elegir(fila, 0)
            pendienteSolo = -1
        }

        // --- Lo que se hace ----------------------------------------------------------------------
        function elegidas() {
            return carpeta.rutasElegidas()
        }
        // Aviso en la barra de estado; con "boton", una salida (entrega 3 § 8: los errores siempre la tienen)
        property string avisoBoton: ""
        property var avisoHacer: null
        function avisar(texto, boton, hacer) {
            avisoTexto.text = texto
            avisoBoton = boton || ""
            avisoHacer = hacer || null
            avisoTexto.visible = true
            olvidarAviso.interval = boton ? 8000 : 4000
            olvidarAviso.restart()
        }
        // ¿Se puede abrir? Si no, lo dice con su salida y devuelve false
        // ¿Se puede abrir? (avisos y permisos § 4) Las carpetas siempre se abren: si no se puede ver,
        // lo explica el estado del panel. Los archivos restringidos: con cuenta administradora, la
        // ventana "Confirma que eres tú"; con cuenta estándar, un aviso en Aura.
        function sePuedeAbrir(r) {
            if (enEquipo || modoAdmin || typeof sistema.acceso !== "function" || sistema.esCarpeta(r))
                return true
            const a = sistema.acceso(r)
            const n = nombreDe(r)
            if (!a.existe) {
                if (typeof acciones.avisar === "function")
                    acciones.avisar("«" + n + "» ya no está", "Puede que se haya movido, cambiado de nombre o borrado.", false)
                carpeta.recargar()
                return false
            }
            if (!a.legible) {
                if (sistema.administradora && typeof app.abrirComoAdmin === "function")
                    app.abrirComoAdmin(r)
                else if (typeof acciones.avisar === "function")
                    acciones.avisar("No puedes abrir «" + n + "»", "Solo quien administra este PC.", true)
                return false
            }
            return true
        }
        function copiar() {
            const r = elegidas()
            if (!r.length || enEquipo)
                return
            acciones.copiar(r)
            avisar(r.length === 1 ? "Copiado. Ve a otra carpeta y pega." : Formato.numero(r.length) + " elementos copiados. Ve a otra carpeta y pega.")
        }
        function cortar() {
            const r = elegidas()
            if (!r.length || enEquipo || enPapelera)
                return
            acciones.cortar(r)
        }
        function pegar() {
            if (enEquipo || enPapelera || soloLectura || !acciones.hayParaPegar)
                return
            acciones.pegar(carpeta.ruta)
        }
        function aPapelera() {
            const r = elegidas()
            if (!r.length || enEquipo || soloLectura)
                return
            if (enPapelera) {
                eliminarParaSiempre()
                return
            }
            if (sinPapelera) {
                const donde = enExtraible ? "En la memoria USB" : "En este disco"
                confirmar((r.length === 1 ? donde + " no hay Papelera: «" + nombreDe(r[0]) + "» se borra"
                                          : donde + " no hay Papelera: " + Formato.numero(r.length) + " elementos se borran")
                          + " para siempre.", "Eliminar", () => acciones.eliminar(r))
                return
            }
            acciones.moverAPapelera(r)
        }
        function eliminarParaSiempre() {
            const r = elegidas()
            if (!r.length || enEquipo)
                return
            confirmar((r.length === 1 ? "«" + nombreDe(r[0]) + "» se borra" : Formato.numero(r.length) + " elementos se borran") + " para siempre.",
                      "Eliminar", () => acciones.eliminar(r))
        }
        function vaciar() {
            const n = lugares.enPapelera
            if (n === 0)
                return
            confirmar("Se borran para siempre " + Formato.numero(n) + (n === 1 ? " elemento" : " elementos") + ". No se puede deshacer.",
                      "Vaciar", () => acciones.vaciarPapelera())
        }
        function restaurar() {
            const r = elegidas()
            if (r.length)
                acciones.restaurar(r)
        }
        function carpetaNueva() {
            if (enEquipo || enPapelera || soloLectura)
                return
            const n = acciones.carpetaNueva(carpeta.ruta)
            if (n) {
                carpeta.elegirAlLlegar(n, true)
                carpeta.refrescar()
            }
        }
        function empezarNombre() {
            if (enEquipo || enPapelera || soloLectura)
                return
            const v = ventana.vistaActual()
            const fila = v.currentIndex >= 0 && carpeta.estaElegida(v.currentIndex) ? v.currentIndex : carpeta.primeraElegida()
            if (fila < 0)
                return
            carpeta.elegir(fila, 0)
            v.currentIndex = fila
            v.positionViewAtIndex(fila, ListView.Contain)
            renombrando = carpeta.rutaDe(fila)
        }
        function terminarNombre(nuevo) {
            if (renombrando === "")
                return                  // ya se canceló ("Esc") o ya se guardó
            const ruta = renombrando
            renombrando = ""
            const error = acciones.cambiarNombre(ruta, nuevo)
            if (error)
                avisar(error)
            else if (nuevo.trim() && nuevo.trim() !== nombreDe(ruta))
                carpeta.elegirAlLlegar(nuevo.trim(), false)
            ventana.vistaActual().forceActiveFocus()
        }
        function cancelarNombre() {
            renombrando = ""
            ventana.vistaActual().forceActiveFocus()
        }
        function nombreDe(r) {
            return r.substring(r.lastIndexOf("/") + 1)
        }
        function vistaRapida(fila) {
            if (fila < 0)
                return
            rapida.mostrar(carpeta.info(fila))
        }
        function cambiarDetalles() {
            conDetalles = !conDetalles
            sistema.escribir("Vista", "detalles", conDetalles ? "true" : "false")
        }
        // --- Arrastrar y soltar (entrega 3 § 7) -----------------------------------------------
        // Entre discos distintos se copia; en el mismo, se mueve. "Ctrl" fuerza copiar y "Shift", mover.
        // Junto al cursor, una píldora dice "Copiar" o "Mover".
        property var arrastrando: ({ ruta: "", modo: "", x: 0, y: 0, nada: false })
        property string arrastreBase: ""
        property bool arrastreMisma: false
        function rutaDeUrl(u) {
            return u.startsWith("file://") ? decodeURIComponent(u.slice(7)) : ""
        }
        function teclasAhora() {
            return typeof sistema.teclas === "function" ? sistema.teclas() : 0
        }
        function arrastreSobre(urls, destino, x, y) {
            if (arrastrando.ruta !== destino) {
                const r = urls.length ? rutaDeUrl(urls[0]) : ""
                arrastreBase = r === "" ? "copiar" : (acciones.mismoDisco(r, destino) ? "mover" : "copiar")
                // Soltar en su misma carpeta no hace nada: sin píldora
                arrastreMisma = r !== "" && urls.every(u => { const x = rutaDeUrl(u); return x.slice(0, x.lastIndexOf("/")) === destino })
            }
            const t = teclasAhora()
            const modo = (t & Qt.ControlModifier) ? "copiar" : (t & Qt.ShiftModifier) ? "mover" : arrastreBase
            const p = app.mapFromItem(null, x, y)
            arrastrando = { ruta: destino, modo: modo, x: p.x, y: p.y, nada: arrastreMisma && modo === "mover" }
        }
        // El arrastre lo lleva esta pieza de la ventana, que nunca desaparece: si la carpeta cambia mientras
        // tanto (doble clic, o la carpeta que se abre sola al esperar encima), el icono de donde salió se
        // borra y, si lo llevaba él, Archivos se caía
        Item {
            id: portador
            width: 1
            height: 1
            Drag.dragType: Drag.Automatic
            Drag.supportedActions: Qt.CopyAction | Qt.MoveAction
            Drag.proposedAction: Qt.MoveAction
            Drag.mimeData: ({ "text/uri-list": app.uris })
            // Terminó (se soltó o se canceló): sin píldora
            Drag.onActiveChanged: if (!Drag.active) app.arrastrando = { ruta: "", modo: "", x: 0, y: 0, nada: false }
        }
        function llevar(imagen, x, y) {
            portador.Drag.imageSource = imagen
            portador.Drag.hotSpot.x = x
            portador.Drag.hotSpot.y = y
            portador.Drag.active = true          // con "Automatic", el sistema empieza el arrastre
        }
        function arrastreFuera(destino) {
            if (arrastrando.ruta === destino)
                arrastrando = { ruta: "", modo: "", x: 0, y: 0, nada: false }
        }
        // --- El lugar donde estás (avisos y permisos § 3) -----------------------------------------
        // El disco extraíble en el que estás (o null)
        readonly property var discoAqui: {
            const r = carpeta.ruta
            return lugares.discos.find(d => d.extraible && (r === d.ruta || r.startsWith(d.ruta + "/"))) || null
        }
        // Solo lectura: no se ofrece lo que fallaría (Carpeta nueva, Pegar, Cambiar nombre, Mover a la Papelera)
        readonly property bool soloLectura: modoAdmin || (discoAqui !== null && discoAqui.soloLectura === true)
        readonly property string porQueSoloLectura: modoAdmin ? "En el modo administradora solo puedes ver y abrir"
                                                              : "Esta memoria es de solo lectura"
        readonly property var franjaAqui: {
            if (enEquipo || enPapelera)
                return null
            if (modoAdmin)
                return { clave: "admin", tinta: Tema.base, glifo: Iconos.escudo,
                         titulo: "Estás viendo esta carpeta como administradora",
                         texto: "Ten cuidado: lo que hay aquí es de todo el PC.",
                         boton: "Salir", hacer: () => { app.salirAdmin(); ventana.vistaActual().forceActiveFocus() } }
            if (carpeta.ruta === "/")
                return { clave: "sistema", tinta: Qt.rgba(1, 1, 1, 0.85), glifo: Iconos.info,
                         titulo: "Estos son archivos del sistema", texto: "Tus cosas están en Inicio. Mejor no cambies nada aquí.",
                         boton: "Ir a Inicio", hacer: () => { app.ir(lugares.casa); ventana.vistaActual().forceActiveFocus() } }
            const d = discoAqui
            if (d && d.soloLectura && d.protegida)
                return { clave: "protegida:" + d.ruta, tinta: "#7db8ff", glifo: Iconos.ojo,
                         titulo: "Esta memoria está protegida contra escritura",
                         texto: "Puedes ver y copiar lo que tiene, pero no cambiar ni guardar nada aquí.",
                         boton: "¿Cómo la desbloqueo?",
                         respuesta: "Muchas memorias tienen un interruptor pequeño al costado. Muévelo y vuelve a conectarla." }
            if (d && d.soloLectura)
                return { clave: "errores:" + d.ruta, tinta: "#ff6f6f", glifo: Iconos.aviso,
                         titulo: "«" + d.nombre + "» tiene errores",
                         texto: "Solo se puede leer para no dañar más lo que tiene. Copia lo importante a otro lugar.",
                         boton: "Copiar todo a Documentos", hacer: () => copiarTodoADocumentos(d) }
            return null
        }
        function copiarTodoADocumentos(d) {
            const docs = lugares.carpetas.find(c => c.icono === "folder-documents") || lugares.carpetas.find(c => c.nombre === "Documentos")
            if (!docs)
                return
            acciones.soltarComo ? acciones.soltarComo([acciones.urlDe(d.ruta)], docs.ruta, "copiar")
                                : acciones.soltar([acciones.urlDe(d.ruta)], docs.ruta, true)
        }

        function soltarEn(urls, destino, copiar) {
            // En una memoria de solo lectura no se suelta nada (lo dice su franja)
            if (lugares.discos.some(d => d.extraible && d.soloLectura && (destino === d.ruta || destino.startsWith(d.ruta + "/"))))
                return
            const t = teclasAhora()
            const modo = copiar || (t & Qt.ControlModifier) ? "copiar" : (t & Qt.ShiftModifier) ? "mover" : ""
            arrastrando = { ruta: "", modo: "", x: 0, y: 0, nada: false }
            if (typeof acciones.soltarComo === "function")
                acciones.soltarComo(urls, destino, modo)
            else
                acciones.soltar(urls, destino, modo === "copiar")
        }

        // --- Franja para confirmar lo que no tiene vuelta atrás (Melon; foco en "Cancelar") ---------
        property var alConfirmar: null
        function confirmar(texto, boton, hacer) {
            franja.texto = texto
            franja.boton = boton
            alConfirmar = hacer
            franja.abierta = true
            cancelarFranja.forceActiveFocus()
        }
        function cerrarFranja(hacer) {
            const f = alConfirmar
            franja.abierta = false
            alConfirmar = null
            ventana.vistaActual().forceActiveFocus()
            if (hacer && f)
                f()
        }

        // --- Menú del clic derecho (ficha § 3) ---------------------------------------------------
        function menuDe(fila, x, y) {
            const n = carpeta.elegidos
            const varios = n > 1
            let l = []
            if (enEquipo) {
                l = [{ t: "Abrir", atajo: "Enter", hacer: () => abrirFila(fila) }]
            } else if (enPapelera) {
                l = [{ t: varios ? "Restaurar " + Formato.numero(n) : "Restaurar", hacer: () => restaurar() },
                     { linea: true },
                     { t: "Eliminar para siempre", cuidado: true, hacer: () => eliminarParaSiempre() }]
            } else {
                // Abrir con (entrega 3 § 2): solo archivos (no carpetas); con tipos distintos, solo "Abrir"
                const rutas = n <= 200 ? elegidas() : []
                const soloArchivos = rutas.length > 0 && rutas.every(r => !sistema.esCarpeta(r))
                const con = soloArchivos ? entradasAbrirCon(rutas) : null
                if (!varios)
                    l.push({ t: "Abrir", atajo: "Enter", hacer: () => abrirFila(fila) })
                else if (soloArchivos)
                    l.push({ t: "Abrir " + Formato.numero(n), hacer: () => rutas.forEach(r => sistema.abrir(r)) })
                if (con)
                    l.push({ t: "Abrir con", sub: con })
                // Una sola imagen: "Usar como fondo del escritorio" (os-fondo-propio § 2)
                if (!varios && soloArchivos && typeof acciones.usarComoFondo === "function"
                        && String(sistema.tipoDe(rutas).mime || "").startsWith("image/"))
                    l.push({ t: "Usar como fondo del escritorio", hacer: () => acciones.usarComoFondo(rutas[0]) })
                if (!varios)
                    l.push({ t: "Vista rápida", atajo: "Espacio", hacer: () => vistaRapida(fila) })
                l.push({ linea: true })
                l.push({ t: varios ? "Copiar " + Formato.numero(n) : "Copiar", atajo: "Ctrl C", hacer: () => copiar() },
                       { t: varios ? "Cortar " + Formato.numero(n) : "Cortar", atajo: "Ctrl X", hacer: () => cortar() })
                if (!varios)
                    l.push({ t: "Cambiar nombre", atajo: "F2", apagada: soloLectura, ayuda: porQueSoloLectura, hacer: () => empezarNombre() })
                l.push({ linea: true },
                       { t: varios ? "Mover " + Formato.numero(n) + " a la Papelera" : "Mover a la Papelera", atajo: "Supr", cuidado: !soloLectura,
                         apagada: soloLectura, ayuda: porQueSoloLectura, hacer: () => aPapelera() })
                if (!varios)
                    l.push({ linea: true }, { t: "Detalles", hacer: () => { if (!conDetalles) cambiarDetalles() } })
            }
            menu.abrir(l, x, y)
        }
        // Submenú "Abrir con": la predeterminada primero; "Elegir otra app…" tras una línea.
        // (Sin la versión nueva del motor no existe sistema.tipoDe: no hay submenú)
        function entradasAbrirCon(rutas) {
            if (typeof sistema.tipoDe !== "function")
                return null
            const tipo = sistema.tipoDe(rutas)
            if (!tipo.mime)
                return null
            const apps = sistema.appsPara(tipo.mime)
            let sub = apps.map(a => ({ t: a.nombre, app: a.icono || "application-x-executable",
                                       detalle: a.predeterminada ? "(predeterminada)" : "",
                                       hacer: () => sistema.abrirCon(rutas, a.id) }))
            if (!apps.length)
                sub.push({ nota: tipo.ext ? "No hay ninguna app para abrir archivos ." + tipo.ext
                                          : "No hay ninguna app para este tipo de archivo" },
                         { t: "Buscar en la Tienda", hacer: () => sistema.buscarEnTienda(tipo.mime) })
            sub.push({ linea: true }, { t: "Elegir otra app…", hacer: () => elegirApp.abrir(rutas, tipo) })
            return sub
        }
        // "Se abre con" de Detalles (sube revApps al elegir "Usar siempre")
        property int revApps: 0
        function abreConDe(d) {
            if (!d || d.carpeta || enPapelera || enEquipo || typeof sistema.tipoDe !== "function")
                return null
            const t = sistema.tipoDe([d.ruta])
            if (!t.mime)
                return null
            const p = sistema.predeterminadaPara(t.mime)
            return { nombre: p.nombre || "", icono: p.icono || "", ruta: d.ruta, tipo: t }
        }
        // --- Discos: clic derecho y cambiar el nombre (entrega 3 § 4) ---------------------------
        property string discoEditando: ""
        // --- Modo administradora (avisos y permisos § 5) ------------------------------------------
        // Se ve la carpeta con "admin:/…" (kio-admin): la contraseña la pide "Confirma que eres tú".
        // Por ahora es para ver y abrir (no se cambia nada desde aquí: anotado para diseño)
        readonly property bool modoAdmin: carpeta.ruta.indexOf("admin:") === 0
        readonly property string rutaLocal: modoAdmin ? carpeta.ruta.slice(6) : carpeta.ruta
        // Lo último que se pidió abrir con la contraseña: si la espera fue larga, el pedido de Archivos
        // vence antes de que confirmes; al confirmar, se vuelve a abrir solo (sin pulsar otra vez)
        property string adminPendiente: ""
        property double adminDesde: 0
        Connections {
            target: sistema
            ignoreUnknownSignals: true
            function onConfirmado() {
                const r = app.adminPendiente
                if (r === "" || Date.now() - app.adminDesde > 180000)
                    return
                app.adminPendiente = ""
                reintentoAdmin.ruta = r
                reintentoAdmin.restart()
            }
        }
        Timer {
            id: reintentoAdmin
            property string ruta: ""
            interval: 400
            onTriggered: {
                if (carpeta.ruta === "admin:" + ruta && carpeta.existe)
                    return                       // ya se abrió
                if (sistema.esCarpeta(ruta))
                    app.ir("admin:" + ruta)
                else
                    sistema.abrir("admin:" + ruta)
            }
        }
        function abrirComoAdmin(r) {
            adminPendiente = r
            adminDesde = Date.now()
            const a = typeof sistema.acceso === "function" ? sistema.acceso(r) : ({})
            if (typeof sistema.pedirConfirmacion === "function")
                sistema.pedirConfirmacion("abrir", nombreDe(r), r, a.otraPersona === true)
            if (sistema.esCarpeta(r))
                ir("admin:" + r)
            else
                sistema.abrir("admin:" + r)
        }
        // "Salir": vuelve a la última carpeta que no era del modo administradora
        function salirAdmin() {
            let i = posicion
            while (i > 0 && historial[i].ruta.indexOf("admin:") === 0)
                i--
            const r = historial[i].ruta.indexOf("admin:") === 0 ? lugares.casa : historial[i].ruta
            ir(r)
        }
        onModoAdminChanged: {
            if (!modoAdmin && typeof acciones.avisar === "function")
                acciones.avisar("Saliste del modo administradora", "Las carpetas del sistema vuelven a pedir tu contraseña.", false)
        }
        // Si no se confirmó (Cancelar), se vuelve a donde estabas sin más
        Connections {
            target: carpeta
            function onEstadoChanged() {
                if (app.modoAdmin && carpeta.listo && carpeta.existe)
                    app.adminPendiente = ""          // se abrió: no hace falta reintentar
                if (app.modoAdmin && carpeta.listo && !carpeta.existe)
                    app.salirAdmin()
            }
        }
        property bool discoEnLateral: true          // el campo va en un solo lugar: el lateral o la tarjeta
        // La lista de discos se rehace cuando cambia el espacio libre (cada 30 s): mientras se edita
        // un nombre se congela, para que el campo no desaparezca a mitad de escribir
        // El nombre nuevo se ve al instante: el sistema tarda un momento en informar la etiqueta nueva,
        // así que mientras tanto se muestra el que se puso (ruta → nombre)
        property var nombresNuevos: ({})
        property var pedidoNombre: null
        function conNombresNuevos(lista) {
            return lista.map(d => nombresNuevos[d.ruta] && nombresNuevos[d.ruta] !== d.nombre
                                  ? Object.assign({}, d, { nombre: nombresNuevos[d.ruta] }) : d)
        }
        property var discosVistos: conNombresNuevos(lugares.discos)
        onDiscoEditandoChanged: {
            if (discoEditando === "") discosVistos = Qt.binding(() => conNombresNuevos(lugares.discos))
            else discosVistos = conNombresNuevos(lugares.discos)
        }
        // ¿Se le puede cambiar el nombre? "" = sí; si no, por qué (para el menú apagado)
        function porQueNoNombrar(d) {
            if (d.soloLectura) return "Este disco es de solo lectura"
            if (acciones.trabajando) return "Espera a que termine la copia"
            return ""
        }
        function menuDisco(d, x, y) {
            if (!d)
                return
            let l = [{ t: "Abrir", atajo: "Enter", hacer: () => ir(d.ruta === "equipo" ? "/" : d.ruta) }]
            // Este PC se queda fijo y la nube lleva el nombre de su servicio: sin "Cambiar nombre"
            if (d.extraible && typeof acciones.nombrarDisco === "function") {
                const no = porQueNoNombrar(d)
                l.push({ t: "Cambiar nombre", atajo: "F2", apagada: no !== "", ayuda: no, hacer: () => empezarNombreDisco(d) })
            }
            if (d.extraible)
                l.push({ linea: true }, { t: "Expulsar", hacer: () => expulsar(d.ruta, d.nombre) })
            // Nube (entrega 3 § 5): abrir su app si está cerrada; ocultarla de DISCOS sin borrar nada
            if (d.nube && typeof lugares.ocultarNube === "function") {
                if (d.abierta === false && d.abrirCon)
                    l.push({ t: "Abrir " + d.servicio, hacer: () => lugares.abrirNube(d.abrirCon) })
                l.push({ linea: true }, { t: "Ocultar de Discos", hacer: () => lugares.ocultarNube(d.ruta) })
            }
            menu.abrir(l, x, y)
        }
        function empezarNombreDisco(d) {
            if (!d || !d.extraible || typeof acciones.nombrarDisco !== "function")
                return
            const no = porQueNoNombrar(d)
            if (no !== "") {
                avisar(no + ".")
                return
            }
            // Después de que el menú termine de cerrarse (si no, el foco vuelve a la vista y el campo se cierra)
            Qt.callLater(() => discoEditando = d.ruta)
        }
        function nombrarDisco(ruta, nuevo) {
            discoEditando = ""
            const d = lugares.discos.find(x => x.ruta === ruta)
            const fat = d && /^(vfat|msdos|fat)/i.test(d.formato || "")
            const limpio = nuevo.trim()
            pedidoNombre = { ruta: ruta, nombre: limpio === "" ? "Memoria USB" : (fat ? limpio.toUpperCase() : limpio) }
            acciones.nombrarDisco(ruta, nuevo)
            ventana.vistaActual().forceActiveFocus()
        }
        function menuVacio(x, y) {
            let l = []
            if (enPapelera) {
                if (lugares.enPapelera > 0)
                    l.push({ t: "Vaciar la Papelera", cuidado: true, hacer: () => vaciar() }, { linea: true })
            } else if (!enEquipo) {
                l.push({ t: "Carpeta nueva", atajo: "Ctrl Shift N", apagada: soloLectura, ayuda: porQueSoloLectura, hacer: () => carpetaNueva() })
                if (acciones.hayParaPegar)
                    l.push({ t: "Pegar", atajo: "Ctrl V", apagada: soloLectura, ayuda: porQueSoloLectura, hacer: () => pegar() })
                l.push({ linea: true })
            }
            if (!enEquipo && carpeta.total > 0)
                l.push({ t: "Elegir todo", atajo: "Ctrl A", hacer: () => carpeta.elegirTodo() })
            // Este PC: volver a mostrar las nubes ocultas (mientras no existan los Ajustes de Archivos)
            if (enEquipo && lugares.nubesOcultas)
                for (const n of lugares.nubesOcultas)
                    l.push({ t: "Mostrar " + n.nombre + " en Discos", hacer: () => lugares.mostrarNube(n.ruta) })
            l.push({ t: "Cambiar la vista", hacer: () => Qt.callLater(() => menuVista(x, y)) })
            menu.abrir(l, x, y)
        }

        // --- Desplazar con la rueda (las vistas no se arrastran con el ratón: arrastrar es para
        // elegir con el recuadro o mover archivos) ------------------------------------------------
        function desplazar(v, d) {
            const min = v.originY - v.topMargin
            const max = Math.max(min, v.originY + v.contentHeight + v.bottomMargin - v.height)
            v.contentY = Math.max(min, Math.min(max, v.contentY - d))
        }

        // --- Moverse -------------------------------------------------------------------------
        function recordarPosicion() {
            if (posicion < 0)
                return
            const v = ventana.vistaActual()
            const it = v.currentIndex >= 0 ? v.itemAtIndex(v.currentIndex) : null
            historial[posicion] = { ruta: carpeta.ruta, y: v.contentY, nombre: it ? it.nombre : "" }
        }
        function ir(ruta) {
            if (!ruta || ruta === carpeta.ruta)
                return
            recordarPosicion()
            historial = historial.slice(0, posicion + 1).concat([{ ruta: ruta, y: 0, nombre: "" }])
            posicion = historial.length - 1
            buscar.texto = ""
            carpeta.abrir(ruta)
        }
        function atras() {
            if (carpeta.lenta)
                carpeta.cancelar()
            if (posicion <= 0)
                return
            recordarPosicion()
            posicion--
            volviendo = historial[posicion]
            buscar.texto = ""
            carpeta.abrir(historial[posicion].ruta)
        }
        function adelante() {
            if (posicion >= historial.length - 1)
                return
            recordarPosicion()
            posicion++
            volviendo = historial[posicion]
            buscar.texto = ""
            carpeta.abrir(historial[posicion].ruta)
        }
        // "Retroceso" sube un nivel
        function subir() {
            const r = carpeta.ruta
            if (r === "equipo" || r === "/" || r === lugares.papelera)
                return
            for (const d of lugares.discos) {
                if (d.extraible && d.ruta === r) {
                    ir("equipo")
                    return
                }
            }
            ir(r.substring(0, r.lastIndexOf("/")) || "/")
        }
        // Expulsar una memoria USB (si se está dentro, primero se vuelve a Este PC)
        function expulsar(ruta, nombre) {
            if (typeof acciones.expulsar !== "function") {
                avisar("Expulsar llega con la próxima versión.")
                return
            }
            if (carpeta.ruta === ruta || carpeta.ruta.indexOf(ruta + "/") === 0)
                ir("equipo")
            acciones.expulsar(ruta, nombre)
        }
        function abrirFila(i) {
            if (i < 0)
                return
            if (enPapelera) {
                avisar("En la Papelera no se abre: primero «Restaurar».")
                return
            }
            const r = carpeta.rutaDe(i)
            if (!sePuedeAbrir(r))
                return
            if (enEquipo || sistema.esCarpeta(r))
                ir(r)
            else
                sistema.abrir(r)
        }
        function cambiarVista(v) {
            vista = v
            sistema.escribir("Vistas", Qt.md5(carpeta.ruta), v)
            ventana.vistaActual().forceActiveFocus()
        }
        function avisarVisibles() {
            const v = ventana.vistaActual()
            carpeta.visibles(Math.max(0, v.indexAt(8, v.contentY + 8)), 0)
        }

        // Escribir para saltar a un nombre (también mientras carga)
        property string tecleado: ""
        Timer { id: olvidarTecleado; interval: 900; onTriggered: app.tecleado = "" }
        function teclear(e) {
            if (!e.text || e.text.length !== 1 || e.text < " " || (e.modifiers & (Qt.ControlModifier | Qt.AltModifier)))
                return false
            const v = ventana.vistaActual()
            const repetir = tecleado === e.text
            tecleado = repetir ? tecleado : tecleado + e.text
            const desde = repetir ? v.currentIndex + 1 : Math.max(0, v.currentIndex)
            const fila = carpeta.buscarPrefijo(tecleado, desde)
            if (fila >= 0) {
                v.currentIndex = fila
                v.positionViewAtIndex(fila, ListView.Contain)
                carpeta.elegir(fila, 0)
            }
            olvidarTecleado.restart()
            return true
        }
        // Flechas: mueven el foco y eligen ("Shift" suma el rango; "Ctrl" solo mueve el foco)
        function mover(v, paso, e) {
            const n = v.count
            if (n === 0)
                return
            const cols = v === cuadricula ? Math.max(1, Math.floor((v.width - v.leftMargin - v.rightMargin) / v.cellWidth)) : 1
            let i = v.currentIndex
            if (paso === "izq") i = i < 0 ? 0 : i - 1
            else if (paso === "der") i = i < 0 ? 0 : i + 1
            else if (paso === "arriba") i = i < 0 ? 0 : i - cols
            else if (paso === "abajo") i = i < 0 ? 0 : i + cols
            else if (paso === "inicio") i = 0
            else if (paso === "fin") i = n - 1
            else if (paso === "pagArriba") i = i - cols * Math.max(1, Math.floor(v.height / (v === cuadricula ? v.cellHeight : app.altoFila)))
            else if (paso === "pagAbajo") i = i + cols * Math.max(1, Math.floor(v.height / (v === cuadricula ? v.cellHeight : app.altoFila)))
            i = Math.max(0, Math.min(n - 1, i))
            v.currentIndex = i
            v.positionViewAtIndex(i, ListView.Contain)
            if (e.modifiers & Qt.ShiftModifier)
                carpeta.elegir(i, (e.modifiers & Qt.ControlModifier) ? 3 : 2)
            else if (!(e.modifiers & Qt.ControlModifier))
                carpeta.elegir(i, 0)
        }
        function teclas(e) {
            const v = ventana.vistaActual()
            const ctrl = (e.modifiers & Qt.ControlModifier) !== 0
            const alt = (e.modifiers & Qt.AltModifier) !== 0
            const pasos = { [Qt.Key_Left]: "izq", [Qt.Key_Right]: "der", [Qt.Key_Up]: "arriba", [Qt.Key_Down]: "abajo",
                            [Qt.Key_Home]: "inicio", [Qt.Key_End]: "fin", [Qt.Key_PageUp]: "pagArriba", [Qt.Key_PageDown]: "pagAbajo" }
            if (!alt && pasos[e.key] !== undefined && !(v === lista && (e.key === Qt.Key_Left || e.key === Qt.Key_Right))) {
                mover(v, pasos[e.key], e)
            } else if (e.key === Qt.Key_Space && !ctrl) {
                vistaRapida(v.currentIndex >= 0 ? v.currentIndex : carpeta.primeraElegida())
            } else if (e.key === Qt.Key_Delete) {
                if (e.modifiers & Qt.ShiftModifier) eliminarParaSiempre()
                else aPapelera()
            } else if (e.key === Qt.Key_F2) {
                empezarNombre()
            } else if (ctrl && e.key === Qt.Key_A) {
                carpeta.elegirTodo()
            } else if (ctrl && e.key === Qt.Key_C) {
                copiar()
            } else if (ctrl && e.key === Qt.Key_X) {
                cortar()
            } else if (ctrl && e.key === Qt.Key_V) {
                pegar()
            } else if (ctrl && e.key === Qt.Key_Z) {
                // Deshacer lo último (entrega 3 § 3.3)
                if (typeof acciones.deshacer === "function")
                    acciones.deshacer()
            } else if (ctrl && (e.modifiers & Qt.ShiftModifier) && e.key === Qt.Key_N) {
                carpetaNueva()
            } else if (e.key === Qt.Key_Menu || (e.key === Qt.Key_F10 && (e.modifiers & Qt.ShiftModifier))) {
                const it = v.currentIndex >= 0 ? v.itemAtIndex(v.currentIndex) : null
                if (it) {
                    const p = it.mapToItem(app, it.width / 2, it.height / 2)
                    if (!carpeta.estaElegida(v.currentIndex))
                        carpeta.elegir(v.currentIndex, 0)
                    menuDe(v.currentIndex, p.x, p.y)
                } else {
                    const p = v.mapToItem(app, 40, 40)
                    menuVacio(p.x, p.y)
                }
            } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                abrirFila(v.currentIndex)
            } else if (e.key === Qt.Key_Backspace || (e.key === Qt.Key_Up && (e.modifiers & Qt.AltModifier))) {
                subir()
            } else if (e.key === Qt.Key_Left && (e.modifiers & Qt.AltModifier)) {
                atras()
            } else if (e.key === Qt.Key_Right && (e.modifiers & Qt.AltModifier)) {
                adelante()
            } else if (e.key === Qt.Key_F && (e.modifiers & Qt.ControlModifier)) {
                buscar.enfocar()
            } else if (e.key === Qt.Key_Escape) {
                if (franja.abierta) {
                    cerrarFranja(false)
                } else {
                    carpeta.elegirNada()
                    v.currentIndex = -1
                }
            } else if (!teclear(e)) {
                return
            }
            e.accepted = true
        }

        // --- El fondo ---------------------------------------------------------------------------
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, !sistema.hayDesenfoque ? 1 : ventana.visibility === Window.Maximized ? 0.97 : 0.92)
        }
        // Botones de atrás y adelante del ratón
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.BackButton | Qt.ForwardButton
            onClicked: (m) => m.button === Qt.BackButton ? app.atras() : app.adelante()
        }

        // --- Cabecera Borealis (48, Compacto 40; os-cabecera-borealis v1.1) ------------------------
        // Izquierda: Atrás · Adelante · ruta en pastillas. Centro de la ventana: "Buscar aquí" (30 %,
        // entre 240 y 420). Derecha: Cuadrícula/Lista y la píldora de controles.
        Cabecera {
            id: cabecera
            ventana: ventana
            acento: app.acento
            onPedirMenu: (lista, x, y) => { const p = menu.parent.mapFromItem(null, x, y); menu.abrir(lista, p.x, p.y) }
            anchoCentro: app.enEquipo ? 0 : Math.max(240, Math.min(420, Math.round(ventana.width * 0.3)))
            izquierda: [
                Row {
                    id: izquierda
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10
                    BotonRedondo {
                        lado: cabecera.compacto ? 32 : 36
                        camino: Iconos.atras
                        ayuda: "Atrás"
                        enabled: app.posicion > 0
                        onPulsado: app.atras()
                    }
                    BotonRedondo {
                        lado: cabecera.compacto ? 32 : 36
                        camino: Iconos.adelante
                        ayuda: "Adelante"
                        enabled: app.posicion < app.historial.length - 1
                        onPulsado: app.adelante()
                    }
                },
                // Ruta en pastillas: la carpeta actual en 700/18, las anteriores en 600/15.
                // Si no cabe, se corta por el principio con "…" (la carpeta actual siempre se ve)
                Item {
                    id: migas
                    x: izquierda.width + 4
                    width: Math.max(0, cabecera.anchoIzquierda - x)
                    height: cabecera.height
                    anchors.verticalCenter: parent.verticalCenter
                    clip: true
                    readonly property bool corta: filaMigas.width + 12 > width
                    Text {
                        id: puntos
                        visible: migas.corta
                        x: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: "…"
                        font.family: "Montserrat"
                        font.pixelSize: 15
                        font.weight: Grosor.contenido
                        color: Qt.rgba(1, 1, 1, 0.75)
                    }
                    Item {
                        x: migas.corta ? puntos.x + puntos.width + 6 : 0
                        width: migas.width - x
                        height: parent.height
                        clip: migas.corta
                        Row {
                            id: filaMigas
                            // Si no cabe, se ve el final (la carpeta actual)
                            x: migas.corta ? parent.width - width - 6 : 6
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 4
                            Repeater {
                                model: lugares.migas(app.rutaLocal)
                                delegate: Row {
                                    id: miga
                                    required property var modelData
                                    required property int index
                                    readonly property bool ultima: index === lugares.migas(app.rutaLocal).length - 1
                                    readonly property string destino: app.modoAdmin && miga.modelData.ruta.indexOf("/") === 0
                                                                      ? "admin:" + miga.modelData.ruta : miga.modelData.ruta
                                    spacing: 4
                                    Icono {
                                        visible: miga.index > 0
                                        anchors.verticalCenter: parent.verticalCenter
                                        camino: Iconos.adelante
                                        lado: 14
                                        trazo: 2
                                        tinta: Qt.rgba(1, 1, 1, 0.4)
                                    }
                                    Rectangle {
                                        width: textoMiga.implicitWidth + 24
                                        height: 36
                                        radius: 18
                                        color: encimaMiga.hovered ? "#26212b" : "transparent"
                                        activeFocusOnTab: true
                                        Text {
                                            id: textoMiga
                                            anchors.centerIn: parent
                                            text: miga.modelData.nombre
                                            font.family: "Montserrat"
                                            font.pixelSize: miga.ultima ? 18 : 15
                                            font.weight: miga.ultima ? Grosor.titulo : Grosor.contenido
                                            color: miga.ultima ? "white" : Qt.rgba(1, 1, 1, 0.75)
                                        }
                                        Aro {
                                            visible: encimaMiga.hovered || parent.activeFocus
                                            radio: 18
                                        }
                                        HoverHandler { id: encimaMiga }
                                        TapHandler { onTapped: app.ir(miga.destino) }
                                        Keys.onReturnPressed: app.ir(miga.destino)
                                    }
                                }
                            }
                            // Modo administradora: etiqueta de 24 en degradado con el escudo
                            Rectangle {
                                visible: app.modoAdmin
                                anchors.verticalCenter: parent.verticalCenter
                                width: filaAdmin.implicitWidth + 20
                                height: 24
                                radius: 12
                                gradient: Gradient {
                                    orientation: Gradient.Horizontal
                                    GradientStop { position: 0; color: Tema.uno }
                                    GradientStop { position: 0.55; color: Tema.medio }
                                    GradientStop { position: 1; color: Tema.dos }
                                }
                                Row {
                                    id: filaAdmin
                                    anchors.centerIn: parent
                                    spacing: 5
                                    Icono {
                                        anchors.verticalCenter: parent.verticalCenter
                                        camino: Iconos.escudo
                                        lado: 13
                                        trazo: 2.2
                                        tinta: "#171519"
                                    }
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: "Administradora"
                                        font.family: "Montserrat"
                                        font.pixelSize: 12
                                        font.weight: Grosor.titulo
                                        color: "#171519"
                                    }
                                }
                            }
                        }
                    }
                }
            ]
            centro: [
                // "Buscar aquí": busca dentro de la carpeta actual
                Rectangle {
                    id: buscar
                    property alias texto: entrada.text
                    function enfocar() { entrada.forceActiveFocus(); entrada.selectAll() }
                    width: parent.width
                    anchors.verticalCenter: parent.verticalCenter
                    height: cabecera.compacto ? 32 : 36
                    radius: height / 2
                    color: Qt.rgba(1, 1, 1, 0.1)
                    visible: !app.enEquipo
                    Icono {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        camino: Iconos.buscar
                        lado: 17
                        trazo: 2
                        tinta: Qt.rgba(1, 1, 1, 0.6)
                    }
                    TextInput {
                        id: entrada
                        anchors.left: parent.left
                        anchors.leftMargin: 36
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        clip: true
                        color: "white"
                        selectionColor: app.acento
                        font.family: "Montserrat"
                        font.pixelSize: 14
                        font.weight: Grosor.contenido
                        onTextChanged: carpeta.filtro = text
                        Keys.onEscapePressed: { text = ""; ventana.vistaActual().forceActiveFocus() }
                        Keys.onDownPressed: ventana.vistaActual().forceActiveFocus()
                        Keys.onReturnPressed: { const v = ventana.vistaActual(); v.forceActiveFocus(); if (v.count > 0) v.currentIndex = 0 }
                        Text {
                            visible: !entrada.text
                            text: "Buscar aquí"
                            font: entrada.font
                            color: Qt.rgba(1, 1, 1, 0.5)
                        }
                    }
                    Aro {
                        visible: entrada.activeFocus
                        radio: 18
                    }
                }
            ]
            derecha: [
                BotonRedondo {
                        lado: cabecera.compacto ? 32 : 36
                    visible: !app.enEquipo && !app.enPapelera
                    camino: Iconos.carpetaNueva
                    apagado: app.soloLectura
                    ayuda: app.soloLectura ? app.porQueSoloLectura : "Carpeta nueva"
                    onPulsado: app.carpetaNueva()
                },
                BotonRedondo {
                        lado: cabecera.compacto ? 32 : 36
                    id: botonVer
                    // El icono muestra la vista actual; abre el menú de vistas debajo del botón
                    camino: Iconos.vistas[app.vista]
                    ayuda: "Ver"
                    onPulsado: {
                        const p = botonVer.mapToItem(app, botonVer.width, botonVer.height + 8)
                        app.menuVista(p.x - 240, p.y)
                    }
                },
                BotonRedondo {
                        lado: cabecera.compacto ? 32 : 36
                    camino: Iconos.detalles
                    ayuda: "Detalles"
                    activo: app.conDetalles
                    onPulsado: app.cambiarDetalles()
                }
            ]
            // Cargando (pasados 300 ms): línea de 2 px con el degradado, debajo de la ruta. Sin ruedas.
            Rectangle {
                anchors.bottom: parent.bottom
                x: 14
                width: parent.width - 28
                height: 2
                radius: 1
                visible: carpeta.cargando
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Tema.uno }
                    GradientStop { position: 0.55; color: Tema.medio }
                    GradientStop { position: 1; color: Tema.dos }
                }
            }
        }

        // --- Cuerpo: panel izquierdo · línea para ajustar · archivos -------------------------------
        Item {
            id: cuerpo
            anchors.top: cabecera.bottom
            anchors.bottom: parent.bottom
            width: parent.width

            Lateral {
                id: lateral
                width: app.anchoLateral
                height: parent.height
                actual: carpeta.ruta
                acento: app.acento
                onIr: (ruta) => { app.ir(ruta); ventana.vistaActual().forceActiveFocus() }
                onSoltaron: (urls, ruta, copiar) => app.soltarEn(urls, ruta, copiar)
                onArrastreSobre: (urls, ruta, x, y) => app.arrastreSobre(urls, ruta, x, y)
                onArrastreFuera: (ruta) => app.arrastreFuera(ruta)
                editando: app.discoEditando
                editandoAqui: app.discoEnLateral
                discos: app.discosVistos
                nombrando: "nombrando" in acciones ? acciones.nombrando : ""
                onMenuDisco: (d, x, y) => { const p = lateral.mapToItem(app, x, y); app.discoEnLateral = true; app.menuDisco(d, p.x, p.y) }
                onNombrado: (ruta, nuevo) => app.nombrarDisco(ruta, nuevo)
                onSinNombrar: app.discoEditando = ""
            }
            // Ancho ajustable: 170 a 360; doble clic vuelve a 206; se recuerda
            Item {
                id: ajustar
                x: app.anchoLateral - 2
                width: 11
                height: parent.height
                z: 6
                Rectangle {
                    x: 4
                    width: 3
                    height: parent.height
                    radius: 2
                    color: app.acento
                    opacity: encimaAjustar.hovered || arrastre.active ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }
                HoverHandler { id: encimaAjustar; cursorShape: Qt.SplitHCursor }
                DragHandler {
                    id: arrastre
                    target: null
                    xAxis.enabled: true
                    yAxis.enabled: false
                    property int inicio: 0
                    onActiveChanged: {
                        if (active)
                            inicio = app.anchoLateral
                        else
                            sistema.escribir("Vista", "lateral", String(app.anchoLateral))
                    }
                    onTranslationChanged: app.anchoLateral = Math.max(170, Math.min(360, Math.round(inicio + translation.x)))
                }
                TapHandler {
                    onDoubleTapped: { app.anchoLateral = 206; sistema.escribir("Vista", "lateral", "206") }
                }
            }

            // Detalles (230, a la derecha, fuera del panel de archivos)
            Detalles {
                visible: app.conDetalles
                x: principal.x + principal.width
                width: 230
                height: parent.height - 12
                acento: app.acento
                enPapelera: app.enPapelera
                carpetaNombre: lugares.nombreDe(carpeta.ruta)
                estaEn: lugares.nombreDe(carpeta.ruta)
                cuantos: { app.revision; return carpeta.elegidos }
                datos: { app.revision; return carpeta.elegidos === 1 ? carpeta.info(carpeta.primeraElegida()) : null }
                abreCon: { app.revApps; return app.abreConDe(datos) }
                onCambiarApp: elegirApp.abrir([abreCon.ruta], abreCon.tipo)
                onAbrir: app.abrirFila(carpeta.primeraElegida())
                onRestaurar: app.restaurar()
                onAPapelera: app.aPapelera()
            }

            // Panel de archivos (v1.1 § 0.1): como el de Ajustes. Radio 22, blanco 4 %, sin borde ni
            // sombra; a 6 del lateral y a 12 del borde derecho y de abajo. La barra de estado va adentro.
            Item {
                id: principal
                x: app.anchoLateral + 6
                width: parent.width - x - (app.conDetalles ? 230 : 12)
                height: parent.height - 12
                Rectangle {
                    anchors.fill: parent
                    radius: 22
                    color: Qt.rgba(1, 1, 1, 0.04)
                }

                // Barra de estado (40)
                Row {
                    id: estado
                    x: 18
                    height: 40
                    spacing: 10
                    // Avisos cortos (errores, "Copiado…"): 4 s en lugar del número de elementos
                    Text {
                        id: avisoTexto
                        visible: false
                        anchors.verticalCenter: parent.verticalCenter
                        font.family: "Montserrat"
                        font.pixelSize: 13
                        font.weight: Grosor.contenido
                        color: Qt.rgba(1, 1, 1, 0.85)
                        Timer { id: olvidarAviso; interval: 4000; onTriggered: avisoTexto.visible = false }
                    }
                    Text {
                        visible: avisoTexto.visible && app.avisoBoton !== ""
                        anchors.verticalCenter: parent.verticalCenter
                        text: app.avisoBoton
                        font.family: "Montserrat"
                        font.pixelSize: 13
                        font.weight: Grosor.boton
                        color: app.acento
                        Accessible.role: Accessible.Button
                        Accessible.name: text
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        TapHandler {
                            onTapped: {
                                const f = app.avisoHacer
                                avisoTexto.visible = false
                                if (f)
                                    f()
                            }
                        }
                    }
                    Text {
                        visible: !avisoTexto.visible
                        anchors.verticalCenter: parent.verticalCenter
                        font.family: "Montserrat"
                        font.weight: Grosor.contenido
                        font.pixelSize: 13
                        color: Qt.rgba(1, 1, 1, 0.65)
                        text: {
                            if (carpeta.cargando)
                                return "Cargando… " + Formato.numero(carpeta.contados)
                            if (!carpeta.listo)
                                return ""
                            if (carpeta.ordenando)
                                return "Ordenando…"
                            const n = carpeta.total
                            if (carpeta.filtro)
                                return Formato.numero(n) + (n === 1 ? " resultado" : " resultados") + " de «" + carpeta.filtro + "» en " + lugares.nombreDe(carpeta.ruta)
                            if (app.enEquipo)
                                return ""
                            let base = n === 1 ? "1 elemento" : Formato.numero(n) + " elementos"
                            if (carpeta.elegidos > 0)
                                base += " · " + Formato.numero(carpeta.elegidos) + (carpeta.elegidos === 1 ? " elegido" : " elegidos")
                            for (const d of lugares.discos) {
                                if (d.extraible && (carpeta.ruta === d.ruta || carpeta.ruta.indexOf(d.ruta + "/") === 0))
                                    return base + " · " + Formato.gb(d.libre) + " libres"
                            }
                            return base
                        }
                    }
                    // Este PC: barra del espacio usado
                    Rectangle {
                        visible: false            // Este PC "Horizonte": cada tarjeta ya lo dice
                        anchors.verticalCenter: parent.verticalCenter
                        width: 220
                        height: 6
                        radius: 3
                        color: Qt.rgba(1, 1, 1, 0.14)
                        Rectangle {
                            width: parent.width * (1 - lugares.libre / Math.max(1, lugares.total))
                            height: parent.height
                            radius: 3
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: Tema.uno }
                                GradientStop { position: 0.55; color: Tema.medio }
                                GradientStop { position: 1; color: Tema.dos }
                            }
                        }
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    height: 40
                    spacing: 12
                    // Copias y movimientos en curso (en Aura con la entrega 3)
                    Text {
                        visible: acciones.trabajando
                        anchors.verticalCenter: parent.verticalCenter
                        text: acciones.textoTrabajo
                        font.family: "Montserrat"
                        font.weight: Grosor.contenido
                        font.pixelSize: 13
                        color: Qt.rgba(1, 1, 1, 0.65)
                    }
                    Boton {
                        visible: app.enPapelera && lugares.enPapelera > 0
                        anchors.verticalCenter: parent.verticalCenter
                        height: 30
                        radius: 15
                        texto: "Vaciar la Papelera"
                        estilo: "w"
                        onPulsado: app.vaciar()
                    }
                }

                // Franja para confirmar (52, Melon 10 %): lo que no tiene vuelta atrás
                Rectangle {
                    id: franja
                    property bool abierta: false
                    property string texto: ""
                    property string boton: ""
                    anchors.top: estado.bottom
                    width: parent.width
                    height: abierta ? 52 : 0
                    clip: true
                    color: Qt.rgba(254 / 255, 149 / 255, 101 / 255, 0.1)
                    Behavior on height { NumberAnimation { duration: 250; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
                    Row {
                        x: 18
                        width: parent.width - 36
                        height: 52
                        spacing: 10
                        Text {
                            width: parent.width - cancelarFranja.width - siFranja.width - 20
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: franja.texto
                            font.family: "Montserrat"
                            font.pixelSize: 14
                            font.weight: Grosor.contenido
                            color: "#fe9565"
                        }
                        Boton {
                            id: cancelarFranja
                            anchors.verticalCenter: parent.verticalCenter
                            texto: "Cancelar"
                            onPulsado: app.cerrarFranja(false)
                            Keys.onEscapePressed: app.cerrarFranja(false)
                        }
                        Boton {
                            id: siFranja
                            anchors.verticalCenter: parent.verticalCenter
                            texto: franja.boton
                            estilo: "w"
                            onPulsado: app.cerrarFranja(true)
                            Keys.onEscapePressed: app.cerrarFranja(false)
                        }
                    }
                }

                // Franja del panel (avisos y permisos § 3): cómo es el lugar donde estás. No se cierra.
                Item {
                    id: franjaSistema
                    anchors.top: franja.bottom
                    x: 14
                    width: parent.width - 28
                    height: franjaLugar.hay ? franjaLugar.height + 28 : 0
                    FranjaLugar {
                        id: franjaLugar
                        y: 14
                        width: parent.width
                        readonly property var f: app.franjaAqui
                        clave: f ? f.clave : ""
                        tinta: f ? f.tinta : "white"
                        glifo: f ? f.glifo : ""
                        titulo: f ? f.titulo : ""
                        texto: f ? f.texto : ""
                        boton: f ? f.boton : ""
                        respuesta: f && f.respuesta ? f.respuesta : ""
                        onPulsado: if (f && f.hacer) f.hacer()
                    }
                }

                // Lista: títulos de columna (clic ordena; otro clic invierte). El Nombre siempre se queda.
                Item {
                    id: titulos
                    visible: app.vista === "det" && !app.enEquipo
                    anchors.top: franjaSistema.bottom
                    x: 18
                    width: parent.width - 36
                    height: visible ? 38 : 0
                    Row {
                        x: 54
                        width: parent.width - 54 - 12
                        height: 30
                        spacing: 12
                        component Titulo: Text {
                            property string clave: ""
                            height: 30
                            verticalAlignment: Text.AlignVCenter
                            font.family: "Montserrat"
                            font.pixelSize: 12
                            font.weight: Grosor.titulo
                            font.letterSpacing: 12 * 0.06
                            font.capitalization: Font.AllUppercase
                            color: carpeta.orden === clave ? app.acento : (encimaT.hovered ? "white" : Qt.rgba(1, 1, 1, 0.6))
                            HoverHandler { id: encimaT }
                            TapHandler {
                                onTapped: {
                                    if (carpeta.orden === parent.clave)
                                        carpeta.ascendente = !carpeta.ascendente
                                    else {
                                        carpeta.ascendente = true
                                        carpeta.orden = parent.clave
                                    }
                                }
                            }
                        }
                        Titulo {
                            clave: "nombre"
                            text: "Nombre"
                            width: parent.width - app.columnas.length * 116 - 40
                        }
                        Repeater {
                            model: app.columnas
                            delegate: Titulo {
                                required property string modelData
                                clave: modelData
                                width: 104
                                horizontalAlignment: Text.AlignRight
                                text: ({ tamano: "Tamaño", cambiado: "Cambiado", creado: "Creado", tipo: "Tipo" })[modelData]
                            }
                        }
                        // Elegir columnas: se suman Tipo y Creado
                        Item {
                            width: 28
                            height: 30
                            Icono {
                                anchors.centerIn: parent
                                camino: Iconos.columnas
                                lado: 16
                                trazo: 1.8
                                tinta: menuColumnas.visible || encimaCol.hovered ? "white" : Qt.rgba(1, 1, 1, 0.6)
                            }
                            HoverHandler { id: encimaCol }
                            TapHandler { onTapped: menuColumnas.visible = !menuColumnas.visible }
                        }
                    }
                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 8
                        width: parent.width
                        height: 1
                        color: Qt.rgba(1, 1, 1, 0.1)
                    }
                }

                // --- Los archivos ------------------------------------------------------------------
                Item {
                    id: area
                    anchors.top: titulos.visible ? titulos.bottom : franjaSistema.bottom
                    anchors.bottom: parent.bottom
                    // 6 de aire alrededor dentro de la vista: el aro de foco sale 5 por fuera y no se corta
                    x: 12
                    width: parent.width - 24
                    opacity: 1
                    NumberAnimation on opacity { id: fundido; running: false; from: 0.35; to: 1; duration: 120 }

                    // Espacio vacío (debajo de las vistas): recuadro para elegir, clic derecho y soltar
                    MouseArea {
                        id: vacio
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        property bool recuadro: false
                        property point inicio: Qt.point(0, 0)      // en coordenadas del contenido
                        property point actual: Qt.point(0, 0)      // en coordenadas de la vista
                        property bool conCtrl: false
                        function contenido(x, y) {
                            const v = ventana.vistaActual()
                            return Qt.point(x + v.contentX, y + v.contentY)
                        }
                        onPressed: (m) => {
                            const v = ventana.vistaActual()
                            v.forceActiveFocus()
                            menu.cerrar()
                            if (m.button === Qt.RightButton) {
                                carpeta.elegirNada()
                                v.currentIndex = -1
                                const p = mapToItem(app, m.x, m.y)
                                app.menuVacio(p.x, p.y)
                                return
                            }
                            conCtrl = (m.modifiers & (Qt.ControlModifier | Qt.ShiftModifier)) !== 0
                            if (!conCtrl) {
                                carpeta.elegirNada()
                                v.currentIndex = -1
                            }
                            carpeta.guardarBase()
                            inicio = contenido(m.x, m.y)
                            actual = Qt.point(m.x, m.y)
                        }
                        onPositionChanged: (m) => {
                            if (!pressed || app.enEquipo)
                                return
                            actual = Qt.point(m.x, m.y)
                            if (!recuadro && Math.abs(contenido(m.x, m.y).x - inicio.x) + Math.abs(contenido(m.x, m.y).y - inicio.y) < 6)
                                return
                            recuadro = true
                            elegirEnRecuadro()
                        }
                        onReleased: { recuadro = false; subirBajar.stop() }
                        onCanceled: { recuadro = false; subirBajar.stop() }
                        // Las filas que toca el recuadro (cuentas, sin pedir nada a la vista)
                        function elegirEnRecuadro() {
                            const v = ventana.vistaActual()
                            const b = contenido(actual.x, actual.y)
                            const x1 = Math.min(inicio.x, b.x), x2 = Math.max(inicio.x, b.x)
                            const y1 = Math.min(inicio.y, b.y), y2 = Math.max(inicio.y, b.y)
                            const filas = []
                            const n = v.count
                            if (v === cuadricula) {
                                const cols = Math.max(1, Math.floor((v.width - v.leftMargin - v.rightMargin) / v.cellWidth))
                                const r1 = Math.max(0, Math.floor(y1 / v.cellHeight)), r2 = Math.floor(y2 / v.cellHeight)
                                for (let r = r1; r <= r2; ++r) {
                                    for (let c = 0; c < cols; ++c) {
                                        const i = r * cols + c
                                        if (i >= n)
                                            break
                                        const ix = c * v.cellWidth, iy = r * v.cellHeight
                                        if (ix < x2 && ix + app.anchoElemento > x1 && iy < y2 && iy + app.altoElemento > y1)
                                            filas.push(i)
                                    }
                                }
                            } else {
                                const h = app.altoFila
                                const a = Math.max(0, Math.floor((y1 - 3) / h)), z = Math.min(n - 1, Math.floor((y2 + 3) / h))
                                for (let i = a; i <= z; ++i) {
                                    if (i * h + 3 < y2 && i * h + h - 3 > y1)
                                        filas.push(i)
                                }
                            }
                            carpeta.elegirFilas(filas, conCtrl)
                            // Cerca de arriba o de abajo: la vista se desplaza sola
                            if (actual.y < 24 || actual.y > height - 24)
                                subirBajar.start()
                            else
                                subirBajar.stop()
                        }
                        Timer {
                            id: subirBajar
                            interval: 16
                            repeat: true
                            onTriggered: {
                                const v = ventana.vistaActual()
                                app.desplazar(v, vacio.actual.y < 24 ? 14 : -14)
                                vacio.elegirEnRecuadro()
                            }
                        }
                    }
                    // Soltar en el espacio vacío: a la carpeta abierta (también desde otras apps)
                    DropArea {
                        id: soltarVista
                        anchors.fill: parent
                        enabled: !app.enEquipo
                        property var urlsAhora: []
                        function avisarPosicion(d) {
                            const p = mapToItem(null, d.x, d.y)
                            app.arrastreSobre(urlsAhora, carpeta.ruta, p.x, p.y)
                        }
                        onEntered: (d) => { urlsAhora = d.urls.map(u => String(u)); avisarPosicion(d) }
                        onPositionChanged: (d) => avisarPosicion(d)
                        onExited: app.arrastreFuera(carpeta.ruta)
                        onDropped: (d) => {
                            app.soltarEn(d.urls.map(u => String(u)), carpeta.ruta, false)
                            d.accept(Qt.CopyAction)
                        }
                    }
                    WheelHandler {
                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                        onWheel: (w) => {
                            menu.cerrar()
                            if (w.modifiers & Qt.ControlModifier) {     // "Ctrl" + rueda: tamaño de los iconos
                                if (w.angleDelta.y !== 0)
                                    app.cambiarTamano(w.angleDelta.y > 0 ? 1 : -1)
                                return
                            }
                            const v = app.enEquipo ? horizonte : ventana.vistaActual()
                            app.desplazar(v, w.pixelDelta.y !== 0 ? w.pixelDelta.y : w.angleDelta.y)
                        }
                    }

                    // Este PC: los discos como "Horizonte" (ficha v1.2 § 0.1)
                    Horizonte {
                        id: horizonte
                        visible: app.enEquipo
                        anchors.fill: parent
                        vista: app.vista
                        acento: app.acento
                        discos: app.discosVistos
                        onVisibleChanged: if (visible) { contentY = 0; animar() }
                        onAbrir: (ruta) => app.ir(ruta === "equipo" ? "/" : ruta)
                        onExpulsar: (ruta, nombre) => app.expulsar(ruta, nombre)
                        onMenu: (ruta, x, y) => {
                            const p = horizonte.mapToItem(app, x, y)
                            app.discoEnLateral = false
                            app.menuDisco(lugares.discos.find(d => d.ruta === ruta), p.x, p.y)
                        }
                        editando: app.discoEnLateral ? "" : app.discoEditando
                        nombrando: "nombrando" in acciones ? acciones.nombrando : ""
                        onNombrado: (ruta, nuevo) => app.nombrarDisco(ruta, nuevo)
                        onSinNombrar: app.discoEditando = ""
                        onAbrirApp: (programa) => { if (typeof lugares.abrirNube === "function") lugares.abrirNube(programa) }
                        onPedirNombre: (ruta) => { app.discoEnLateral = false; app.empezarNombreDisco(lugares.discos.find(d => d.ruta === ruta)) }
                    }

                    GridView {
                        id: cuadricula
                        visible: !app.enLista && !app.enEquipo
                        anchors.fill: parent
                        clip: true
                        leftMargin: 6
                        rightMargin: 6
                        topMargin: 16
                        bottomMargin: 6
                        model: visible ? carpeta : null
                        // Celda = elemento + 10 de aire (pequeños: filas de 40 con 4 entre filas y 8 entre columnas)
                        cellWidth: app.anchoElemento + (app.vista === "sm" ? 8 : 10)
                        cellHeight: app.altoElemento + (app.vista === "sm" ? 4 : 14)
                        currentIndex: -1
                        interactive: false             // la rueda y la barra desplazan; arrastrar elige
                        keyNavigationEnabled: false    // las flechas las maneja app.teclas (eligen)
                        boundsBehavior: Flickable.StopAtBounds
                        highlightFollowsCurrentItem: false
                        cacheBuffer: 400
                        reuseItems: true
                        onContentYChanged: app.avisarVisibles()
                        Keys.onPressed: (e) => app.teclas(e)
                        C.ScrollBar.vertical: Desplazador {}
                        delegate: ItemCuadricula {
                            acento: app.acento
                            tamano: app.enLista ? "md" : app.vista
                            conFoco: GridView.isCurrentItem && cuadricula.activeFocus
                            renombrando: app.renombrando !== "" && app.renombrando === ruta
                            cortado: acciones.cortados.length > 0 && acciones.cortados.indexOf(ruta) >= 0
                            arrastrable: !app.enEquipo && !app.enPapelera
                            soltable: !app.enEquipo && !app.enPapelera
                            uris: app.uris
                            administra: sistema.administradora === true
                            sinEmblemas: app.modoAdmin === true
                            onPresion: (mods, boton, x, y) => { const p = mapToItem(app, x, y); app.presionEn(index, mods, boton, p.x, p.y) }
                            onClic: (mods) => app.clicEn(index, mods)
                            onAbrir: app.abrirFila(index)
                            onSoltaron: (urls, copiar) => app.soltarEn(urls, ruta, copiar)
                            onArrastreSobre: (urls, x, y) => app.arrastreSobre(urls, ruta, x, y)
                            onArrastreFuera: app.arrastreFuera(ruta)
                            onLlevar: (imagen, x, y) => app.llevar(imagen, x, y)
                        }
                    }
                    ListView {
                        id: lista
                        visible: app.enLista && !app.enEquipo
                        anchors.fill: parent
                        clip: true
                        leftMargin: 6
                        rightMargin: 6
                        topMargin: 6
                        bottomMargin: 6
                        model: visible ? carpeta : null
                        currentIndex: -1
                        interactive: false
                        keyNavigationEnabled: false
                        boundsBehavior: Flickable.StopAtBounds
                        highlightFollowsCurrentItem: false
                        cacheBuffer: 400
                        reuseItems: true
                        onContentYChanged: app.avisarVisibles()
                        Keys.onPressed: (e) => app.teclas(e)
                        C.ScrollBar.vertical: Desplazador {}
                        delegate: ItemLista {
                            width: lista.width - 12
                            acento: app.acento
                            contenido: app.vista === "cont"
                            columnas: app.columnas
                            conFoco: ListView.isCurrentItem && lista.activeFocus
                            renombrando: app.renombrando !== "" && app.renombrando === ruta
                            cortado: acciones.cortados.length > 0 && acciones.cortados.indexOf(ruta) >= 0
                            arrastrable: !app.enEquipo && !app.enPapelera
                            soltable: !app.enEquipo && !app.enPapelera
                            uris: app.uris
                            administra: sistema.administradora === true
                            sinEmblemas: app.modoAdmin === true
                            onPresion: (mods, boton, x, y) => { const p = mapToItem(app, x, y); app.presionEn(index, mods, boton, p.x, p.y) }
                            onClic: (mods) => app.clicEn(index, mods)
                            onAbrir: app.abrirFila(index)
                            onSoltaron: (urls, copiar) => app.soltarEn(urls, ruta, copiar)
                            onArrastreSobre: (urls, x, y) => app.arrastreSobre(urls, ruta, x, y)
                            onArrastreFuera: app.arrastreFuera(ruta)
                            onLlevar: (imagen, x, y) => app.llevar(imagen, x, y)
                        }
                    }

                    // Cambiar nombre (F2) y Carpeta nueva: UN solo campo, de la ventana, puesto encima del
                    // nombre del elemento (sigue al elemento al desplazar). Crece y se encoge con el texto.
                    Loader {
                        id: campoNombre
                        active: app.renombrando !== ""
                        z: 30
                        readonly property var v: ventana.vistaActual()
                        readonly property int fila: { app.revision; return active ? carpeta.filaDe(app.nombreDe(app.renombrando)) : -1 }
                        readonly property var elemento: { v.contentY; v.count; return fila >= 0 ? v.itemAtIndex(fila) : null }
                        readonly property point lugar: { v.contentY; v.contentX; return elemento ? elemento.mapToItem(parent, 0, 0) : Qt.point(-1000, -1000) }
                        readonly property real icono: app.vista === "xl" ? 128 : app.vista === "lg" ? 80 : 56
                        readonly property real celda: app.vista === "xl" ? 196 : app.vista === "lg" ? 136 : 112
                        x: v === cuadricula ? (app.vista === "sm" ? lugar.x + 46 : lugar.x + (celda - width) / 2)
                                            : lugar.x + (app.vista === "cont" ? 76 : 44)
                        y: v === cuadricula ? (app.vista === "sm" ? lugar.y + 7 : lugar.y + 10 + icono + 7)
                                            : lugar.y + (app.vista === "cont" ? 13 : 12)
                        visible: elemento !== null
                        onVisibleChanged: if (visible && item) item.enfocar()
                        sourceComponent: CampoNombre {
                            texto: app.nombreDe(app.renombrando)
                            carpeta: sistema.esCarpeta(app.renombrando)
                            prohibidos: "/"
                            textoNoAdmite: "Los nombres no pueden llevar"
                            centrado: campoNombre.v === cuadricula && app.vista !== "sm"
                            maximo: campoNombre.v === cuadricula ? (app.vista === "sm" ? 170 : Math.max(200, campoNombre.celda + 20))
                                  : Math.max(120, lista.width - 44 - (app.vista === "cont" ? 116 : app.columnas.length * 116) - 120)
                            acento: app.acento
                            onListo: (nuevo) => app.terminarNombre(nuevo)
                            onCancelado: app.cancelarNombre()
                        }
                    }

                    // El recuadro: borde 2 del énfasis, relleno al 18 %, radio 8
                    Rectangle {
                        visible: vacio.recuadro
                        readonly property var v: ventana.vistaActual()
                        // En coordenadas de la vista, sin salirse de ella (al desplazar, el inicio queda fuera)
                        readonly property real ax: vacio.inicio.x - v.contentX
                        readonly property real ay: vacio.inicio.y - v.contentY
                        // (nombres propios: "izquierda" y "derecha" ya son piezas de la cabecera)
                        readonly property real bordeArriba: Math.max(-2, Math.min(ay, vacio.actual.y))
                        readonly property real bordeAbajo: Math.min(parent.height + 2, Math.max(ay, vacio.actual.y))
                        readonly property real bordeIzq: Math.max(-2, Math.min(ax, vacio.actual.x))
                        readonly property real bordeDer: Math.min(parent.width + 2, Math.max(ax, vacio.actual.x))
                        x: bordeIzq
                        y: bordeArriba
                        width: Math.max(0, bordeDer - bordeIzq)
                        height: Math.max(0, bordeAbajo - bordeArriba)
                        radius: 8
                        color: Qt.rgba(app.acento.r, app.acento.g, app.acento.b, 0.18)
                        border.width: 2
                        border.color: app.acento
                        z: 20
                    }

                    // Vacío: solo cuando de verdad terminó de leer (velocidad § 4.4)
                    EstadoPanel {
                        id: vacio2
                        anchors.centerIn: parent
                        visible: carpeta.listo && carpeta.total === 0 && !carpeta.lenta
                        // Por qué no se abrió (avisos y permisos § 4)
                        readonly property var acceso: { carpeta.ruta; carpeta.existe
                            return !carpeta.existe && !app.modoAdmin && typeof sistema.acceso === "function" ? sistema.acceso(carpeta.ruta) : null }
                        readonly property bool yaNoEsta: acceso !== null && !acceso.existe
                        readonly property bool sinPermiso: acceso !== null && acceso.existe && !acceso.legible
                        readonly property bool otraPersona: sinPermiso && acceso.otraPersona === true
                        readonly property bool administra: sistema.administradora === true
                        readonly property string nombre: app.nombreDe(carpeta.ruta)
                        readonly property var volver: ({ texto: "Volver", hacer: () => app.atras() })
                        clave: carpeta.ruta + (yaNoEsta ? ":no" : sinPermiso ? ":permiso" : "")
                        glifo: yaNoEsta ? Iconos.carpeta : sinPermiso ? (administra ? Iconos.candado : Iconos.prohibido)
                             : app.enPapelera ? Iconos.papelera : carpeta.filtro ? Iconos.buscar : Iconos.carpeta
                        dibujo: yaNoEsta ? "ya-no-esta" : sinPermiso ? (administra ? "candado" : "prohibido") : ""
                        titulo: yaNoEsta ? "«" + nombre + "» ya no está"
                              : sinPermiso ? (otraPersona ? "Esta carpeta es de otra persona" : "Esta carpeta es del sistema")
                              : !carpeta.existe ? "No se pudo abrir esta carpeta"
                              : carpeta.filtro ? "No encontramos nada con ese nombre"
                              : app.enPapelera ? "La Papelera está vacía" : "Esta carpeta está vacía"
                        texto: yaNoEsta ? "Puede que se haya movido, cambiado de nombre o borrado. Revisa la Papelera."
                             : sinPermiso && administra ? (otraPersona
                                   ? "«" + nombre + "» es la carpeta personal de otra cuenta. Puedes abrirla porque administras este PC, pero confirma que eres tú."
                                   : "Para verla, confirma que eres tú. Ten cuidado: cambiar algo aquí puede afectar a Borealis.")
                             : sinPermiso ? "Solo quien administra este PC puede abrirla."
                             : !carpeta.existe ? "Puede que ya no exista o que no tengas permiso para verla."
                             : carpeta.filtro ? "Prueba con otra palabra."
                             : app.enPapelera ? "Lo que borres llega aquí y se puede recuperar."
                             : "Arrastra archivos aquí o crea una carpeta con el botón de arriba."
                        botones: yaNoEsta ? [volver, { texto: "Abrir la Papelera", principal: true, hacer: () => app.ir(lugares.papelera) }]
                               : sinPermiso && administra && typeof app.abrirComoAdmin === "function"
                                 ? [volver, { texto: "Abrir con tu contraseña", principal: true, hacer: () => app.abrirComoAdmin(carpeta.ruta) }]
                               : !carpeta.existe ? [volver] : []
                        nota: sinPermiso && !administra ? "Si crees que deberías verla, pídeselo a quien administra este PC." : ""
                    }

                    // 10 s sin respuesta: "Esta carpeta tarda en responder" (regla de fondo)
                    Rectangle {
                        anchors.centerIn: parent
                        visible: carpeta.lenta
                        width: 420
                        height: 150
                        radius: 24
                        color: "#2a2430"
                        border.color: Qt.rgba(1, 1, 1, 0.14)
                        Column {
                            anchors.centerIn: parent
                            spacing: 16
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "Esta carpeta tarda en responder"
                                font.family: "Montserrat"
                                font.pixelSize: 16
                                font.weight: Grosor.titulo
                                color: "white"
                            }
                            Row {
                                anchors.horizontalCenter: parent.horizontalCenter
                                spacing: 12
                                Repeater {
                                    model: [{ t: "Volver", p: false }, { t: "Seguir esperando", p: true }]
                                    delegate: Rectangle {
                                        required property var modelData
                                        width: textoB.implicitWidth + 32
                                        height: 36
                                        radius: 18
                                        color: modelData.p ? "transparent" : Qt.rgba(1, 1, 1, 0.1)
                                        gradient: modelData.p ? degradado : null
                                        Gradient {
                                            id: degradado
                                            orientation: Gradient.Horizontal
                                            GradientStop { position: 0; color: Tema.uno }
                                            GradientStop { position: 0.55; color: Tema.medio }
                                            GradientStop { position: 1; color: Tema.dos }
                                        }
                                        Text {
                                            id: textoB
                                            anchors.centerIn: parent
                                            text: parent.modelData.t
                                            font.family: "Montserrat"
                                            font.pixelSize: 13
                                            font.weight: Grosor.boton
                                            color: parent.modelData.p ? "#171519" : "white"
                                        }
                                        Aro { visible: encimaB.hovered; radio: 18 }
                                        HoverHandler { id: encimaB }
                                        TapHandler {
                                            onTapped: parent.modelData.p ? carpeta.seguirEsperando() : app.atras()
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Menú para elegir columnas
                Rectangle {
                    id: menuColumnas
                    visible: false
                    z: 40
                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    y: titulos.y + 34
                    width: 220
                    height: colMenu.height + 16
                    radius: 20
                    color: "#2a2430"
                    border.color: Qt.rgba(1, 1, 1, 0.14)
                    Column {
                        id: colMenu
                        x: 8
                        y: 8
                        width: parent.width - 16
                        Repeater {
                            model: [{ c: "tamano", t: "Tamaño" }, { c: "cambiado", t: "Cambiado" }, { c: "tipo", t: "Tipo" }, { c: "creado", t: "Creado" }]
                            delegate: Rectangle {
                                required property var modelData
                                readonly property bool puesta: app.columnas.indexOf(modelData.c) >= 0
                                width: colMenu.width
                                height: 38
                                radius: 19
                                color: encimaM.hovered ? "#3c3448" : "transparent"
                                Text {
                                    x: 14
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: parent.modelData.t
                                    font.family: "Montserrat"
                                    font.pixelSize: 14
                                    font.weight: Grosor.contenido
                                    color: "white"
                                }
                                Icono {
                                    visible: parent.puesta
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    camino: Iconos.marca
                                    lado: 18
                                    trazo: 2
                                    tinta: app.acento
                                }
                                HoverHandler { id: encimaM }
                                TapHandler {
                                    onTapped: {
                                        const c = parent.modelData.c
                                        const orden = ["tamano", "cambiado", "tipo", "creado"]
                                        let l = app.columnas.slice()
                                        l = parent.puesta ? l.filter(x => x !== c) : l.concat([c])
                                        l.sort((a, b) => orden.indexOf(a) - orden.indexOf(b))
                                        app.columnas = l
                                        sistema.escribir("Vista", "columnas", JSON.stringify(l))
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // Píldora "Copiar" o "Mover" (entrega 3 § 7): aparece con un fundido cuando el cursor lleva 600 ms
        // sobre el mismo destino (lo mismo que tarda la carpeta en resaltarse), centrada encima del icono
        // que se arrastra, para que no quede tapada por él.
        Timer {
            id: esperarPildora
            interval: 600
        }
        Connections {
            target: app
            property string antes: ""
            function onArrastrandoChanged() {
                if (app.arrastrando.ruta !== antes) {
                    antes = app.arrastrando.ruta
                    if (antes !== "")
                        esperarPildora.restart()
                    else
                        esperarPildora.stop()
                }
            }
        }
        Rectangle {
            id: pildoraArrastre
            z: 1000
            readonly property bool mostrar: app.arrastrando.ruta !== "" && !app.arrastrando.nada && !esperarPildora.running
            // Mitad del icono que va pegado al cursor (según la vista)
            readonly property real mitadIcono: (({ xl: 128, lg: 80, md: 56, sm: 28, det: 30, cont: 48 })[app.vista] || 56) / 2
            visible: opacity > 0
            opacity: mostrar ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            x: app.arrastrando.x - width / 2
            y: app.arrastrando.y - mitadIcono - height - 8
            width: textoArrastre.implicitWidth + 24
            height: 26
            radius: 13
            color: "#2a2430"
            border.color: Qt.rgba(app.acento.r, app.acento.g, app.acento.b, 0.65)
            Text {
                id: textoArrastre
                anchors.centerIn: parent
                text: app.arrastrando.modo === "mover" ? "Mover" : "Copiar"
                font.family: "Montserrat"
                font.pixelSize: 12
                font.weight: Grosor.boton
                color: "white"
            }
        }

        // Vista rápida: lo de atrás se desenfoca
        layer.enabled: rapida.visible
        layer.effect: MultiEffect {
            blurEnabled: true
            blur: 1
            blurMax: 28
        }
    }

    // Encima de todo (fuera de "app" para no desenfocarse con ella)
    VistaRapida {
        id: rapida
        onCerrar: ventana.vistaActual().forceActiveFocus()
        onAbrirEnApp: {
            const d = datos
            if (d && !d.carpeta)
                sistema.abrir(d.ruta)
            else if (d)
                app.ir(d.ruta)
        }
    }
    // "Esc" mientras se escribe un nombre: siempre cancela y deja el nombre anterior
    Shortcut {
        sequence: "Esc"
        enabled: app.renombrando !== ""
        onActivated: app.cancelarNombre()
    }
    // Para Aura: una copia instantánea hacia una carpeta que no está a la vista avisa "Copiado en «…»"
    // Si el disco cambió de ruta al ponerle el nombre, Archivos sigue dentro
    Connections {
        target: acciones
        ignoreUnknownSignals: true
        function onDiscoNombrado(ruta, nuevaRuta) {
            if (app.pedidoNombre && app.pedidoNombre.ruta === ruta) {
                let n = Object.assign({}, app.nombresNuevos)
                n[nuevaRuta] = app.pedidoNombre.nombre
                app.nombresNuevos = n
                app.pedidoNombre = null
            }
            // Que el sistema confirme la etiqueta nueva (tarda un instante)
            if (typeof lugares.releer === "function")
                for (const ms of [300, 1200, 3000])
                    releerLuego.createObject(app, { interval: ms })
            if (nuevaRuta === ruta)
                return
            const r = carpeta.ruta
            if (r === ruta || r.indexOf(ruta + "/") === 0)
                app.ir(nuevaRuta + r.substring(ruta.length))
        }
    }
    // Cuando el sistema ya informa el nombre nuevo (o el disco se fue), se deja de mostrar el propio
    Connections {
        target: lugares
        function onDiscosChanged() {
            let n = {}
            let cambio = false
            for (const r in app.nombresNuevos) {
                const d = lugares.discos.find(x => x.ruta === r)
                if (d && d.nombre !== app.nombresNuevos[r]) n[r] = app.nombresNuevos[r]
                else cambio = true
            }
            if (cambio)
                app.nombresNuevos = n
        }
    }
    Component {
        id: releerLuego
        Timer {
            running: true
            onTriggered: { lugares.releer(); destroy() }
        }
    }
    Binding {
        target: acciones
        property: "carpetaVista"
        value: carpeta.ruta
        when: "carpetaVista" in acciones
    }
    // "«foto.jpg» ya existe en «Imágenes»" (entrega 3 § 3.2)
    Conflicto {
        acento: app.acento
        datos: "conflicto" in acciones ? acciones.conflicto : ({})
        onRespuesta: (que, todos) => acciones.responder(que, todos)
        onAbiertoChanged: if (!abierto) ventana.vistaActual().forceActiveFocus()
    }
    ElegirApp {
        id: elegirApp
        transientParent: ventana
        acento: app.acento
        onElegida: app.revApps++
    }
    Menu {
        id: menu
        acento: app.acento
        onCerrado: if (!app.renombrando && !app.discoEditando && !franja.abierta) ventana.vistaActual().forceActiveFocus()
    }
    Connections {
        target: acciones
        function onAviso(texto) { app.avisar(texto) }
        function onCambio() { carpeta.refrescar() }
    }
}
