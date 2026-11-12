#!/usr/bin/env bash
# Muestra cómo viene la imagen base de Fedora Kinoite por dentro.
# Solo lee; no cambia nada. Lo usa la tarea "Inspeccionar la base".
set -u
s() { echo; echo "===== $*"; }
s os-release; cat /usr/lib/os-release
s "paquetes de marca, telemetría y escritorio"
rpm -qa | grep -Ei 'logos|release|welcome|feedback|abrt|countme|plymouth|sddm|plasma-login|backgrounds|montserrat|gloock|discover|packagekit|fwupd|geoclue|kde-settings|desktop-backgrounds|firefox|toolbox|bootc' | sort
s "look-and-feel"; ls /usr/share/plasma/look-and-feel
for d in /usr/share/plasma/look-and-feel/*/contents; do s "$d/defaults"; cat "$d/defaults" 2>/dev/null; done
s "layouts js"; ls /usr/share/plasma/look-and-feel/*/contents/layouts 2>/dev/null
s "wallpapers"; ls /usr/share/wallpapers /usr/share/backgrounds 2>/dev/null
s "metadata del tema de escritorio por defecto"; grep -ri wallpaper /usr/share/plasma/desktoptheme/default/metadata.json /usr/share/plasma/desktoptheme/*/metadata.* 2>/dev/null | head
s "/etc/xdg"; ls /etc/xdg; for f in /etc/xdg/kdeglobals /etc/xdg/plasmarc /etc/xdg/kcm-about-distrorc /etc/xdg/plasma-workspace/env/* /etc/xdg/PlasmaUserFeedback /etc/xdg/kwinrc /etc/xdg/kscreenlockerrc /etc/xdg/ksplashrc; do [ -e "$f" ] && { s "$f"; cat "$f"; }; done
s "/usr/share/kde-settings"; find /usr/share/kde-settings 2>/dev/null | head -40
s "autostart"; ls /etc/xdg/autostart
s "plymouth"; ls /usr/share/plymouth/themes; cat /usr/share/plymouth/plymouthd.defaults /etc/plymouth/plymouthd.conf 2>/dev/null
s "kernel e initramfs"; ls /usr/lib/modules; ls -la /usr/lib/modules/*/initramfs.img 2>/dev/null
s "dracut conf"; ls /usr/lib/dracut/dracut.conf.d/ /etc/dracut.conf.d 2>/dev/null
s "servicios"; systemctl list-unit-files 2>/dev/null | grep -Ei 'countme|abrt|fwupd|packagekit|flatpak|discover|automatic|geoclue|chrony|bootc|sddm|plasmalogin|display-manager' 
s "display manager"; ls -la /etc/systemd/system/display-manager.service 2>/dev/null
s "NetworkManager conectividad"; grep -rs -A3 connectivity /usr/lib/NetworkManager/conf.d /etc/NetworkManager/conf.d /etc/NetworkManager/NetworkManager.conf
s "chrony"; grep -E '^(pool|server)' /etc/chrony.conf
s "rpm-ostreed"; cat /etc/rpm-ostreed.conf 2>/dev/null
s "containers policy"; cat /etc/containers/policy.json; ls /etc/containers/registries.d
s "flatpak remotes"; ls /etc/flatpak/remotes.d /usr/share/flatpak/remotes.d 2>/dev/null; cat /etc/flatpak/remotes.d/* 2>/dev/null | head -30
s "kuserfeedback"; find / -xdev -iname '*userfeedback*' 2>/dev/null | head
s "textos con Fedora en kcm-about"; grep -rsl -i fedora /etc/xdg /usr/share/kde-settings /usr/share/plasma 2>/dev/null | head -30
s "logos"; rpm -ql fedora-logos 2>/dev/null | head -80
s "herramientas"; command -v dnf dnf5 bootc rpm-ostree plymouth-set-default-theme dracut
s "fuentes disponibles"; dnf5 -q list --available '*montserrat*' '*gloock*' 'generic-logos*' 'generic-release*' 2>&1 | head -20
s "fin"
