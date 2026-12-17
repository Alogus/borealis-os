// El degradado de la marca (Lily → Peach 55 % → Melon), de izquierda a derecha
import QtQuick

Gradient {
    orientation: Gradient.Horizontal
    GradientStop { position: 0; color: "#B79CFE" }
    GradientStop { position: 0.55; color: "#E99794" }
    GradientStop { position: 1; color: "#FE9565" }
}
