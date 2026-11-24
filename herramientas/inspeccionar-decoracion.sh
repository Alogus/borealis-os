#!/bin/bash
# Cabeceras de KDecoration3 de la base, para escribir el marco de ventanas de Borealis
dnf5 -y install kdecoration-devel >/dev/null 2>&1
find /usr/include/KDecoration3 -type f | head -40
for f in decoration.h decoratedwindow.h decorationbutton.h decorationbuttongroup.h decorationshadow.h decorationsettings.h decorationdefines.h scalehelpers.h; do
  p=$(find /usr/include/KDecoration3 -iname "$f" | head -1)
  echo "===== $p"; grep -vE '^\s*(\*|/\*\*|//)' "$p" | grep -v '^\s*$'
done
