// 5 · Protege tu PC (§ 3 › 5). Selector Contraseña · PIN. Contraseña con ojo y "Repítela", barra de
// fuerza (Muy corta · Puede ser más fuerte · Fuerte). PIN de 4 a 8 números. Si el disco está cifrado,
// bajo el pie se dice. Al seguir se crea la cuenta (en el ensayo no se crea nada y la clave no se
// guarda en ningún lado).
import QtQuick
import "trazos.js" as Trazos

Pagina {
    id: paso
    paso: 5
    titulo: "Protege tu PC"
    subtitulo: "Esta clave solo vive en tu PC. Borealis no la envía a ningún lado."
    arriba: 6
    entre: 6
    cabeza: Component { Ilustracion { tipo: "candado" } }
    debajoTexto: sistema.discoCifrado ? "Tu disco ya está cifrado. Esta clave es para entrar a tu sesión." : ""
    property string error: ""

    readonly property var fuerza: {
        const p = uno.texto
        if (!p) return [0, "transparent", ""]
        if (p.length < 8) return [0.25, "#FE9565", "Muy corta"]
        const v = (/[a-z]/.test(p) ? 1 : 0) + (/[A-Z]/.test(p) ? 1 : 0) + (/\d/.test(p) ? 1 : 0) + (/[^\w]/.test(p) ? 1 : 0)
        return v >= 3 && p.length >= 10 ? [1, "#B79CFE", "Fuerte"] : [0.6, "#E99794", "Puede ser más fuerte"]
    }
    function validar() {
        if (bv.modoClave === "clave") {
            if (uno.texto.length < 8) { error = "Usa al menos 8 caracteres."; uno.enfocar(); return false }
            if (uno.texto !== dos.texto) { error = "Las dos no coinciden. Escríbela otra vez."; dos.enfocar(); return false }
        } else if (!/^\d{4,8}$/.test(pin.texto)) {
            error = "El PIN lleva de 4 a 8 números."
            pin.enfocar()
            return false
        }
        // Queda solo en memoria hasta crear la cuenta (pantalla "cuenta", primer arranque)
        bv.clave = bv.modoClave === "clave" ? uno.texto : pin.texto
        return true
    }

    Column {
        anchors.centerIn: parent
        // Contraseña · PIN
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: opciones.width + 8
            height: 44
            radius: 22
            color: Qt.rgba(1, 1, 1, 0.08)
            Row {
                id: opciones
                x: 4
                y: 4
                spacing: 4
                Repeater {
                    model: [["clave", "Contraseña"], ["pin", "PIN"]]
                    Rectangle {
                        id: op
                        required property var modelData
                        readonly property bool elegida: bv.modoClave === modelData[0]
                        width: filaOp.width + 28
                        height: 36
                        radius: 18
                        color: elegida ? "#3c3448" : (zonaOp.containsMouse ? Qt.rgba(1, 1, 1, 0.06) : "transparent")
                        activeFocusOnTab: true
                        Accessible.role: Accessible.RadioButton
                        Accessible.name: modelData[1]
                        Accessible.checked: elegida
                        function elegir() { bv.modoClave = modelData[0]; paso.error = "" }
                        Keys.onSpacePressed: elegir()
                        Keys.onLeftPressed: { bv.modoClave = "clave"; paso.error = "" }
                        Keys.onRightPressed: { bv.modoClave = "pin"; paso.error = "" }
                        Row {
                            id: filaOp
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 5
                            Item {
                                width: 14
                                height: 14
                                anchors.verticalCenter: parent.verticalCenter
                                Linea { visible: op.elegida; trazo: Trazos.check; color: "#B79CFE"; lado: 14; grosor: 2.6 }
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: op.modelData[1]
                                font.family: "Montserrat"
                                font.pixelSize: bv.tam(15)
                                font.weight: bv.pesoBoton
                                color: op.elegida ? "white" : bv.blanco(0.78)
                            }
                        }
                        Aro { visible: op.activeFocus && bv.teclado; radio: 18 }
                        MouseArea {
                            id: zonaOp
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: op.elegir()
                        }
                    }
                }
            }
        }

        // Contraseña
        Column {
            visible: bv.modoClave === "clave"
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 18
            spacing: 12
            width: 440
            Campo {
                id: uno
                width: 440
                clave: true
                conOjo: true
                marcador: "Contraseña"
                onEscrito: paso.error = ""
                onMostrarChanged: dos.mostrar = mostrar
            }
            Campo {
                id: dos
                width: 440
                clave: true
                marcador: "Repítela"
                onEscrito: paso.error = ""
            }
            Row {
                width: 440
                height: 18
                spacing: 12
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 440 - 12 - 150
                    height: 4
                    radius: 2
                    color: Qt.rgba(1, 1, 1, 0.18)
                    Rectangle {
                        height: 4
                        radius: 2
                        width: parent.width * paso.fuerza[0]
                        color: paso.fuerza[1]
                        Behavior on width { NumberAnimation { duration: bv.ms(200) } }
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 150
                    horizontalAlignment: Text.AlignRight
                    text: paso.fuerza[2]
                    font.family: "Montserrat"
                    font.pixelSize: bv.tam(13)
                    font.weight: bv.pesoBoton
                    color: paso.fuerza[1]
                }
            }
        }

        // PIN
        Column {
            visible: bv.modoClave === "pin"
            anchors.horizontalCenter: parent.horizontalCenter
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                topPadding: 22
                bottomPadding: 10
                text: "De 4 a 8 números"
                font.family: "Montserrat"
                font.pixelSize: bv.tam(14)
                font.weight: bv.pesoContenido
                color: bv.blanco(0.65)
            }
            Campo {
                id: pin
                anchors.horizontalCenter: parent.horizontalCenter
                width: 320
                height: 64
                tamano: 28
                alineacion: TextInput.AlignHCenter
                espaciado: 11
                soloNumeros: true
                maximo: 8
                marcador: "••••"
                onEscrito: paso.error = ""
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 8
            height: 28
            text: paso.error
            font.family: "Montserrat"
            font.pixelSize: bv.tam(14)
            font.weight: bv.pesoBoton
            color: "#FE9565"
            Accessible.role: Accessible.AlertMessage
            Accessible.name: text
        }
    }
}
