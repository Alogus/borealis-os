// Emblema sobre un icono (avisos y permisos § 6): avisa antes de entrar. Lo dibuja Archivos porque
// lleva el color de énfasis y depende del tipo de cuenta.
//   candado   · "Pide tu contraseña"   · color base del énfasis, candado en Night
//   prohibido · "Sin acceso"           · #4a4550, prohibido en blanco (el icono va al 45 %)
//   ojo       · "Solo lectura" (discos) · #4a4550, ojo en blanco
// Va abajo a la derecha del icono, desbordando 4 px (5 en los pequeños), con un borde de 2,5 del
// color del fondo. El glifo ocupa el 55 % del círculo.
import QtQuick
import Borealis.Texto
import "iconos.js" as Iconos

Rectangle {
    id: em
    property string tipo: ""                // candado · prohibido · ojo
    property real lado: 20
    property color fondo: "#1d1a20"         // el color de lo que hay detrás (para despegarlo)
    property bool conEtiqueta: true
    readonly property string explicacion: tipo === "candado" ? "Pide tu contraseña para abrirla"
                                        : tipo === "prohibido" ? "Solo quien administra este PC puede abrirla"
                                        : tipo === "ojo" ? "Solo lectura: puedes ver y copiar" : ""
    visible: tipo !== ""
    width: lado
    height: lado
    radius: lado / 2
    color: tipo === "candado" ? Tema.base : "#4a4550"
    border.width: 2.5
    border.color: fondo
    Accessible.role: Accessible.StaticText
    Accessible.name: explicacion
    Icono {
        anchors.centerIn: parent
        lado: em.lado * 0.55 * 24 / 18          // el glifo dibuja en 18 de sus 24
        trazo: Math.max(1.3, em.lado / 12)       // fino y proporcional (en 20: 1,7)
        tinta: em.tipo === "candado" ? "#171519" : "white"
        camino: em.tipo === "candado" ? Iconos.candado : em.tipo === "prohibido" ? Iconos.prohibido : Iconos.ojo
    }
    HoverHandler { id: sobre; enabled: em.conEtiqueta }
    Etiqueta { visible: em.conEtiqueta && sobre.hovered; text: em.explicacion }
}
