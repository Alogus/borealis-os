/*
 * Borealis OS · El icono de una app en su ficha (ficha os-iconos-terceros; misma pieza en la Barra
 * y en Todas las apps).
 * - Apps de terceros: su propio icono, tal como viene, grande y sin caja; recortado su aire
 *   transparente y un 6 % más grande si es casi redondo, para que todas se vean del mismo tamaño.
 *   La caja se queda puesta solo si hace falta: icono oscuro (caja blanco 14 %), icono pequeño
 *   (nunca se agranda más del doble) o sin icono (su inicial sobre un color elegido por su nombre).
 * - Apps de Borealis: siguen con su caja como hoy (hasta el paso de iconos del sistema).
 * El icono se mide una vez por app (/usr/libexec/borealis-medir-icono) y se guarda.
 */
import QtQuick
import QtCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support

Item {
    id: ia

    property string appId: ""                // el id de la app (su .desktop)
    property var icono                       // lo que se dibuja (nombre o icono)
    property string nombre: ""
    property real tamanoFicha: 46            // lado de la ficha
    property real objetivo: 38               // tamaño del icono sin caja
    property real tamanoPropia: 28           // apps de Borealis: el tamaño de hoy, dentro de su caja
    readonly property bool propia: appId.indexOf("org.borealis") === 0

    // Lo que la ficha necesita saber para su fondo
    readonly property bool sinIcono: !propia && !!medida && medida.hay === false
    readonly property bool oscuro: !propia && !!medida && medida.hay === true && medida.brillo < 0.25
    readonly property bool pequeno: !propia && !!medida && medida.hay === true && medida.max < objetivo
    readonly property bool cajaFija: !appId || propia || sinIcono || oscuro || pequeno
    readonly property real alfaCaja: oscuro ? 0.14 : 0.09

    width: tamanoFicha
    height: tamanoFicha

    // --- La medida del icono, guardada por app ---------------------------------------------
    property var medida: null
    // (v2: se vuelve a medir todo con la herramienta corregida)
    readonly property string clave: "v2_" + appId.replace(/[^A-Za-z0-9._-]/g, "_")
    Settings {
        id: memoria
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/borealis-aura.conf"
        category: "Iconos"
    }
    function cargar() {
        medida = null
        if (!appId || propia)
            return
        const v = String(memoria.value(clave, "") || "")
        if (v) {
            try {
                const m = JSON.parse(v)
                medida = m.fallo ? null : m       // si falló una vez, no se vuelve a intentar
                return
            } catch (e) {}
        }
        medir.connectSource("/usr/libexec/borealis-medir-icono '" + appId.replace(/'/g, "") + "'")
    }
    onAppIdChanged: cargar()
    Component.onCompleted: cargar()
    P5Support.DataSource {
        id: medir
        engine: "executable"
        connectedSources: []
        onNewData: (fuente, datos) => {
            disconnectSource(fuente)
            try {
                const m = JSON.parse(String(datos.stdout).trim().split("\n")[0])
                memoria.setValue(ia.clave, JSON.stringify(m))
                ia.medida = m
            } catch (e) {
                memoria.setValue(ia.clave, JSON.stringify({ fallo: true }))
            }
        }
    }

    // --- Tamaño y lugar del dibujo ------------------------------------------------------------
    readonly property real escala: !medida || !medida.hay ? 1
        : Math.min(1.4, 1 / Math.max(medida.w, medida.h, 0.1)) * (medida.redondo ? 1.06 : 1)
    readonly property real tam: propia || !appId ? tamanoPropia
        : !medida ? objetivo
        : pequeno ? Math.min(objetivo, medida.max * 2)
        : Math.min(tamanoFicha - 2, objetivo * escala)
    // Corre el dibujo para que, sin su aire, quede centrado
    readonly property real dx: medida && medida.hay && !pequeno && !propia ? (0.5 - (medida.x + medida.w / 2)) * tam : 0
    readonly property real dy: medida && medida.hay && !pequeno && !propia ? (0.5 - (medida.y + medida.h / 2)) * tam : 0

    Kirigami.Icon {
        visible: !ia.sinIcono
        x: (ia.width - width) / 2 + ia.dx
        y: (ia.height - height) / 2 + ia.dy
        width: Math.round(ia.tam)
        height: width
        source: ia.icono
        fallback: "application-x-executable"
    }

    // Sin icono: su inicial (Montserrat 700, 45 % de la ficha) sobre un color elegido por su nombre
    readonly property var paleta: ["#b79cfe", "#e99794", "#fe9565", "#7db8ff", "#7fe3b0"]
    function colorDe(texto) {
        let h = 0
        for (let i = 0; i < texto.length; i++)
            h = (h * 31 + texto.charCodeAt(i)) % 9973
        return paleta[h % paleta.length]
    }
    Rectangle {
        visible: ia.sinIcono
        anchors.fill: parent
        radius: parent.width * 0.28
        color: ia.colorDe(ia.nombre || ia.appId)
        Text {
            anchors.centerIn: parent
            text: (ia.nombre || "App").charAt(0).toUpperCase()
            font.family: "Montserrat"
            font.weight: Font.Bold
            font.pixelSize: ia.tamanoFicha * 0.45
            color: "white"
        }
    }
}
