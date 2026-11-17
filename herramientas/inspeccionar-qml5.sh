#!/bin/bash
# Busca el módulo QML de layer-shell, el modelo de tareas (descargas) y Mpris en la base.
echo "== layershell =="
find /usr/lib64/qt6/qml -ipath '*layershell*' | head
cat /usr/lib64/qt6/qml/org/kde/layershell/qmldir 2>/dev/null
for f in $(find /usr/lib64/qt6/qml/org/kde/layershell -name '*.qmltypes' 2>/dev/null); do grep -n 'name:\|Property\|Enum' "$f" | head -80; done
echo "== notificationmanager jobs roles =="
grep -o '"Job[A-Za-z]*"\|"[A-Za-z]*Role"' $(find /usr/lib64/qt6/qml/org/kde/notificationmanager -name '*.qmltypes') | sort -u | head -80
echo "== mpris =="
grep -n 'name: "' $(find /usr/lib64/qt6/qml/org/kde/plasma/private/mpris -name '*.qmltypes') | head -60
grep -n 'Property { name' $(find /usr/lib64/qt6/qml/org/kde/plasma/private/mpris -name '*.qmltypes') | head -60
