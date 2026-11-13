#!/usr/bin/env bash
set -u
s() { echo; echo "===== $*"; }
Q=/usr/lib64/qt6/qml
s "módulos org/kde"; ls $Q/org/kde
s "layershell"; ls $Q/org/kde/layershell 2>&1; cat $Q/org/kde/layershell/qmldir 2>&1
s "Dialog (PlasmaCore) propiedades"; f=$(ls $Q/org/kde/plasma/core/*.qmltypes 2>/dev/null | head -1); echo $f
grep -n -A60 'name: "PlasmaQuick::Dialog"' $f | grep -E 'Property|name:|Enum|values' | head -80
s "PopupPlasmaWindow / PlasmaWindow"; grep -n 'name: "PlasmaQuick::\(Popup\)\?PlasmaWindow"' -A40 $f | grep -E 'Property|name:' | head -40
s "notificationmanager qmldir y Server"; cat $Q/org/kde/notificationmanager/qmldir; f2=$(ls $Q/org/kde/notificationmanager/*.qmltypes | head -1); grep -n -B2 -A30 'name: "NotificationManager::Server"' $f2 | grep -E 'Property|Method|name:|singleton|exports' | head -40
s "Notifications métodos"; grep -n -A200 'name: "NotificationManager::Notifications"' $f2 | grep -E 'Method \{|name:|Property' | head -120
s "notifications applet Globals"; ls /usr/share/plasma/plasmoids/ 2>/dev/null; find / -xdev -path '*notifications*' -name '*.qml' 2>/dev/null | head
s "fin"
