/*
 * Borealis OS · Ajustes › Escritorio y Barra (os-parche-proporciones § 1).
 * Por ahora solo BARRA › "Tamaño" (Normal · Compacto): cambia la Barra y Aura juntas.
 * "Enfocar = ver": al pasar el ratón por una opción, la Barra real se muestra así (sin guardar);
 * al salir vuelve a la guardada. El clic la aplica y la guarda (~/.config/borealisrc [Escritorio] Tamano).
 * Lo hace el comando borealis-barra. Las demás filas de esta tarjeta llegan con su ficha.
 */
import QtQuick
import Borealis.Texto
import ".."

Item {
    id: eb
    width: parent ? parent.width : 0
    height: principal.height

    property string guardado: sistema.leer("borealisrc", "Escritorio", "Tamano", "Normal")
    property string mostrado: guardado          // lo que la Barra muestra ahora
    property string pedido: ""                  // la opción bajo el ratón ("" = ninguna)

    function mostrar(valor, guardar) {
        if (valor === mostrado && !guardar)
            return
        if (valor === mostrado) {
            // Ya se ve así (vista previa): solo se guarda
            sistema.escribir("borealisrc", "Escritorio", "Tamano", valor)
            return
        }
        mostrado = valor
        const args = [valor.toLowerCase()]
        if (!guardar)
            args.push("vista")
        sistema.ejecutar("borealis-barra", args)
    }

    // Un respiro antes de la vista previa: pasar el ratón de largo no cambia la Barra
    Timer {
        id: espera
        interval: 350
        onTriggered: eb.mostrar(eb.pedido !== "" ? eb.pedido : eb.guardado, false)
    }
    // Si se cierra Ajustes (o se cambia de tarjeta) en plena vista previa, vuelve la guardada
    Component.onDestruction: {
        if (mostrado !== guardado)
            sistema.ejecutar("borealis-barra", [guardado.toLowerCase(), "vista"])
    }

    Column {
        id: principal
        width: parent.width

        Seccion { titulo: "Barra"; tinta: Tema.deSeccion(ajustes.melon, Tema.mezcla); separador: false }
        FilaSelector {
            titulo: "Tamaño"
            detalle: "Cambia la Barra y Aura juntas"
            opciones: [{ valor: "Normal", texto: "Normal" }, { valor: "Compacto", texto: "Compacto" }]
            actual: eb.guardado
            onAsomar: (v) => { eb.pedido = v; espera.restart() }
            onElegir: (v) => {
                espera.stop()
                eb.guardado = v
                eb.mostrar(v, true)
            }
        }
    }
}
