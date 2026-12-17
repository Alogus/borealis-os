#!/usr/bin/bash
# Qué trae Kinoite para el primer arranque (configuración inicial de KDE, inicio de sesión, cuentas)
echo "== paquetes =="
rpm -qa | grep -Ei "plasma-setup|initial-setup|plasma-login|sddm|accountsservice|systemd-homed|kde-inotify" | sort
echo "== plasma-setup =="
rpm -ql plasma-setup 2>/dev/null | grep -v "/locale/\|\.mo$" | head -60
for f in $(rpm -ql plasma-setup 2>/dev/null | grep -E "\.service$|\.conf$|sysusers|tmpfiles|preset|\.desktop$"); do echo "--- $f"; cat "$f"; done
echo "== plasmalogin =="
rpm -ql plasma-login-manager 2>/dev/null | grep -E "etc|lib/systemd|sysusers|tmpfiles|share/plasmalogin|\.conf" | head -40
for f in $(rpm -ql plasma-login-manager 2>/dev/null | grep -E "\.conf$|\.service$" | head -12); do echo "--- $f"; cat "$f"; done
ls -la /etc/plasmalogin* /usr/lib/plasmalogin* 2>/dev/null
echo "== presets =="
grep -rh "plasma-setup\|plasmalogin\|initial" /usr/lib/systemd/system-preset/ 2>/dev/null
ls /usr/lib/systemd/system | grep -Ei "setup|login|initial"
