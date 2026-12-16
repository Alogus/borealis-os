// Barra de desplazamiento de Borealis (la misma de Archivos): delgada (6), blanco 22 % (40 % encima o al arrastrar),
// solo cuando hay más de lo que cabe. Se usa en las listas de Archivos y en el panel de Ajustes.
import QtQuick
import QtQuick.Controls.Basic as C

C.ScrollBar {
    id: barra
    policy: C.ScrollBar.AsNeeded
    width: 12
    padding: 3
    contentItem: Rectangle {
        implicitWidth: 6
        radius: 3
        color: Qt.rgba(1, 1, 1, barra.pressed || barra.hovered ? 0.4 : 0.22)
        opacity: barra.size < 1 ? 1 : 0
    }
    background: Item {}
}
