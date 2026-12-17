/*
 * Borealis OS · Ajustes › Sistema (ficha os-ajustes § Sistema). Por ahora solo BOREALIS ›
 * "Repetir la bienvenida" (ficha os-bienvenida § 8): abre la Bienvenida con 6 · Privacidad, 7 · Fondo,
 * 8 · Tamaño, Conoce y Apoya, y termina en Todo listo. No vuelve a crear la cuenta ni pide la ciudad.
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
            onActivar: sistema.ejecutar("borealis-bienvenida", ["--repetir"])
        }
    }
}
