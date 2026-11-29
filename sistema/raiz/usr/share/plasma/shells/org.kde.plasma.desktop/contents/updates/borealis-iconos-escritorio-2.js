// Borealis OS · Iconos del escritorio (docs/fichas/os-ventanas.md § 6): se agregan al escritorio
// de cada pantalla en equipos ya instalados. Corre una vez por persona.
// (2.ª versión: la primera buscaba los escritorios con desktops(), que al arrancar Plasma aún
// puede venir vacío; ahora se buscan por la actividad, igual que al instalar.)
var escritorios = desktopsForActivity(currentActivity());
if (escritorios.length === 0)
    escritorios = desktops();
for (var i = 0; i < escritorios.length; i++) {
    var piezas = escritorios[i].widgets();
    var yaTiene = false;
    for (var j = 0; j < piezas.length; j++) {
        if (piezas[j].type === "org.borealis.escritorio")
            yaTiene = true;
    }
    if (!yaTiene)
        escritorios[i].addWidget("org.borealis.escritorio", 0, 0, 1, 1);
}
