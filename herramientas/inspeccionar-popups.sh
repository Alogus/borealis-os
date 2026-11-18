#!/bin/bash
# ¿Dónde se cargan las ventanitas de avisos de Plasma 6 cuando no hay widget de avisos?
echo "== versión plasma-workspace =="
rpm -q plasma-workspace libnotificationmanager 2>/dev/null
echo "== binarios que nombran org.kde.plasma.notifications =="
for d in /usr/bin /usr/lib64 /usr/lib64/qt6/plugins /usr/libexec; do
  grep -rlas "org.kde.plasma.notifications" $d 2>/dev/null | grep -v "\.qm$" | head -20
done
echo "== binarios que nombran NotificationPopup =="
for d in /usr/bin /usr/lib64 /usr/lib64/qt6/plugins /usr/lib64/qt6/qml; do
  grep -rlas "NotificationPopup" $d 2>/dev/null | head -20
done
echo "== textos de plasmashell sobre notifications =="
strings -n 8 /usr/bin/plasmashell | grep -i "notifications" | head -30
echo "== textos de libnotificationmanager (claves de ajustes) =="
f=$(ls /usr/lib64/libPlasmaNotificationManager* /usr/lib64/libnotificationmanager* 2>/dev/null | head -1); echo $f
strings -n 6 $f | grep -iE "popup|ShowPopups|Inhibit|plasmanotifyrc|DoNotDisturb" | sort -u | head -60
echo "== kcfg de avisos =="
find / -xdev -name "*.kcfg" 2>/dev/null | xargs grep -l -i "popup" 2>/dev/null | head
for f in $(find / -xdev -name "*.kcfg" 2>/dev/null | xargs grep -l -i "ShowPopups\|PopupPosition" 2>/dev/null | head -3); do echo "--- $f"; cat $f | head -150; done
