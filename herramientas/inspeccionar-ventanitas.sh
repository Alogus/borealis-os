#!/bin/bash
# ¿Quién muestra las ventanitas de avisos de Plasma 6? (para apagarlas sin cerrar los avisos)
echo "== archivos con NotificationPopup =="
grep -rl "NotificationPopup" /usr/share/plasma /usr/lib64/qt6/qml 2>/dev/null | head -20
echo "== plasmoides de avisos =="
ls /usr/share/plasma/plasmoids | grep -i notif
find / -xdev -name "*.so" -path "*plasma*" 2>/dev/null | xargs grep -l "NotificationPopup" 2>/dev/null | head
echo "== plasmashell y el servicio =="
strings /usr/bin/plasmashell | grep -i "notif" | head -20
grep -rn "org.kde.plasma.notifications" /usr/share/plasma/shells /usr/share/plasma/look-and-feel 2>/dev/null | head
echo "== metadata del applet de avisos =="
for f in $(find /usr/share/plasma/plasmoids /usr/lib64/qt6/plugins/plasma -iname "*notifications*" 2>/dev/null); do echo $f; done
echo "== Server: métodos QML =="
f=$(ls /usr/lib64/qt6/qml/org/kde/notificationmanager/*.qmltypes | head -1)
n=$(grep -n 'name: "NotificationManager::Server"' $f | head -1 | cut -d: -f1); sed -n "${n},$((n+120))p" $f | grep -E 'name:' | tr -s ' ' | paste -sd' ' | head -c 2500
echo; echo "== Notifications: métodos =="
n=$(grep -n 'name: "NotificationManager::Notifications"' $f | head -1 | cut -d: -f1); sed -n "${n},$((n+600))p" $f | grep -E 'Method \{' -A1 | grep name: | tr -s ' ' | paste -sd' ' | head -c 2500
