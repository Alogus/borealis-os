/*
 * Borealis OS · Ajustes › Sistema (ficha os-ajustes § Sistema). Por ahora solo BOREALIS ›
 * "Repetir la bienvenida" (ficha os-bienvenida v3 § 10): abre Conoce Borealis desde el primer paso,
 * con los checks borrados, y la vuelve a fijar en la Barra. No vuelve a la parte 1.
 * Idioma y región, Fecha y hora, Actualizaciones y Acerca de llegan con su ficha.
 */
import QtQuick
import Borealis.Texto
import ".."

Item {
    id: sis
    width: parent ? parent.width : 0
    height: principal.height

    Column {
        id: principal
        width: parent.width

        Seccion { titulo: "Borealis"; tinta: ajustes.peach; separador: false }
        Fila {
            titulo: "Repetir la bienvenida"
            detalle: "Vuelve a ver tu privacidad, tu fondo, el tamaño y el recorrido"
            conFlecha: true
            onActivar: sistema.ejecutar("borealis-conoce", ["--desde-cero"])
        }
    }
}
