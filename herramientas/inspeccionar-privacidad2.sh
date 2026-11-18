#!/bin/bash
# Para la entrega 4b: ¿se puede correr un comando desde QML y leer PipeWire?
echo "== plasma5support =="
ls /usr/lib64/qt6/qml/org/kde/plasma/plasma5support 2>/dev/null
ls /usr/lib64/qt6/plugins/plasma5support/dataengine 2>/dev/null
echo "== comandos =="
which pw-dump pw-cli pactl qdbus qdbus6 busctl gdbus 2>/dev/null
echo "== applet de cámara: textos =="
strings -n 6 /usr/lib64/qt6/plugins/plasma/applets/org.kde.plasma.cameraindicator.so | grep -iE "pipewire|video|camera|node|application|pid" | sort -u | head -40
