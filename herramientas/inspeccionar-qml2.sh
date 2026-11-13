#!/usr/bin/env bash
set -u
s() { echo; echo "===== $*"; }
Q=/usr/lib64/qt6/qml
f=$Q/org/kde/plasma/core/corebindingsplugin.qmltypes
s "Dialog completo"; sed -n '1169,1420p' $f | grep -E 'name:|values|isReadonly|type:' | tr -s ' ' | paste -sd' ' | sed 's/name:/\nname:/g' | head -90
f2=$(ls $Q/org/kde/notificationmanager/*.qmltypes | head -1)
s "Server completo"; sed -n '849,960p' $f2 | grep -E 'name:|Method|Signal' | tr -s ' ' | head -60
s "Notifications roles"; sed -n '352,406p' $f2 | tr -s ' ' | paste -sd' ' | head -c 3000
s "Notifications métodos"; sed -n '345,800p' $f2 | grep -E 'Method \{|Signal \{|name:' | tr -s ' ' | paste -sd' ' | sed 's/Method {/\nMethod/g; s/Signal {/\nSignal/g' | grep -E '^(Method|Signal)' | head -60
s "Settings propiedades"; grep -n 'name: "NotificationManager::Settings"' $f2; n=$(grep -n 'name: "NotificationManager::Settings"' $f2 | cut -d: -f1); sed -n "${n},$((n+400))p" $f2 | grep -E 'Property \{' -A1 | grep name: | tr -s ' ' | head -60
s "fin"
