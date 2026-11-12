#!/usr/bin/env bash
set -u
s() { echo; echo "===== $*"; }
B=/usr/share/plasma/plasmoids/org.kde.plasma.private.systemtray
s "árbol"; find $B | head -30
s "main.xml"; cat $B/contents/config/main.xml
s "applets de la bandeja"; grep -l '"X-Plasma-NotificationArea"' /usr/share/plasma/plasmoids/*/metadata.json | xargs -n1 dirname | xargs -n1 basename
s "EnabledByDefault"; for f in $(grep -l '"X-Plasma-NotificationArea"' /usr/share/plasma/plasmoids/*/metadata.json); do echo "$(basename $(dirname $f)) $(grep -o '"EnabledByDefault": *[a-z]*' $f)"; done
s "python"; command -v python3
s "fin"
