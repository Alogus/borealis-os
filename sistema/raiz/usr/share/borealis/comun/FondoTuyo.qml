/*
 * Borealis OS · Tu fondo, en todas partes: el que elegiste en Ajustes › Apariencia (o tu imagen),
 * para la pantalla de carga al entrar, la de bloqueo y la de cerrar sesión o apagar.
 * Lo lee de ~/.config/borealisrc [Apariencia] Fondo: el nombre de un paquete de fondos
 * (/usr/share/wallpapers/<nombre>) o la ruta completa de una imagen tuya.
 * Si no encuentra la imagen, usa el predeterminado (Borealis). Nunca queda en negro.
 * Uso: import "file:///usr/share/borealis/comun"  →  FondoTuyo { anchors.fill: parent }
 */
import QtQuick
import QtCore

Image {
    id: fondo
    property string predeterminado: "Borealis"
    fillMode: Image.PreserveAspectCrop
    asynchronous: true

    Settings {
        id: borealisrc
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/borealisrc"
        category: "Apariencia"
    }

    // Lo guardado (una ruta con comas llega partida en pedazos: se vuelve a unir). Se vuelve a leer
    // cada vez que se muestra: Plasma deja viva la pantalla de apagar y el fondo pudo cambiar.
    property string guardado: predeterminado
    function leer() {
        borealisrc.sync()
        let v = borealisrc.value("Fondo", "")
        if (Array.isArray(v))
            v = v.join(",")
        v = String(v || "").trim()
        guardado = v === "" ? predeterminado : v
    }
    Component.onCompleted: leer()
    onVisibleChanged: if (visible) leer()
    readonly property string tamano: width > 2600 ? "3840x2160" : width > 1920 ? "2560x1440" : "1920x1080"

    // Intentos, en orden: lo guardado (jpg y luego png si es un paquete) y después el predeterminado
    readonly property var intentos: {
        const l = []
        const paquete = n => ["file:///usr/share/wallpapers/" + n + "/contents/images/" + tamano + ".jpg",
                              "file:///usr/share/wallpapers/" + n + "/contents/images/" + tamano + ".png"]
        if (guardado.charAt(0) === "/")
            l.push("file://" + encodeURI(guardado))
        else if (guardado.indexOf("file://") === 0)
            l.push(guardado)
        else if (guardado.indexOf("/") < 0)
            l.push(...paquete(guardado))
        l.push(...paquete(predeterminado))
        return l
    }
    property int intento: 0
    onIntentosChanged: intento = 0
    source: intento < intentos.length ? intentos[intento] : ""
    onStatusChanged: if (status === Image.Error && intento < intentos.length - 1) intento++
}
