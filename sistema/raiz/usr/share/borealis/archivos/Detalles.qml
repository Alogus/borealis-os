/*
 * Panel de Detalles (ficha § 1; prototipo #det): 230 a la derecha, fuera del panel de archivos.
 * Relleno 18 16, separación 10. Vista previa de 120 (radio 14, blanco 6 %); nombre 15/700; datos en
 * 13 (título al 55 %, valor 600 a la derecha). Con varios elegidos: "<n> elementos elegidos" + acción.
 * Sin nada elegido: la carpeta abierta y "Elige un archivo para ver sus detalles."
 */
import QtQuick
import Borealis.Texto
import QtQuick.Effects
import org.kde.kirigami as Kirigami
import "formato.js" as Formato

Item {
    id: detalles
    property var datos: null           // info() del elemento (uno solo elegido)
    property int cuantos: 0
    property bool enPapelera: false
    property string carpetaNombre: ""
    property string estaEn: ""
    property color acento: "#b79cfe"
    signal abrir()
    signal restaurar()
    signal aPapelera()

    // "Contiene": se cuenta una vez por carpeta elegida (no cada vez que llegan datos)
    readonly property string rutaCarpeta: datos && datos.carpeta ? datos.ruta : ""
    property int contiene: 0
    onRutaCarpetaChanged: contiene = rutaCarpeta ? acciones.contar(rutaCarpeta) : 0

    Flickable {
        anchors.fill: parent
        contentHeight: columna.height + 36
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Column {
            id: columna
            x: 16
            y: 18
            width: parent.width - 32
            spacing: 10

            Rectangle {
                id: vista
                width: parent.width
                height: 120
                radius: 14
                color: Qt.rgba(1, 1, 1, 0.06)
                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: 64
                    height: 64
                    visible: !foto.visible
                    source: detalles.cuantos > 1 ? "folder-documents"
                          : detalles.datos ? detalles.datos.icono : "folder"
                    fallback: detalles.datos ? detalles.datos.iconoRespaldo : "folder"
                }
                Image {
                    id: foto
                    anchors.fill: parent
                    visible: detalles.cuantos === 1 && !!detalles.datos && detalles.datos.miniatura && status === Image.Ready
                    source: detalles.cuantos === 1 && detalles.datos && detalles.datos.miniatura
                            ? "image://miniatura/" + encodeURIComponent(detalles.datos.ruta) : ""
                    sourceSize: Qt.size(460, 240)
                    asynchronous: true
                    fillMode: Image.PreserveAspectCrop
                    layer.enabled: visible
                    layer.effect: MultiEffect { maskEnabled: true; maskSource: mascara }
                }
                Rectangle { id: mascara; anchors.fill: parent; radius: 14; visible: false; layer.enabled: true }
            }

            Text {
                width: parent.width
                wrapMode: Text.Wrap
                font.family: "Montserrat"
                font.pixelSize: 15
                font.weight: Grosor.titulo
                color: "white"
                text: detalles.cuantos > 1 ? Formato.numero(detalles.cuantos) + " elementos elegidos"
                    : detalles.datos ? detalles.datos.nombre : detalles.carpetaNombre
            }
            Text {
                visible: detalles.cuantos === 0
                width: parent.width
                wrapMode: Text.Wrap
                font.family: "Montserrat"
                font.weight: Grosor.contenido
                font.pixelSize: 13
                color: Qt.rgba(1, 1, 1, 0.6)
                text: "Elige un archivo para ver sus detalles."
            }

            // Datos (uno solo elegido)
            Repeater {
                model: {
                    const d = detalles.datos
                    if (detalles.cuantos !== 1 || !d)
                        return []
                    const l = [["Tipo", d.tipo]]
                    if (!d.carpeta && d.tamano >= 0 && d.tieneDetalles)
                        l.push(["Tamaño", Formato.tamano(d.tamano)])
                    if (d.carpeta)
                        l.push(["Contiene", detalles.contiene === 0 ? "Nada" : detalles.contiene >= 100000 ? "Más de 100.000" : Formato.numero(detalles.contiene)])
                    if (d.tieneDetalles)
                        l.push(["Cambiado", Formato.fecha(d.cambiado)])
                    l.push(["Está en", detalles.estaEn])
                    return l
                }
                delegate: Item {
                    required property var modelData
                    width: columna.width
                    height: Math.max(titulo.implicitHeight, valor.implicitHeight)
                    Text {
                        id: titulo
                        text: parent.modelData[0]
                        font.family: "Montserrat"
                        font.weight: Grosor.contenido
                        font.pixelSize: 13
                        color: Qt.rgba(1, 1, 1, 0.55)
                    }
                    Text {
                        id: valor
                        anchors.right: parent.right
                        width: parent.width - titulo.implicitWidth - 10
                        horizontalAlignment: Text.AlignRight
                        wrapMode: Text.Wrap
                        text: parent.modelData[1]
                        font.family: "Montserrat"
                        font.pixelSize: 13
                        font.weight: Grosor.contenido
                        color: "white"
                    }
                }
            }

            Item { width: 1; height: 2 }
            Boton {
                visible: detalles.cuantos >= 1
                texto: detalles.enPapelera ? "Restaurar"
                     : detalles.cuantos > 1 ? "Mover a la Papelera" : "Abrir"
                estilo: detalles.enPapelera ? "p" : detalles.cuantos > 1 ? "w" : ""
                onPulsado: detalles.enPapelera ? detalles.restaurar() : detalles.cuantos > 1 ? detalles.aPapelera() : detalles.abrir()
            }
        }
    }
}
