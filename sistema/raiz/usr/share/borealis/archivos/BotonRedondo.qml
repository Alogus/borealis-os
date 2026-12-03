// Botón redondo de 36 de la barra de arriba (prototipo de Archivos: .rb). Aro con el ratón o el teclado.
import QtQuick

Rectangle {
    id: boton
    property string camino: ""
    property bool activo: false            // encendido (p. ej. la vista elegida)
    property string ayuda: ""
    signal pulsado()

    property int lado: 36                   // en la cabecera: 36 (Compacto 32)
    width: lado
    height: lado
    radius: lado / 2
    color: activo ? "#3c3448" : Qt.rgba(1, 1, 1, encima.hovered && enabled ? 0.14 : 0.08)
    opacity: enabled ? 1 : 0.35
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: ayuda

    Icono {
        anchors.centerIn: parent
        camino: boton.camino
        lado: 20
        trazo: 1.8
    }
    Aro {
        visible: boton.enabled && (encima.hovered || boton.activeFocus)
        radio: boton.lado / 2
    }
    HoverHandler { id: encima }
    TapHandler { enabled: boton.enabled; onTapped: boton.pulsado() }
    Keys.onReturnPressed: boton.pulsado()
    Keys.onSpacePressed: boton.pulsado()
}
