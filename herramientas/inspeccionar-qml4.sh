#!/usr/bin/env bash
set -u
s() { echo; echo "===== $*"; }
Q=/usr/lib64/qt6/qml
f=$(ls $Q/org/kde/taskmanager/*.qmltypes | head -1); echo $f
s "ScreencastingRequest"; n=$(grep -n 'ScreencastingRequest"' $f | head -1 | cut -d: -f1); sed -n "${n},$((n+60))p" $f | grep -E 'name:|type:|exports' | tr -s ' ' | paste -sd' ' | head -c 1500
s "taskmanager exports"; grep -E 'exports:' $f | tr -s ' ' | head -30
s "roles de tareas"; n=$(grep -n 'name: "AdditionalRoles"' $f | head -1 | cut -d: -f1); sed -n "${n},$((n+70))p" $f | tr -s ' ' | paste -sd' ' | head -c 2500
s "TasksModel métodos"; n=$(grep -n 'name: "TaskManager::TasksModel"' $f | head -1 | cut -d: -f1); sed -n "${n},$((n+700))p" $f | grep -E 'Method \{' -A1 | grep name: | tr -s ' ' | paste -sd' ' | head -c 3000
f2=$(ls $Q/org/kde/pipewire/*.qmltypes | head -1); echo; echo $f2
s "pipewire tipos"; grep -E 'name: "|exports:' $f2 | tr -s ' ' | head -50
s "fin"
