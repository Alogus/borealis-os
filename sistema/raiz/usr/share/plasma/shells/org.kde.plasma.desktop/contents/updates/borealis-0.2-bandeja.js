// Borealis OS · Alfa 0.2: la bandeja de la Barra (provisional, en el lugar del Centro rápido)
// muestra solo wifi, sonido y batería. Corre una vez por persona al iniciar Plasma.
var visibles = ["org.kde.plasma.networkmanagement", "org.kde.plasma.volume", "org.kde.plasma.battery"];
var permitidos = visibles.concat(["org.kde.plasma.bluetooth", "org.kde.plasma.brightness",
    "org.kde.plasma.notifications", "org.kde.plasma.devicenotifier"]);

var lista = panels();
for (var i = 0; i < lista.length; i++) {
    var bandejas = lista[i].widgets("org.kde.plasma.systemtray");
    for (var j = 0; j < bandejas.length; j++) {
        var dentro = desktopById(bandejas[j].readConfig("SystrayContainmentId"));
        if (!dentro)
            continue;
        dentro.currentConfigGroup = ["General"];
        dentro.writeConfig("extraItems", permitidos);
        dentro.writeConfig("knownItems", permitidos);
        dentro.writeConfig("shownItems", visibles);
        dentro.reloadConfig();
    }
}
