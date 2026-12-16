// Borealis OS · disposición del escritorio: fondo Borealis y la Barra (docs/entregas/os-barra.md)

var escritorios = desktopsForActivity(currentActivity());
for (var j = 0; j < escritorios.length; j++) {
    escritorios[j].wallpaperPlugin = "org.kde.image";
    escritorios[j].currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    // Predeterminado provisional: Borealis (os-fondos-pantalla § 6; Cortinas aún no tiene paquete)
    escritorios[j].writeConfig("Image", "file:///usr/share/wallpapers/Borealis/");
    // Aura arriba a la izquierda, en (64, 28). Tecla del logo + N abre Aura ampliada.
    var aura = escritorios[j].addWidget("org.borealis.aura", 64, 28, 600, 60);
    if (j === 0)
        aura.globalShortcut = "Meta+N";
    // Iconos del escritorio (columna a la derecha; la pieza no ocupa lugar propio)
    escritorios[j].addWidget("org.borealis.escritorio", 0, 0, 1, 1);
}

// La Barra: abajo, flotante, 64 de alto, siempre visible
var barra = new Panel;
barra.location = "bottom";
barra.height = 64;
barra.floating = true;
barra.hiding = "none";

// 1. Logo de Borealis → Todas las apps (docs/fichas/os-todas-las-apps.md).
var logo = barra.addWidget("org.borealis.todas");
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
