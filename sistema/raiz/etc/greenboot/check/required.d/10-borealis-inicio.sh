#!/bin/bash
# Borealis OS · ¿arrancó bien? Si el Inicio de sesión no llega a funcionar, el arranque falló.
# Prueba (ficha § 3): con el archivo /etc/borealis/probar-falla, la versión principal "falla" a propósito
# y la anterior no; al volver, el archivo se borra solo (10-borealis-quedarse).
if [ -e /etc/borealis/probar-falla ]; then
    if python3 - <<'PY'
import json, subprocess, sys
d = json.loads(subprocess.run(["rpm-ostree", "status", "--json"], capture_output=True, text=True).stdout)
lista = [x for x in d.get("deployments", []) if not x.get("staged")]
sys.exit(0 if lista and lista[0].get("booted") else 1)
PY
    then
        echo "Prueba de falla: la versión principal falla a propósito"
        exit 1
    fi
fi
# Espera hasta 90 s a que el Inicio de sesión esté andando; solo falla si se cayó
for i in $(seq 1 90); do
    systemctl is-active -q plasmalogin.service && exit 0
    systemctl is-failed -q plasmalogin.service && { echo "El Inicio de sesión no arrancó"; exit 1; }
    sleep 1
done
exit 0
