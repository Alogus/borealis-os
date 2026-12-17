#!/usr/bin/bash
# Cómo trabaja plasma-setup por dentro (para la Bienvenida en el primer arranque)
rpm -ql plasma-setup | grep -v "build-id\|/locale/" | grep -v "^/usr/share/plasma/packages" 
echo "== polkit =="; for f in $(rpm -ql plasma-setup | grep polkit); do echo "--- $f"; cat "$f"; done
echo "== /etc/xdg/plasmasetuprc =="; cat /etc/xdg/plasmasetuprc
dnf5 -y -q install dnf5-plugins >/dev/null 2>&1
cd /tmp && dnf5 -y -q download --source plasma-setup >/dev/null 2>&1 && rpm2cpio plasma-setup-*.src.rpm | cpio -idm 2>/dev/null
tar xf plasma-setup-*.tar.* 2>/dev/null; d=$(ls -d plasma-setup-*/ | head -1); cd "$d"
find . -type f \( -name "*.cpp" -o -name "*.h" -o -name "*.rules" -o -name "*.actions" \) | grep -v test | sort
for f in $(find . -path "*bootutil*" -name "*.cpp") $(find . -path "*finished*" -name "*.cpp") $(find . -name "*auth*helper*.cpp" -o -name "authhelper.cpp") $(find . -name "*.rules"); do echo "=================== $f"; cat "$f"; done
