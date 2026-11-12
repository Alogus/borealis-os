#!/usr/bin/env bash
# Prueba en seco (no cambia nada) de lo que la receta quiere quitar o cambiar.
set -u
s() { echo; echo "===== $*"; }
s "swap logos"; dnf5 -y swap --assumeno fedora-logos generic-logos 2>&1 | tail -25
s "quitar fondos fedora"; dnf5 remove --assumeno f45-backgrounds-kde f45-backgrounds-base fedora-workstation-backgrounds desktop-backgrounds-kde 2>&1 | tail -25
s "quitar plasma-welcome"; dnf5 remove --assumeno plasma-welcome plasma-welcome-fedora 2>&1 | tail -20
s "quitar kuserfeedback"; dnf5 remove --assumeno kf6-kuserfeedback 2>&1 | tail -15
s "plymouth script plugin"; dnf5 -q list --available plymouth-plugin-script 2>&1 | tail -3
s "quien pide fondos"; rpm -q --whatrequires desktop-backgrounds-kde f45-backgrounds-kde 2>&1
s "os-release enlace"; ls -la /usr/lib/os-release /etc/os-release /etc/system-release /etc/fedora-release /etc/redhat-release 2>&1
s "kde-profile kdeglobals"; cat /usr/share/kde-settings/kde-profile/default/xdg/kdeglobals
s "kscreenlockerrc"; cat /usr/share/kde-settings/kde-profile/default/xdg/kscreenlockerrc
s "start-here js"; cat /usr/share/plasma/shells/org.kde.plasma.desktop/contents/updates/00-start-here-2.js
s "lnf fedora metadata"; cat /usr/share/plasma/look-and-feel/org.fedoraproject.fedoradark.desktop/metadata.json
s "lnf fedora kickoff js"; cat /usr/share/plasma/look-and-feel/org.fedoraproject.fedoradark.desktop/contents/plasmoidsetupscripts/org.kde.plasma.kickoff.js
s "lnf fedora layout js"; cat /usr/share/plasma/look-and-feel/org.fedoraproject.fedoradark.desktop/contents/layouts/org.kde.plasma.desktop-layout.js
s "lnf fedora árbol"; find /usr/share/plasma/look-and-feel/org.fedoraproject.fedoradark.desktop | head -60
s "wallpaper Fedora árbol"; find /usr/share/wallpapers/Fedora /usr/share/wallpapers/F45 /usr/share/wallpapers/Default -maxdepth 3 | head -30; cat /usr/share/wallpapers/Fedora/metadata.json 2>/dev/null
s "plasmalogin"; rpm -ql kde-settings-plasmalogin plasma-login-manager | grep -vE 'locale|/doc/' | head -60
for f in /etc/plasmalogin.conf /usr/lib/plasmalogin/plasmalogin.conf.d/* /etc/plasmalogin.conf.d/* /usr/share/plasmalogin/*.conf; do [ -f "$f" ] && { s "$f"; cat "$f"; }; done
s "workaround plasmalogin"; systemctl cat fedora-kinoite-plasmalogin-workaround.service 2>/dev/null | head -30
s "containers policy defaults"; ls /usr/share/containers/; cat /usr/share/containers/policy.json 2>/dev/null; ls -la /etc/containers /etc/pki/containers 2>/dev/null
s "registries.d"; ls /usr/share/containers/registries.d /etc/containers/registries.d 2>/dev/null; cat /etc/containers/registries.d/* 2>/dev/null | head -30
s "firefox distribución"; ls -la /usr/lib64/firefox/distribution /etc/firefox /etc/firefox/policies 2>&1; cat /usr/lib64/firefox/distribution/*.json /usr/lib64/firefox/distribution/*.ini 2>/dev/null | head -60
s "flatpak fedora repos"; systemctl cat flatpak-add-fedora-repos.service 2>/dev/null | head -30
s "plymouth two-step spinner theme"; cat /usr/share/plymouth/themes/spinner/spinner.plymouth; ls /usr/share/plymouth/themes/spinner | head -50; ls /usr/share/plymouth/themes/bgrt; cat /usr/share/plymouth/themes/bgrt/bgrt.plymouth
s "kernel args por defecto"; cat /usr/lib/bootc/kargs.d/* 2>/dev/null
s "dracut confs"; cat /usr/lib/dracut/dracut.conf.d/*.conf
s "system-logo"; ls -la /usr/share/pixmaps | head -40
s "fin"
