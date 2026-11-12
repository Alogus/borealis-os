/*
 * Borealis OS · Una app en la Barra: fijada o abierta sin fijar.
 * Clic, menú (Mover · Dejar de fijar · Fijar · Cerrar ventana), mover con ratón o teclado.
 * docs/entregas/os-barra.md § 5.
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
    nombre: model.display || ""
    nombreLector: nombre + (abierta ? ", abierta" : "") + (fijada ? ", fijada" : ", sin fijar")
    iconoDeTrazo: barra.iconoPropio(model.AppId) !== ""
    icono: iconoDeTrazo ? barra.iconoPropio(model.AppId) : model.decoration
    abierta: model.IsWindow === true
    fondo: fijada ? 0.09 : 0.06
    teclado: barra.usandoTeclado
    arrastrable: fijada

    onClic: barra.activar(index, model)
    onPedirMenu: (x, y) => menu.open(x, y)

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
                app.barra.usandoTeclado = true
                app.forceActiveFocus(Qt.TabFocusReason)
            }
        }
        PlasmaExtras.MenuItem {
            text: "Dejar de fijar"
            visible: app.fijada
            onClicked: app.barra.modelo.requestRemoveLauncher(app.model.LauncherUrlWithoutIcon)
        }
        PlasmaExtras.MenuItem {
            text: app.barra.lleno ? "Ya no quedan lugares libres" : "Fijar"
            visible: !app.fijada
            enabled: !app.barra.lleno
            onClicked: app.barra.modelo.requestAddLauncher(app.model.LauncherUrlWithoutIcon)
        }
        PlasmaExtras.MenuItem {
            text: "Cerrar ventana"
            visible: app.abierta
            onClicked: app.barra.modelo.requestClose(app.barra.modelo.makeModelIndex(app.index))
        }
    }
}
