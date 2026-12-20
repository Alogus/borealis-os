// El degradado de la marca (Lily → Peach 55 % → Melon), de izquierda a derecha. La Bienvenida siempre va
// en Borealis; Conoce Borealis pone los colores de la mezcla elegida (bv.mezclaUno/Medio/Dos).
import QtQuick

Gradient {
    orientation: Gradient.Horizontal
    GradientStop { position: 0; color: bv.mezclaUno || "#B79CFE" }
    GradientStop { position: 0.55; color: bv.mezclaMedio || "#E99794" }
    GradientStop { position: 1; color: bv.mezclaDos || "#FE9565" }
}
