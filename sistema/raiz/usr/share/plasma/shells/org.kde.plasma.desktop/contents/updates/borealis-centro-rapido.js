// Borealis OS · Centro rápido (docs/fichas/os-centro-rapido.md): en la Barra, la pieza propia
// reemplaza la red, el volumen y la batería provisionales de Plasma. Corre una vez por persona.
var paneles = panels();
for (var i = 0; i < paneles.length; i++) {
    var piezas = paneles[i].widgets();
    var esLaBarra = false;
    var yaTiene = false;
    for (var j = 0; j < piezas.length; j++) {
        if (piezas[j].type === "org.borealis.barra")
            esLaBarra = true;
        if (piezas[j].type === "org.borealis.centro")
            yaTiene = true;
    }
    if (!esLaBarra)
        continue;
    for (var k = 0; k < piezas.length; k++) {
        var t = piezas[k].type;
        if (t === "org.kde.plasma.networkmanagement" || t === "org.kde.plasma.volume" || t === "org.kde.plasma.battery")
            piezas[k].remove();
    }
    if (!yaTiene)
        paneles[i].addWidget("org.borealis.centro");
}
