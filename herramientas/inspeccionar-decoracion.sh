#!/bin/bash
# Cabeceras de KDecoration3 de la base, para escribir el marco de ventanas de Borealis
rpm -q kdecoration kwin plasma-breeze qt6-qtbase 2>&1
dnf5 -y install kdecoration-devel >/dev/null 2>&1 || dnf -y install kdecoration-devel >/dev/null 2>&1
rpm -q kdecoration-devel
ls /usr/include/KDecoration3/KDecoration3/ /usr/include/KDecoration3/KDecoration3/private 2>&1
for f in decoration.h decoratedwindow.h decorationbutton.h decorationbuttongroup.h decorationshadow.h decorationsettings.h decorationdefines.h; do
  echo "===== $f"; grep -vE '^\s*(\*|/\*\*|//)' /usr/include/KDecoration3/KDecoration3/$f | grep -v '^\s*$'
done
ls /usr/lib64/qt6/plugins/org.kde.kdecoration3/ 2>&1
ls /usr/lib64/cmake | grep -iE "kdecor|KF6CoreAddons|KF6Config$|Qt6Widgets"
