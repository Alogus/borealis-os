#!/bin/bash
# Borealis OS · ¿arrancó bien? Si el Inicio de sesión no llega a funcionar, el arranque falló.
# Prueba (ficha § 3): la versión que tenga la instrucción de arranque "borealis.probar-falla"
# falla a propósito; la anterior no la tiene, así que al volver a ella todo sale bien.
if grep -qw "borealis.probar-falla" /proc/cmdline; then
    echo "Prueba de falla: esta versión falla a propósito"
    exit 1
fi
# Espera hasta 90 s a que el Inicio de sesión esté andando; solo falla si se cayó
for i in $(seq 1 90); do
    systemctl is-active -q plasmalogin.service && exit 0
    systemctl is-failed -q plasmalogin.service && { echo "El Inicio de sesión no arrancó"; exit 1; }
    sleep 1
done
exit 0
