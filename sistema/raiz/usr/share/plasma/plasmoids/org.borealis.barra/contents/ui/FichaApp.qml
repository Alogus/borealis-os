/*
 * Borealis OS · Una app en la Barra: fijada o abierta sin fijar.
 * Clic, menú (Quitar de la Barra · Fijar en la Barra · Cerrar ventana), reordenar arrastrando,
 * nombre o miniaturas al pasar el ratón. docs/fichas/os-barra.md (v2) § 5 y § 6.
 */
import QtQuick
import org.kde.plasma.extras as PlasmaExtras

Ficha {
    id: app

    property var barra
    required property var model
    required property int index
    property bool seccionFijadas: true
    readonly property bool fijada: model.IsLauncher === true || model.HasLauncher === true

    visible: fijada === seccionFijadas
    lado: barra.lado
    circular: barra.circular
    nombre: model.display || ""
    nombreLector: nombre + (conAro ? ", te faltan " + (10 - barra.conoceHechos) + " pasos" : "")
                  + (abierta ? ", abierta" : "") + (fijada ? ", fijada" : ", sin fijar")
    // Conoce Borealis mientras falten pasos: aro de avance y "Conoce Borealis · te faltan <n>"
    readonly property bool conAro: appId === "org.borealis.conoce" && barra.conoceHechos >= 0
    avance: conAro ? barra.conoceHechos / 10 : -1
    readonly property string etiquetaVer: conAro ? "Conoce Borealis · te faltan " + (10 - barra.conoceHechos) : nombre
    // Las apps muestran siempre su propio icono, tal como viene
    icono: model.decoration
    appId: String(model.AppId || "").replace(/\.desktop$/, "")
    abierta: model.IsWindow === true
    alFrente: abierta && model.IsActive === true
    fondo: fijada ? 0.09 : 0.06
    arrastrable: fijada

    onClic: {
        barra.ocultarEtiqueta()
        if (!(model.ChildCount > 1))
            barra.cerrarMiniaturas()
        barra.activar(index, model, app)
    }
    onPedirMenu: (x, y) => {
        barra.ocultarEtiqueta()
        barra.cerrarMiniaturas()
        menu.open(x, y)
    }

    // Enfocar = ver (ratón encima o foco de teclado), a los 0,5 s:
    // app cerrada -> su nombre · app abierta -> la miniatura de su ventana o ventanas
    readonly property bool pideVer: (ratonEncima || activeFocus) && !moviendo
    onPideVerChanged: {
        if (pideVer) {
            if (abierta)
                barra.pedirMiniaturas(app, index, false)
            else
                barra.pedirEtiqueta(app, etiquetaVer)
        } else {
            barra.ocultarEtiqueta(app)
            barra.soltarMiniaturas(app)
        }
    }

    onTecla: (e) => barra.navegar(app, e)

    // Le dice a Plasma dónde está el icono de cada ventana: al minimizar, la ventana viaja hacia él
    function publicarLugar() {
        if (!abierta || !visible)
            return
        const p = app.mapToGlobal(0, 0)
        barra.modelo.requestPublishDelegateGeometry(barra.modelo.makeModelIndex(index),
                                                    Qt.rect(p.x, p.y, width, height), app)
    }
    Timer { id: publicarLuego; interval: 250; onTriggered: app.publicarLugar() }
    onAbiertaChanged: publicarLuego.restart()
    onXChanged: publicarLuego.restart()
    onVisibleChanged: publicarLuego.restart()
    // Al fijarla (desde Todas las apps o el "+"), aparece en su lugar con un fundido de 200 ms
    Component.onCompleted: { publicarLuego.restart(); aparecer.start() }
    NumberAnimation { id: aparecer; target: app; property: "opacity"; from: 0; to: 1; duration: 200 }

    // Reordenar: se arrastra con el ratón; la app viaja y las demás se corren
    onArrastrando: (x, y) => {
        moviendo = true
        barra.ocultarEtiqueta()
        barra.cerrarMiniaturas()
        const p = app.mapToItem(barra.contenedor, x, y)
        const otra = barra.contenedor.childAt(p.x, p.y)
        if (otra && otra !== app && otra.seccionFijadas === true && otra.fijada === true)
            barra.modelo.move(index, otra.index)
    }
    onSoltada: {
        moviendo = false
        barra.modelo.syncLaunchers()
    }

    PlasmaExtras.Menu {
        id: menu
        visualParent: app

        PlasmaExtras.MenuItem {
            text: "Quitar de la Barra"
            visible: app.fijada
            onClicked: app.barra.quitar(app.model.LauncherUrlWithoutIcon, app.nombre)
        }
        PlasmaExtras.MenuItem {
            text: "Fijar en la Barra"
            visible: !app.fijada
            onClicked: app.barra.fijar(app.model.LauncherUrlWithoutIcon, app.nombre)
        }
        PlasmaExtras.MenuItem {
            text: "Cerrar ventana"
            visible: app.abierta
            onClicked: app.barra.modelo.requestClose(app.barra.modelo.makeModelIndex(app.index))
        }
    }
}
