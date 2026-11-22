// Borealis OS · disposición del escritorio: fondo Aurora y la Barra (docs/entregas/os-barra.md)

var escritorios = desktopsForActivity(currentActivity());
for (var j = 0; j < escritorios.length; j++) {
    escritorios[j].wallpaperPlugin = "org.kde.image";
    escritorios[j].currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    escritorios[j].writeConfig("Image", "file:///usr/share/wallpapers/Aurora/");
    // Aura arriba a la izquierda, en (64, 28). Tecla del logo + N abre Aura ampliada.
    var aura = escritorios[j].addWidget("org.borealis.aura", 64, 28, 600, 60);
    if (j === 0)
        aura.globalShortcut = "Meta+N";
}

// La Barra: abajo, flotante, 64 de alto, siempre visible
var barra = new Panel;
barra.location = "bottom";
barra.height = 64;
barra.floating = true;
barra.hiding = "none";

// 1. Logo de Borealis. Provisional hasta la Alfa 0.4: abre el panel de apps de Plasma.
var logo = barra.addWidget("org.kde.plasma.kickerdash");
logo.currentConfigGroup = ["General"];
logo.writeConfig("icon", "borealis-logo");
// La tecla del logo abre Todas las apps: Plasma la manda al lanzador que tenga atajo propio
logo.globalShortcut = "Alt+F1";

// 2. Apps fijadas, "+" y apps abiertas. Tecla del logo + "T" pone el foco aquí.
var apps = barra.addWidget("org.borealis.barra");
apps.globalShortcut = "Meta+T";

// 3. Aura en la Barra: aparece con hora y fecha cuando una ventana tapa la Aura de arriba
barra.addWidget("org.borealis.aura");

// 4. Centro rápido: Wi‑Fi, sonido y batería; clic → el panel (docs/fichas/os-centro-rapido.md).
//    Sin la campana de Plasma: los avisos los recibe y los muestra Aura.
barra.addWidget("org.borealis.centro");
