// Primer arranque, al terminar el paso 5 (parte 3c): sin ventana, sobre el fondo oscurecido como
// Preparando. Pone idioma, teclado y hora del equipo, crea la cuenta y sale de la sesión especial:
// aparece el inicio de sesión con la cuenta nueva y, al entrar, la Bienvenida sigue en el paso 6.
// (Entrar solo, sin el inicio de sesión, queda para la segunda entrega.)
import QtQuick
import "trazos.js" as Trazos

Item {
    id: cuenta
    property string estado: "creando"            // creando · lista · error
    Accessible.role: Accessible.Pane
    Accessible.name: titulo.text

    function crear() {
        estado = "creando"
        bv.aplicarRegion()
        sistema.crearCuenta(bv.nombre.trim(), bv.clave, bv.elegido())
    }
    Component.onCompleted: Qt.callLater(crear)
    Connections {
        target: sistema
        function onCuentaLista(bien, usuario) {
            if (bien) {
                bv.clave = ""
                cuenta.estado = "lista"
                salir.start()
            } else {
                cuenta.estado = "error"
            }
        }
    }
    Timer {
        id: salir
        interval: 2800
        onTriggered: sistema.salirDeSesion()
    }
    function alPrincipal() { if (estado === "error") crear() }

    Column {
        anchors.centerIn: parent
        spacing: 0
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 130
            height: 130
            Isotipo {
                anchors.centerIn: parent
                lado: 130
                modo: "espera"
                visible: cuenta.estado === "creando"
            }
            Rectangle {
                anchors.centerIn: parent
                visible: cuenta.estado === "lista"
                width: 64
                height: 64
                radius: 32
                gradient: Degradado {}
                Linea { anchors.centerIn: parent; trazo: Trazos.check; color: "#171519"; lado: 34; grosor: 3 }
            }
            Linea {
                anchors.centerIn: parent
                visible: cuenta.estado === "error"
                trazo: Trazos.aviso
                color: "#FE9565"
                lado: 56
                grosor: 2.4
            }
        }
        Text {
            id: titulo
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 10
            text: cuenta.estado === "lista" ? "Tu cuenta está lista."
                : cuenta.estado === "error" ? "No pudimos crear tu cuenta."
                : "Creando tu cuenta…"
            font.family: "Gloock"
            font.pixelSize: bv.tam(52)
            color: "white"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 10
            text: cuenta.estado === "lista"
                  ? (bv.modoClave === "pin" ? "Entra con tu PIN para seguir." : "Entra con tu contraseña para seguir.")
                  : cuenta.estado === "error" ? "Inténtalo de nuevo. Si vuelve a pasar, reinicia el equipo."
                  : "Esto toma unos segundos."
            font.family: "Montserrat"
            font.pixelSize: bv.tam(20)
            font.weight: bv.pesoContenido
            color: bv.blanco(0.78)
        }
        Item { width: 1; height: 30; visible: cuenta.estado === "error" }
        Boton {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: cuenta.estado === "error"
            principal: true
            texto: "Intentar de nuevo"
            onActivar: cuenta.crear()
        }
    }
}
