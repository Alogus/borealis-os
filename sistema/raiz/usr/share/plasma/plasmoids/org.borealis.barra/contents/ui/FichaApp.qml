/*
 * Borealis OS · Una app en la Barra: fijada o abierta sin fijar.
 * Clic, menú (Mover · Quitar de la Barra · Fijar en la Barra · Cerrar ventana),
 * mover con ratón o teclado. docs/fichas/os-barra.md (v2) § 5 y § 6.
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
    nombre: model.display || ""
    nombreLector: nombre + (abierta ? ", abierta" : "") + (fijada ? ", fijada" : ", sin fijar")
    // Las apps muestran siempre su propio icono, tal como viene
    icono: model.decoration
    abierta: model.IsWindow === true
    alFrente: abierta && model.IsActive === true
    fondo: fijada ? 0.09 : 0.06
    arrastrable: fijada

    onClic: {
        barra.ocultarEtiqueta()
        barra.activar(index, model)
    }
    onPedirMenu: (x, y) => {
        barra.ocultarEtiqueta()
        menu.open(x, y)
    }

    // Nombre de la app a los 0,5 s (ratón encima o foco de teclado)
    readonly property bool pideEtiqueta: (ratonEncima || activeFocus) && !moviendo
    onPideEtiquetaChanged: {
        if (pideEtiqueta)
            barra.pedirEtiqueta(app, nombre)
        else
            barra.ocultarEtiqueta(app)
    }

    onTecla: (e) => {
        if (moviendo && e.key === Qt.Key_Escape) {
            moviendo = false
            barra.modelo.syncLaunchers()
            e.accepted = true
            return
        }
        if (moviendo) {
            // "Mover" con teclado: Izquierda/Derecha (Arriba/Abajo en bordes laterales), "Enter" suelta
            const atras = barra.horizontal ? Qt.Key_Left : Qt.Key_Up
            const adelante = barra.horizontal ? Qt.Key_Right : Qt.Key_Down
            const destino = index + (e.key === adelante ? 1 : e.key === atras ? -1 : 0)
            if (destino !== index && destino >= 0 && destino < barra.modelo.count && barra.esFijada(destino))
                barra.modelo.move(index, destino)
            e.accepted = true
            return
        }
        barra.navegar(app, e)
    }

    // "Mover" con ratón: la app viaja; las demás se corren
    onArrastrando: (x, y) => {
        barra.ocultarEtiqueta()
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
            text: "Mover"
            visible: app.fijada
            onClicked: {
                app.moviendo = true
                app.forceActiveFocus(Qt.TabFocusReason)
            }
        }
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
