/*
 * Borealis OS · píldora de controles de la ventana para nuestras apps (os-cabecera-borealis v1.1 § 0).
 * La dibuja el MISMO código que el marco del sistema (sistema/comun/pildora.h) con QPainter a la escala
 * de la pantalla: idéntica y nítida en todas las ventanas. Aquí solo se conecta con la ventana.
 */
import QtQuick
import Borealis.Comun

Pildora {
    id: controles
    required property var ventana
    signal etiquetaEn(string texto, real x, real y)
    signal sinEtiquetaYa()

    maximizada: ventana.visibility === Window.Maximized
    opacity: ventana.active ? 1 : 0.5
    Accessible.role: Accessible.Grouping
    Accessible.name: "Controles de la ventana"

    onMinimizar: ventana.showMinimized()
    onAlternarMaximizar: maximizada ? ventana.showNormal() : ventana.showMaximized()
    onCerrar: ventana.close()
    onEtiqueta: (texto, centroX, abajo) => etiquetaEn(texto, centroX, abajo)
    onSinEtiqueta: sinEtiquetaYa()
}
