/*
 * Borealis OS · Ajustes › Accesibilidad (os-parche-grosor-texto § 2).
 * TEXTO: "Grosor del texto" (Ligero · Regular · Negrita). Se aplica al instante en todo el sistema:
 * lo guarda Borealis.Texto (~/.config/borealis-textorc) y cada pieza cambia sola.
 * Las demás secciones de Accesibilidad llegan con su ficha.
 */
import QtQuick
import Borealis.Texto
import ".."

Item {
    id: acc
    width: parent ? parent.width : 0
    height: principal.height

    Column {
        id: principal
        width: parent.width

        Seccion { titulo: "Texto"; tinta: ajustes.lily; separador: false }
        FilaSelector {
            titulo: "Grosor del texto"
            opciones: [{ valor: "ligero", texto: "Ligero" }, { valor: "regular", texto: "Regular" }, { valor: "negrita", texto: "Negrita" }]
            actual: Grosor.nivel
            onElegir: (v) => Grosor.nivel = v
        }
    }
}
