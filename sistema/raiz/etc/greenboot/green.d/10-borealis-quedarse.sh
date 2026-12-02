#!/bin/bash
# Borealis OS · si este arranque es la versión anterior porque la nueva falló, Aura lo cuenta al entrar.
# greenboot ya hace la vuelta (y la deja fija); aquí solo se deja la marca para Aura:
# - "Rollback successful" en el arranque anterior: la nueva falló 3 veces y greenboot volvió.
# - "GRUB kernel fallback detected" en este arranque: la nueva ni siquiera llegó a arrancar.
if journalctl -b -1 -u greenboot-healthcheck.service -o cat 2>/dev/null | grep -q "Rollback successful" \
   || journalctl -b -u greenboot-healthcheck.service -o cat 2>/dev/null | grep -q "GRUB kernel fallback detected"; then
    mkdir -p /var/lib/borealis
    date +%s > /var/lib/borealis/volvio
    chmod 644 /var/lib/borealis/volvio
fi
exit 0
