// Borealis OS · ver la Bienvenida en la VM ANTES de que exista su programa (solo para probar).
// Se abre con el programa de Ajustes en modo prueba, que lee esta carpeta en vez de la de Ajustes:
//   BOREALIS_PRUEBA=/media/sf_BorealisPrueba/vista-bienvenida borealis-prueba ajustes
// "sistema" de aquí reemplaza al del programa de la Bienvenida (fondos, hora de cada ciudad, enlace).
// La hora de las ciudades es aproximada (sin horario de verano).
import QtQuick

Item {
    id: raiz
    QtObject {
        id: sistema
        readonly property string modo: "ensayo"
        readonly property bool ensayo: true
        readonly property string nombreReal: ""
        signal terminado(string id, bool bien)
        function correr(id, programa, argumentos) { terminado(id, true) }
        function guardar(archivo, grupo, clave, valor, avisar) {}
        function leer(archivo, grupo, clave, porDefecto) { return porDefecto }
        function pedirSaludo() {}
        signal redesListas(var redes, bool cable)
        signal redConectada(string nombre, bool bien)
        signal cuentaLista(bool bien, string usuario)
        function buscarRedes() {}
        function conectarRed(nombre, clave) { redConectada(nombre, true) }
        function aplicarRegion(idioma, distribucion, variante, zona) {}
        function crearCuenta(nombre, clave, elegido) { cuentaLista(true, "") }
        function salirDeSesion() { Qt.quit() }
        function elegidoAntes() { return {} }
        function ponerAvatar(ruta) {}
        function rutaAvatar() { return "" }
        function pantallas() { return [{ nombre: "Virtual-1", escala: 1, recomendada: 1 }] }
        readonly property bool discoCifrado: false
        readonly property string capturas: ""
        readonly property var husos: ({
            "America/Bogota": -5, "America/Mexico_City": -6, "America/Monterrey": -6, "America/Guatemala": -6,
            "America/Costa_Rica": -6, "America/Panama": -5, "America/Havana": -5, "America/Santo_Domingo": -4,
            "America/Puerto_Rico": -4, "America/Caracas": -4, "America/Guayaquil": -5, "America/Lima": -5,
            "America/La_Paz": -4, "America/Santiago": -3, "America/Argentina/Buenos_Aires": -3,
            "America/Argentina/Cordoba": -3, "America/Montevideo": -3, "America/Asuncion": -3,
            "Europe/Madrid": 1, "America/Sao_Paulo": -3, "Europe/Lisbon": 0, "America/New_York": -5,
            "America/Los_Angeles": -8, "America/Chicago": -6, "America/Toronto": -5, "Europe/London": 0,
            "Europe/Dublin": 0, "Europe/Paris": 1, "Europe/Berlin": 1, "Europe/Rome": 1, "Europe/Amsterdam": 1,
            "Europe/Warsaw": 1, "Europe/Istanbul": 3, "Europe/Moscow": 3, "Africa/Cairo": 2, "Asia/Kolkata": 5.5,
            "Asia/Shanghai": 8, "Asia/Tokyo": 9, "Asia/Seoul": 9, "Australia/Sydney": 11 })
        function miniatura(carpeta) {
            return "file:///usr/share/wallpapers/" + carpeta + "/contents/screenshot.png"
        }
        function imagen(carpeta) {
            return "file:///usr/share/wallpapers/" + carpeta + "/contents/images/1920x1080." + (carpeta.indexOf("Borealis") === 0 ? "png" : "jpg")
        }
        function horaEn(zona) {
            const d = new Date(Date.now() + (husos[zona] || 0) * 3600000)
            return { hora: d.getUTCHours(), minuto: d.getUTCMinutes() }
        }
        function abrirEnlace(enlace) { Qt.openUrlExternally(enlace) }
    }
    // La ventana de la Bienvenida va suelta (sin pieza madre) y se guarda aquí para que no se pierda
    property var ventana: null
    Component.onCompleted: {
        const c = Qt.createComponent("../bienvenida/main.qml")
        if (c.status !== Component.Ready) {
            console.error("Bienvenida:", c.errorString())
            return
        }
        ventana = c.createObject(null)
        if (!ventana)
            console.error("Bienvenida: no se pudo crear la ventana")
        else
            ventana.showFullScreen()
    }
}
