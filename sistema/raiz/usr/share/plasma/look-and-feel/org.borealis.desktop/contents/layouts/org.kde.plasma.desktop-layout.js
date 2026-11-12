// Borealis OS · Alfa 0.1: el panel de siempre de Plasma (la Barra propia llega en la 0.2) con el fondo Aurora.
loadTemplate("org.kde.plasma.desktop.defaultPanel")

var escritorios = desktopsForActivity(currentActivity());
for (var j = 0; j < escritorios.length; j++) {
    escritorios[j].wallpaperPlugin = "org.kde.image";
    escritorios[j].currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    escritorios[j].writeConfig("Image", "file:///usr/share/wallpapers/Aurora/");
}
