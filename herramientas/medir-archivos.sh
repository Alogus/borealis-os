#!/usr/bin/env bash
# Borealis OS · mide la velocidad de Archivos (ficha os-archivos-velocidad § 1 y § 6).
# Crea carpetas de prueba (100.000 archivos; 10.000 imágenes) y mide, 3 veces cada una:
#   - Abrir Archivos en frío (hasta el primer cuadro)          meta: menos de 500 ms
#   - Carpeta pintada completa y ya ordenada                   meta: menos de 300 ms
# Uso: bash medir-archivos.sh        (al terminar pregunta si borrar las carpetas de prueba)
# Las metas valen en el equipo real; en la máquina virtual los números salen más altos.
set -euo pipefail

base="${XDG_CACHE_HOME:-$HOME/.cache}/borealis-prueba-archivos"
cien="$base/cien-mil"
fotos="$base/imagenes"

if [ ! -d "$cien" ]; then
    echo "Creando 100.000 archivos de prueba (una sola vez)…"
    mkdir -p "$cien"
    python3 -I - "$cien" <<'PY'
import os, sys, random
d = sys.argv[1]
ext = ["txt", "pdf", "odt", "png", "mp3", "zip", "md", ""]
random.seed(7)
for i in range(100000):
    e = ext[i % len(ext)]
    nombre = f"archivo {random.randint(0, 999999):06d} {i}" + (f".{e}" if e else "")
    open(os.path.join(d, nombre), "wb").close()
for i in range(200):
    os.mkdir(os.path.join(d, f"carpeta {i}"))
PY
fi
if [ ! -d "$fotos" ]; then
    echo "Creando 10.000 imágenes de prueba (una sola vez)…"
    mkdir -p "$fotos"
    python3 -I - "$fotos" <<'PY'
import os, sys, struct, zlib
d = sys.argv[1]
def png(r, g, b, w=64, h=48):
    fila = b"\x00" + bytes([r, g, b]) * w
    datos = zlib.compress(fila * h)
    def trozo(t, x):
        return struct.pack(">I", len(x)) + t + x + struct.pack(">I", zlib.crc32(t + x) & 0xffffffff)
    return (b"\x89PNG\r\n\x1a\n" + trozo(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
            + trozo(b"IDAT", datos) + trozo(b"IEND", b""))
for i in range(10000):
    with open(os.path.join(d, f"foto {i:05d}.png"), "wb") as f:
        f.write(png(i * 7 % 256, i * 13 % 256, i * 29 % 256))
PY
fi

medir() {
    local nombre="$1" carpeta="$2"
    for vez in 1 2 3; do
        local antes salida primer pintada elementos
        antes=$(date +%s%N)
        salida=$(timeout 60 borealis-archivos --medir "$carpeta" 2>/dev/null || true)
        primer=$(sed -n 's/.*"primer_cuadro_ns": \([0-9]*\).*/\1/p' <<<"$salida" | head -1)
        pintada=$(sed -n 's/.*"carpeta_pintada_ms": \([0-9.]*\).*/\1/p' <<<"$salida" | head -1)
        elementos=$(sed -n 's/.*"elementos": \([0-9]*\).*/\1/p' <<<"$salida" | head -1)
        if [ -z "$primer" ] || [ -z "$pintada" ]; then
            echo "  $nombre, vez $vez: no se pudo medir (¿está instalada la versión con Archivos?)"
            continue
        fi
        printf "  %-16s vez %s · abrir en frío: %5d ms · carpeta pintada: %7s ms · %s elementos\n" \
            "$nombre" "$vez" $(( (primer - antes) / 1000000 )) "$pintada" "$elementos"
    done
}

echo
echo "Metas: abrir en frío < 500 ms · carpeta pintada y ordenada < 300 ms (en el equipo real)"
medir "100.000 archivos" "$cien"
medir "10.000 imágenes" "$fotos"
medir "Inicio" "$HOME"
echo
read -r -p "¿Borro las carpetas de prueba? (s/n) " r
if [ "$r" = "s" ]; then
    rm -rf "$base"
    echo "Borradas."
fi
