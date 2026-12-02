#!/bin/bash
# Arranque: greenboot, GRUB (bootupd), plymouth al apagar
echo "== greenboot en los repos"; dnf5 -q info greenboot greenboot-default-health-checks 2>&1 | grep -E "^Name|^Version|^Summary|^Nombre|^Versión" 
dnf5 -q repoquery -l greenboot 2>/dev/null | head -60
echo "== bootupd y GRUB estático"; ls /usr/lib/bootupd/ 2>/dev/null; ls /usr/lib/bootupd/grub2-static/ 2>/dev/null; ls /usr/lib/bootupd/grub2-static/configs.d 2>/dev/null
for f in /usr/lib/bootupd/grub2-static/grub-static-pre.cfg /usr/lib/bootupd/grub2-static/configs.d/*; do echo "--- $f"; cat "$f" 2>/dev/null | head -80; done
echo "== plymouth servicios"; ls /usr/lib/systemd/system/ | grep -i plymouth
echo "== grub2 hidden menu"; ls /usr/lib/systemd/user/ /usr/lib/systemd/system | grep -i "grub-boot\|boot-success"
rpm -q grub2-tools-minimal grub2-common bootupd rpm-ostree plymouth 2>&1
echo "== rpm-ostree kargs.d"; rpm-ostree --version | head -5
