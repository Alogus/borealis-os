// Borealis OS · disposición del escritorio: fondo Aurora y la Barra (docs/entregas/os-barra.md)

var escritorios = desktopsForActivity(currentActivity());
for (var j = 0; j < escritorios.length; j++) {
    escritorios[j].wallpaperPlugin = "org.kde.image";
    escritorios[j].currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    escritorios[j].writeConfig("Image", "file:///usr/share/wallpapers/Aurora/");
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

// 3. Provisional: reloj de Plasma hasta que llegue Aura (Alfa 0.3). En una línea: "10:42 · mié 11"
var reloj = barra.addWidget("org.kde.plasma.digitalclock");
reloj.currentConfigGroup = ["Appearance"];
reloj.writeConfig("dateDisplayFormat", 1);          // fecha al lado de la hora
reloj.writeConfig("dateFormat", "custom");
reloj.writeConfig("customDateFormat", "ddd d");
reloj.writeConfig("autoFontAndSize", false);
reloj.writeConfig("fontFamily", "Montserrat");
reloj.writeConfig("fontWeight", 600);
reloj.writeConfig("fontSize", 12);

// 4. Provisional: bandeja de Plasma en el lugar del Centro rápido (wifi, sonido, batería)
var bandeja = barra.addWidget("org.kde.plasma.systemtray");
var idBandeja = bandeja.readConfig("SystrayContainmentId");
if (idBandeja) {
    var dentro = desktopById(idBandeja);
    if (dentro) {
        dentro.currentConfigGroup = ["General"];
        dentro.writeConfig("extraItems", ["org.kde.plasma.networkmanagement", "org.kde.plasma.volume",
            "org.kde.plasma.battery", "org.kde.plasma.bluetooth", "org.kde.plasma.brightness",
            "org.kde.plasma.notifications", "org.kde.plasma.devicenotifier"]);
        dentro.writeConfig("knownItems", ["org.kde.plasma.networkmanagement", "org.kde.plasma.volume",
            "org.kde.plasma.battery", "org.kde.plasma.bluetooth", "org.kde.plasma.brightness",
            "org.kde.plasma.notifications", "org.kde.plasma.devicenotifier"]);
        dentro.writeConfig("shownItems", ["org.kde.plasma.networkmanagement", "org.kde.plasma.volume",
            "org.kde.plasma.battery"]);
    }
}
