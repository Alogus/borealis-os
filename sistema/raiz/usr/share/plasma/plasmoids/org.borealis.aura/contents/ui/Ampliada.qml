/*
 * Borealis OS · Aura ampliada (ficha os-aura § 4).
 * Crece desde la píldora hasta 520 × 604 (520 ms, curva de entrada). Arriba: anclada a la
 * esquina superior izquierda de Aura. En la Barra: hacia arriba, anclada a su esquina
 * inferior derecha, 12 px por encima de la Barra. Detrás, el escritorio entra en Enfoque
 * (la Barra no: queda afuera de la ventana y sigue funcionando).
 */
import QtQuick
import Borealis.Texto
import org.kde.kirigami as Kirigami

Item {
    id: amp

    property var aura
    property rect desde: Qt.rect(64, 28, 384, 52)   // la píldora, en coordenadas de la pantalla
    property bool haciaArriba: false
    property bool abierta: false
    signal cerrada()

    readonly property bool sinMovimiento: aura ? aura.sinMovimiento : false
    readonly property int ancho: 520
    readonly property int alto: 604
    readonly property rect hasta: haciaArriba
        ? Qt.rect(desde.x + desde.width - ancho, desde.y - 9 - 12 - alto, ancho, alto)
        : Qt.rect(desde.x, desde.y, ancho, alto)
    // Cómo era la hora en la píldora (para que crezca desde ahí)
    readonly property int horaTamanoInicial: haciaArriba ? 17 : 22
    readonly property int horaXInicial: haciaArriba ? 14 : 24

    anchors.fill: parent
    focus: true

    function abrir() {
        cerrarDespues.stop()
        abierta = true
        amp.forceActiveFocus()
    }
    function cerrar() {
        if (!abierta)
            return
        abierta = false
        cerrarDespues.restart()
    }
    // Cerrar: las secciones se van (120 ms); a los 90 ms Aura vuelve a la píldora (320 ms)
    Timer {
        id: cerrarDespues
        interval: amp.sinMovimiento ? 160 : 90 + 320
        onTriggered: amp.cerrada()
    }

    Keys.onEscapePressed: cerrar()

    // --- Enfoque: velo rgba(23,21,25,0.6) sobre el escritorio ---------------------------
    // La Barra no entra en Enfoque (decisión de Andrés, 2026-11-17): la ventana ya termina
    // encima de ella; el velo se desvanece en los últimos 32 px para que no quede un corte duro.
    property int zonaBarra: 0
    readonly property color colorVelo: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.6)
    Item {
        anchors.fill: parent
        opacity: amp.abierta ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: amp.abierta ? 380 : 260 } }
        Rectangle {
            id: velo
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: Math.max(0, parent.height - amp.zonaBarra - 32)
            color: amp.colorVelo
        }
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: velo.bottom
            height: 32
            gradient: Gradient {
                GradientStop { position: 0; color: amp.colorVelo }
                GradientStop { position: 1; color: "transparent" }
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: amp.cerrar()      // clic fuera cierra
        }
    }

    // --- El panel que crece desde la píldora -------------------------------------------------
    Rectangle {
        id: panel

        x: amp.desde.x
        y: amp.desde.y
        width: amp.desde.width
        height: amp.desde.height
        radius: 26
        clip: true
        color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, amp.abierta ? 0.9 : 0.55)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.14)
        Behavior on color { ColorAnimation { duration: amp.abierta ? 520 : 320 } }

        states: State {
            name: "abierta"
            when: amp.abierta
            PropertyChanges {
                panel.x: amp.hasta.x
                panel.y: amp.hasta.y
                panel.width: amp.hasta.width
                panel.height: amp.hasta.height
                panel.radius: 28
                hora.x: 24
                hora.y: 22
                hora.tamano: 44
            }
        }
        transitions: [
            Transition {
                to: "abierta"
                NumberAnimation {
                    properties: "x,y,width,height,radius,tamano"
                    duration: amp.sinMovimiento ? 0 : 520
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1]
                }
            },
            Transition {
                from: "abierta"
                SequentialAnimation {
                    PauseAnimation { duration: amp.sinMovimiento ? 0 : 90 }
                    NumberAnimation {
                        properties: "x,y,width,height,radius,tamano"
                        duration: amp.sinMovimiento ? 0 : 320
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: [0.4, 0, 0.2, 1, 1, 1]
                    }
                }
            }
        ]

        // Lo que tenía la píldora (fecha) se desvanece en 160 ms
        Text {
            x: hora.x + hora.width + 24
            anchors.verticalCenter: hora.verticalCenter
            opacity: amp.abierta ? 0 : 1
            Behavior on opacity { NumberAnimation { duration: 160 } }
            text: amp.aura.fecha
            font.family: "Montserrat"
            font.pixelSize: amp.haciaArriba ? 14 : 16
            font.weight: Grosor.contenido
            color: Qt.rgba(1, 1, 1, 0.74)
        }

        // La hora sube y crece de 22 a 44
        Text {
            id: hora
            x: amp.horaXInicial
            y: (amp.desde.height - height) / 2
            property real tamano: amp.horaTamanoInicial
            text: amp.aura.hora
            font.family: "Montserrat"
            font.pixelSize: Math.round(tamano)
            font.weight: Grosor.titulo
            color: "white"
        }

        // --- 1. Cabecera: fecha y "Esc" · Cerrar -------------------------------------
        Seccion {
            id: cabecera
            x: 0
            y: 0
            width: amp.ancho
            height: 80
            mostrar: amp.abierta
            retraso: 160
            sinMovimiento: amp.sinMovimiento

            Text {
                x: hora.x + hora.width + 16
                y: 36
                text: amp.aura.fechaLarga
                font.family: "Montserrat"
                font.pixelSize: 15
                font.weight: Grosor.contenido
                color: Qt.rgba(1, 1, 1, 0.74)
            }
            Pastilla {
                x: amp.ancho - 22 - width
                y: 22
                alto: 34
                atajo: "Esc"
                texto: "Cerrar"
                onClic: amp.cerrar()
            }
        }

        // --- 2. Widgets: Tu día (el clima llega cuando elijas tu ciudad) ---------------
        Seccion {
            x: 22
            y: 88
            width: amp.ancho - 44
            height: 104
            mostrar: amp.abierta
            retraso: 160
            sinMovimiento: amp.sinMovimiento

            Rectangle {
                anchors.fill: parent
                radius: 20
                color: Qt.rgba(1, 1, 1, 0.07)

                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: 22
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    Text {
                        text: "TU DÍA"
                        font.family: "Montserrat"
                        font.pixelSize: 12
                        font.weight: Grosor.titulo
                        font.letterSpacing: 12 * 0.08
                        color: Tema.deSeccion("#b79cfe", Tema.mezcla)
                    }
                    Text {
                        text: "Hoy no tienes nada más en el calendario."
                        font.family: "Montserrat"
                        font.pixelSize: 16
                        font.weight: Grosor.titulo
                        color: "white"
                    }
                }
            }
        }

        // --- 3. EN CURSO: tareas y lo que suena (si no hay nada, no aparece) ------------
        Seccion {
            id: enCurso
            readonly property bool hay: amp.aura.tareasActivas > 0 || amp.aura.hayMusica
            x: 22
            y: 216
            width: amp.ancho - 44
            height: hay ? 22 + 12 + columnaEnCurso.height : 0
            visible: hay
            mostrar: amp.abierta && hay
            retraso: 220
            sinMovimiento: amp.sinMovimiento

            Text {
                id: tituloEnCurso
                text: "EN CURSO"
                font.family: "Montserrat"
                font.pixelSize: 13
                font.weight: Grosor.titulo
                font.letterSpacing: 13 * 0.08
                color: Tema.deSeccion("#e99794", Tema.mezcla)
            }
            Column {
                id: columnaEnCurso
                anchors.top: tituloEnCurso.bottom
                anchors.topMargin: 12
                width: parent.width
                spacing: 12
                // Una fila por tarea (las que ya terminaron no ocupan lugar); con muchas, se desplaza
                ListView {
                    width: parent.width
                    height: Math.max(0, Math.min(contentHeight - 12, 3 * 52 + 2 * 12 + 60))
                    visible: amp.aura.tareasActivas > 0
                    interactive: contentHeight > height
                    clip: true
                    spacing: 0
                    model: amp.aura.modeloTareas
                    delegate: Item {
                        id: envoltura
                        required property var model
                        required property int index
                        width: ListView.view.width
                        height: tarea.visible ? tarea.height + 12 : 0
                        FilaTarea { id: tarea; width: envoltura.width; model: envoltura.model; index: envoltura.index; aura: amp.aura }
                    }
                }
                FilaMusica {
                    width: parent.width
                    visible: amp.aura.hayMusica
                    aura: amp.aura
                }
            }
        }

        // --- 4. AVISOS · <n> y Limpiar ------------------------------------------------
        Seccion {
            id: seccionAvisos
            x: 22
            y: enCurso.hay ? enCurso.y + enCurso.height + 24 : 216
            width: amp.ancho - 44
            height: pieCine.y - 14 - y
            mostrar: amp.abierta
            retraso: 280
            sinMovimiento: amp.sinMovimiento

            Text {
                id: tituloAvisos
                text: "AVISOS · " + amp.aura.modeloAvisos.count
                font.family: "Montserrat"
                font.pixelSize: 13
                font.weight: Grosor.titulo
                font.letterSpacing: 13 * 0.08
                color: Tema.deSeccion("#fe9565", Tema.mezcla)
            }
            Text {
                id: limpiar
                visible: amp.aura.modeloAvisos.count > 0
                anchors.right: parent.right
                anchors.baseline: tituloAvisos.baseline
                text: "Limpiar"
                font.family: "Montserrat"
                font.pixelSize: 13
                font.weight: Grosor.contenido
                color: zonaLimpiar.containsMouse || activeFocus ? "white" : Qt.rgba(1, 1, 1, 0.74)
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: "Limpiar avisos"
                Keys.onReturnPressed: amp.aura.limpiarAvisos()
                MouseArea {
                    id: zonaLimpiar
                    anchors.fill: parent
                    anchors.margins: -8
                    hoverEnabled: true
                    onClicked: amp.aura.limpiarAvisos()
                }
            }

            ListView {
                id: lista
                anchors.top: tituloAvisos.bottom
                anchors.topMargin: 12
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.leftMargin: -10
                anchors.rightMargin: -10
                clip: true
                spacing: 4
                model: amp.aura.modeloAvisos
                delegate: FilaAviso { aura: amp.aura }
                boundsBehavior: Flickable.StopAtBounds
            }
            Text {
                visible: amp.aura.modeloAvisos.count === 0
                anchors.top: tituloAvisos.bottom
                anchors.topMargin: 18
                text: "No tienes avisos nuevos."
                font.family: "Montserrat"
                font.pixelSize: 14
                font.weight: Grosor.contenido
                color: Qt.rgba(1, 1, 1, 0.74)
            }
        }

        // --- 5. Modo Cine: en pantalla completa no interrumpe nada, salvo las alarmas -------
        Seccion {
            id: pieCine
            x: 22
            y: pie.y - 14 - 36 - 14
            width: amp.ancho - 44
            height: 36
            mostrar: amp.abierta
            retraso: 320
            sinMovimiento: amp.sinMovimiento

            Rectangle {
                y: -14
                width: parent.width
                height: 1
                color: Qt.rgba(1, 1, 1, 0.14)
            }
            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10
                Icono {
                    anchors.verticalCenter: parent.verticalCenter
                    tamano: 18
                    relleno: false
                    color: Tema.deSeccion("#b79cfe", Tema.mezcla)
                    camino: "M4 6.5h16v11H4zM4 10h16M4 14h16M8 6.5v11M16 6.5v11"
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: amp.aura.modoCine ? "Modo Cine · solo pasan alarmas" : "Modo Cine"
                    font.family: "Montserrat"
                    font.pixelSize: 14
                    font.weight: Grosor.contenido
                    color: "white"
                }
            }
            Pastilla {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                texto: amp.aura.modoCine ? "Terminar" : "Activar"
                onClic: amp.aura.activarCine(!amp.aura.modoCine)
            }
        }

        // --- 6. Pie: No molestar ----------------------------------------------------------
        Seccion {
            id: pie
            x: 22
            y: amp.alto - 18 - 36
            width: amp.ancho - 44
            height: 36
            mostrar: amp.abierta
            retraso: 340
            sinMovimiento: amp.sinMovimiento

            Rectangle {
                y: -14
                width: parent.width
                height: 1
                color: Qt.rgba(1, 1, 1, 0.14)
            }
            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10
                Luna { anchors.verticalCenter: parent.verticalCenter }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: amp.aura.noMolestar
                          ? "No molestar hasta las " + Qt.formatTime(amp.aura.noMolestarHasta, "H:mm")
                          : "No molestar"
                    font.family: "Montserrat"
                    font.pixelSize: 14
                    font.weight: Grosor.contenido
                    color: "white"
                }
            }
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Pastilla { visible: !amp.aura.noMolestar; texto: "30 min"; onClic: amp.aura.activarNoMolestar(30) }
                Pastilla { visible: !amp.aura.noMolestar; texto: "1 h"; onClic: amp.aura.activarNoMolestar(60) }
                Pastilla { visible: !amp.aura.noMolestar; texto: "Hasta mañana"; onClic: amp.aura.activarNoMolestar(0) }
                Pastilla { visible: amp.aura.noMolestar; texto: "Terminar"; onClic: amp.aura.terminarNoMolestar() }
            }
        }
    }
}
