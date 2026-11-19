    // Borealis OS: la Barra es una pastilla exacta a cualquier escala. Con el estilo de
    // Borealis el fondo de Plasma queda transparente (solo marca la forma del desenfoque)
    // y esta pastilla lo dibuja: rgba(23,21,25,0.72) y borde de 1 px blanco 14 %.
    Rectangle {
        id: borealisPastilla
        // (lee los márgenes y el prefijo para volver a preguntar cuando cambia el estilo)
        readonly property bool estiloBorealis: floatingPanelSvg.fixedMargins.top >= 0
                                               && floatingPanelSvg.usedPrefix.length >= 0
                                               && floatingPanelSvg.hasElementPrefix("borealis")
        visible: estiloBorealis && root.containment?.plasmoid?.backgroundHints !== PlasmaCore.Types.NoBackground
        anchors.fill: floatingTranslucentItem
        radius: Math.min(width, height) / 2
        color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.72 + 0.28 * root.panelOpacity)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.14)
    }

