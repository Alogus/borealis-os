#!/bin/bash
echo "== módulos org.kde.pipewire =="
find /usr/lib64/qt6/qml/org/kde/pipewire -maxdepth 3 | head -30
for f in $(find /usr/lib64/qt6/qml/org/kde/pipewire -name "*.qmltypes" | grep -i monitor); do echo "--- $f"; grep -E 'name:|exports|Enum|values' $f | tr -s ' ' | head -120; done
echo "== executable engine: qmltypes plasma5support =="
grep -E 'name: "|exports' /usr/lib64/qt6/qml/org/kde/plasma/plasma5support/plasma5supportplugin.qmltypes | tr -s ' ' | head -30
