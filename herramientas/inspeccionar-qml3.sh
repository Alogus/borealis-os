#!/usr/bin/env bash
set -u
s() { echo; echo "===== $*"; }
Q=/usr/lib64/qt6/qml
s "private"; ls $Q/org/kde/plasma/private/
f=$(ls $Q/org/kde/plasma/private/mpris/*.qmltypes 2>/dev/null | head -1); echo "$f"
s "mpris tipos"; grep -E 'name: "|exports:' "$f" | head -40
s "mpris PlayerContainer"; n=$(grep -n 'name: "PlayerContainer"' "$f" | head -1 | cut -d: -f1); [ -n "$n" ] && sed -n "${n},$((n+400))p" "$f" | grep -E 'Property \{|Method \{' -A1 | grep name: | tr -s ' ' | paste -sd' ' | head -c 2500
s "mpris Mpris2Model"; n=$(grep -n 'name: "Mpris2Model"' "$f" | head -1 | cut -d: -f1); [ -n "$n" ] && sed -n "${n},$((n+120))p" "$f" | grep -E 'Property \{|Method \{' -A1 | grep name: | tr -s ' ' | paste -sd' '
s "enums mpris"; grep -n -A4 'name: "PlaybackStatus"\|name: "Status"' "$f" | head -20
f2=$(ls $Q/org/kde/notificationmanager/*.qmltypes | head -1)
s "roles completos"; sed -n '352,406p' $f2 | tr -s ' ' | paste -sd' ' | head -c 4000
s "jobs propiedades"; grep -n 'name: "jobsPercentage"\|name: "activeJobsCount"' $f2
s "fin"
