#!/bin/bash
# ¿Qué trae Plasma para saber qué app usa cámara, micrófono o pantalla compartida?
echo "== applets de cámara / privacidad =="
ls /usr/share/plasma/plasmoids /usr/lib64/qt6/plugins/plasma/applets 2>/dev/null | grep -iE "camera|privacy|mic|screencast|volume"
echo "== módulos QML con camera / pipewire / screencast =="
find /usr/lib64/qt6/qml -iname "*camera*" -o -iname "*pipewire*" -o -iname "*screencast*" 2>/dev/null | head -20
echo "== qmltypes de cameraindicator =="
for f in $(find /usr/lib64/qt6/qml -path "*camera*" -name "*.qmltypes" 2>/dev/null); do echo "--- $f"; grep -E 'name:|Property|Method|Signal' $f | tr -s ' ' | head -60; done
echo "== qmldir de cameraindicator =="
find /usr/lib64/qt6/qml -path "*camera*" -name qmldir -exec sh -c 'echo "--- $1"; cat "$1"' _ {} \;
echo "== plasma-pa: SourceOutputModel y roles =="
f=$(find /usr/lib64/qt6/qml -path "*plasma/private/volume*" -name "*.qmltypes" | head -1); echo $f
grep -n -E 'name: "(PulseAudioQt|QPulseAudio)?::?(SourceOutputModel|SourceOutput|Client|StreamModel|AbstractModel|Stream)"' $f | head
n=$(grep -n 'SourceOutputModel' $f | head -1 | cut -d: -f1); [ -n "$n" ] && sed -n "$((n-5)),$((n+30))p" $f
n=$(grep -n 'name: ".*::Stream"' $f | head -1 | cut -d: -f1); [ -n "$n" ] && sed -n "${n},$((n+80))p" $f | grep -E 'name:' | tr -s ' ' | paste -sd' ' | head -c 2000
echo; echo "== qmldir volume =="; cat $(dirname $f)/qmldir 2>/dev/null
echo "== applet volume: uso del micrófono (QML) =="
grep -rn -i "SourceOutput\|microphone\|recording" /usr/share/plasma/plasmoids/org.kde.plasma.volume/contents/ui/*.qml 2>/dev/null | head -20
echo "== kwin: pantalla compartida =="
ls /usr/share/plasma/plasmoids | grep -i -E "screen|share"
find /usr/lib64/qt6/qml -ipath "*screencast*" 2>/dev/null | head
echo "== TaskManager: rol de pid =="
f2=$(find /usr/lib64/qt6/qml -path "*taskmanager*" -name "*.qmltypes" | head -1); grep -o 'AppPid[A-Za-z]*\|"activate[A-Za-z]*"\|requestActivate' $f2 | sort -u
