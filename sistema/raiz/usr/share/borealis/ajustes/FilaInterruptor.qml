// Fila con interruptor: clic, "Enter" o "Espacio" lo cambian; se guarda al instante
import QtQuick

Fila {
    id: fi
    property bool encendido: false
    signal cambiar(bool si)
    onActivar: cambiar(!encendido)
    Accessible.name: titulo + ", " + (encendido ? "encendido" : "apagado") + ", interruptor"
    Interruptor { encendido: fi.encendido; anchors.verticalCenter: parent.verticalCenter }
}
