#!/bin/bash
# Borealis OS · si se arrancó la versión anterior (porque la nueva falló 3 veces), queda como la
# principal: así el próximo arranque no vuelve a probar la que falla.
python3 - <<'PY' && rpm-ostree rollback
import json, subprocess, sys
d = json.loads(subprocess.run(["rpm-ostree", "status", "--json"], capture_output=True, text=True).stdout)
lista = [x for x in d.get("deployments", []) if not x.get("staged")]
sys.exit(0 if lista and not lista[0].get("booted") else 1)
PY
exit 0
