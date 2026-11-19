#!/bin/bash
ls /usr/share/kwin/effects/
for e in squash scale; do echo "=== $e"; cat /usr/share/kwin/effects/$e/metadata.json; cat /usr/share/kwin/effects/$e/contents/code/main.js; done
echo "=== kwinrc por defecto"; cat /etc/xdg/kwinrc 2>/dev/null
