#!/bin/bash
# Piezas de Plasma para el Centro rápido: red, sonido, energía, brillo, sesión, Bluetooth
Q=/usr/lib64/qt6/qml
for m in org/kde/plasma/networkmanagement org/kde/plasma/private/volume org/kde/plasma/private/batterymonitor \
         org/kde/plasma/private/brightnesscontrolplugin org/kde/plasma/private/sessions org/kde/bluezqt \
         org/kde/plasma/private/systemtray org/kde/plasma/workspace/dbus org/kde/notificationmanager; do
  echo "##### $m"; ls $Q/$m 2>&1 | head -20
  for f in $Q/$m/*.qmltypes; do
    [ -f "$f" ] || continue
    echo "--- $f"
    grep -E '^\s*(name: "|exports:|Property \{ name: "|Method \{ name: "|Signal \{ name: "|Enum \{|values:)' "$f" \
      | sed -E 's/^\s+//; s/Property \{ name: "([^"]+)"; type: "([^"]+)".*/P \1:\2/; s/Method \{ name: "([^"]+)".*/M \1/; s/Signal \{ name: "([^"]+)".*/S \1/' \
      | grep -v '^name: "Q' | head -400
  done
done
echo "##### plasmoides"
ls /usr/share/plasma/plasmoids/ | grep -E "battery|volume|networkmanagement|brightness|bluetooth|systemtray|night"
for a in org.kde.plasma.battery org.kde.plasma.brightness; do
  echo "##### $a"; ls -R /usr/share/plasma/plasmoids/$a/contents/ui 2>&1 | head -30
done
echo "##### batería main.qml"; cat /usr/share/plasma/plasmoids/org.kde.plasma.battery/contents/ui/main.qml
echo "##### batería PowerProfileItem"; cat /usr/share/plasma/plasmoids/org.kde.plasma.battery/contents/ui/PowerProfileItem.qml 2>/dev/null | head -120
echo "##### brillo main"; cat /usr/share/plasma/plasmoids/org.kde.plasma.brightness/contents/ui/main.qml 2>/dev/null | head -250
echo "##### NightLightControl"; grep -rn "NightLight" /usr/share/plasma/plasmoids/org.kde.plasma.brightness/contents/ui/*.qml 2>/dev/null | head -30
echo "##### volumen main"; grep -n "import\|PreferredDevice\|SinkModel\|SourceModel\|muted\|volume\b\|PulseAudio\.\|GlobalConfig\|VolumeFeedback" /usr/share/plasma/plasmoids/org.kde.plasma.volume/contents/ui/main.qml | head -80
echo "##### red main"; grep -rn "import\|PlasmaNM\.\|airplane\|Airplane\|wirelessEnabled\|connectionIcon" /usr/share/plasma/plasmoids/org.kde.plasma.networkmanagement/contents/ui/main.qml | head -60
echo "##### apagar"; ls /usr/share/plasma/plasmoids/ | grep -i "lock\|logout\|session"; grep -rn "SessionManagement\|requestShutdown\|lock()\|suspend" /usr/share/plasma/plasmoids/org.kde.plasma.lock_logout/contents/ui/*.qml 2>/dev/null | head -20
