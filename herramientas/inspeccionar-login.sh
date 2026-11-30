#!/bin/bash
# Qué gestor de inicio de sesión trae la base y dónde van sus temas
rpm -qa | grep -iE "sddm|plasma-login|plasmalogin|greeter|kscreenlocker" | sort
echo "--- display-manager"
ls -l /etc/systemd/system/display-manager.service /usr/lib/systemd/system/*dm*.service /usr/lib/systemd/system/*login*.service 2>&1 | head
echo "--- temas"
ls /usr/share/sddm/themes 2>&1; ls -d /usr/share/plasma-login* /usr/share/plasmalogin* /usr/lib64/qt6/qml/org/kde/plasma/login* 2>&1
for p in $(rpm -qa | grep -iE "sddm|plasma-login|plasmalogin"); do echo "== $p"; rpm -ql $p | grep -vE "locale|\.mo$|/doc/" | head -60; done
echo "--- config"
ls /etc/sddm* /etc/plasmalogin* /usr/lib/sddm 2>&1 | head
cat /etc/sddm.conf 2>/dev/null | head -20
