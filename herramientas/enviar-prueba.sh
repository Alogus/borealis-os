#!/usr/bin/env bash
# Borealis OS · copia la interfaz de nuestras apps a la carpeta compartida con la máquina virtual
# (C:\Users\andre\BorealisPrueba). En la VM: borealis-prueba archivos | ajustes | bienvenida | conoce
set -euo pipefail
raiz="$(cd "$(dirname "$0")/.." && pwd)/sistema/raiz/usr/share/borealis"
destino="${1:-/mnt/c/Users/andre/BorealisPrueba}"
mkdir -p "$destino"
for pieza in archivos ajustes bienvenida conoce comun; do
    rm -rf "${destino:?}/$pieza"
    cp -r "$raiz/$pieza" "$destino/$pieza"
done
# La Bienvenida también se puede ver sin su programa (con el de Ajustes): carpeta vista-bienvenida
vista="$destino/vista-bienvenida"
rm -rf "${vista:?}"
mkdir -p "$vista"
cp -r "$(dirname "$0")/vista-bienvenida/ajustes" "$vista/ajustes"
cp -r "$raiz/bienvenida" "$vista/bienvenida"
echo "Listo: $destino ($(date +%H:%M))"
