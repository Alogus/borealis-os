#!/bin/bash
# Borealis OS · ¿arrancó bien? Si el Inicio de sesión no llega a funcionar, el arranque falló.
# Prueba (ficha § 3): con el archivo /etc/borealis/probar-falla, la versión más nueva "falla" a propósito;
# la anterior no (así se puede ver la vuelta a la anterior en la máquina virtual).
if [ -e /etc/borealis/probar-falla ]; then
    if python3 - <<'PY'
import json, subprocess, sys
d = json.loads(subprocess.run(["rpm-ostree", "status", "--json"], capture_output=True, text=True).stdout)
lista = [x for x in d.get("deployments", []) if not x.get("staged")]
arrancada = next((x for x in lista if x.get("booted")), None)
sys.exit(0 if arrancada and arrancada.get("timestamp", 0) >= max(x.get("timestamp", 0) for x in lista) else 1)
PY
    then
        echo "Prueba de falla: la versión más nueva falla a propósito"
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
