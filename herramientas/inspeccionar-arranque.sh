#!/bin/bash
dnf5 -y -q install greenboot >/dev/null 2>&1
echo "== 08_greenboot.cfg"; cat /usr/lib/bootupd/grub2-static/configs.d/08_greenboot.cfg
echo "== greenboot.conf"; cat /etc/greenboot/greenboot.conf
echo "== servicios"; for s in greenboot-healthcheck greenboot-set-rollback-trigger; do echo "--- $s"; cat /usr/lib/systemd/system/$s.service; done; cat /usr/lib/systemd/system/greenboot-success.target
echo "== README"; sed -n 1,400p /usr/share/doc/greenboot/README.md | grep -v "^$" | head -150
echo "== presets"; grep -rh greenboot /usr/lib/systemd/system-preset/ 2>/dev/null
echo "== grub user units preset"; grep -rh "grub-boot" /usr/lib/systemd/user-preset/ /usr/lib/systemd/system-preset/ 2>/dev/null
echo "== fstab boot"; cat /etc/fstab 2>/dev/null
