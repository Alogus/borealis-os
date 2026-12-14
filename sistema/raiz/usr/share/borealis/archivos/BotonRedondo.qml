// Botón redondo de 36 de la barra de arriba (prototipo de Archivos: .rb). Aro con el ratón o el teclado.
import QtQuick

Rectangle {
    id: boton
    property string camino: ""
    property bool activo: false            // encendido (p. ej. la vista elegida)
    property string ayuda: ""
    property bool apagado: false            // se ve apagado pero sigue mostrando su "ayuda" (el porqué)
    signal pulsado()

    property int lado: 36                   // en la cabecera: 36 (Compacto 32)
    width: lado
    height: lado
    radius: lado / 2
    color: activo ? "#3c3448" : Qt.rgba(1, 1, 1, encima.hovered && enabled ? 0.14 : 0.08)
    opacity: enabled && !apagado ? 1 : 0.35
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
        visible: boton.enabled && !boton.apagado && (encima.hovered || boton.activeFocus)
        radio: boton.lado / 2
    }
    HoverHandler { id: encima; cursorShape: Qt.PointingHandCursor }
    TapHandler { enabled: boton.enabled; onTapped: if (!boton.apagado) boton.pulsado() }
    Keys.onReturnPressed: if (!apagado) boton.pulsado()
    Keys.onSpacePressed: if (!apagado) boton.pulsado()
}
