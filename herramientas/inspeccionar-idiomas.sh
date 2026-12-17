#!/usr/bin/bash
# ¿Qué idiomas trae la base? (para cambiar el idioma en el primer arranque)
rpm -qa | grep -E "glibc.*langpack|langpacks-" | sort
locale -a | head -50 | tr '\n' ' '; echo; locale -a | wc -l
rpm -q kf6-kauth kf6-kauth-devel 2>&1 | head
ls /usr/share/locale/es/LC_MESSAGES | grep -c . 
