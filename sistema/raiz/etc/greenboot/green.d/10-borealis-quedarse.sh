#!/bin/bash
# Borealis OS · si se arrancó la versión anterior (porque la nueva falló 3 veces), queda como la
# principal (así el próximo arranque no vuelve a probar la que falla) y Aura lo cuenta al entrar.
if python3 - <<'PY'
import json, subprocess, sys
d = json.loads(subprocess.run(["rpm-ostree", "status", "--json"], capture_output=True, text=True).stdout)
lista = [x for x in d.get("deployments", []) if not x.get("staged")]
sys.exit(0 if lista and not lista[0].get("booted") else 1)
PY
then
    rpm-ostree rollback
    mkdir -p /var/lib/borealis
    date +%s > /var/lib/borealis/volvio
    chmod 644 /var/lib/borealis/volvio
    rm -f /etc/borealis/probar-falla
fi
exit 0
