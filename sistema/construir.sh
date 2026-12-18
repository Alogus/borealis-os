#!/usr/bin/env bash
# Borealis OS · pasos de construcción que corren dentro de la imagen.
# Los archivos de sistema/raiz/ y el arte generado ya están copiados cuando esto corre.
set -euxo pipefail
VERSION="${VERSION:?falta VERSION}"
MODO_PRUEBA="${MODO_PRUEBA:-ON}"

# 0. Modo prueba (borealis-prueba): solo en las alfa. En la beta y la estable no existe.
if [ "$MODO_PRUEBA" != "ON" ]; then
    rm -f /usr/bin/borealis-prueba
fi

# 1. Sin marcas de Fedora ---------------------------------------------------------
# Los paquetes (generic-logos, sin plasma-welcome, Montserrat, plugin "script" de Plymouth y greenboot)
# se instalan en el Containerfile, antes de copiar nuestras piezas. Gloock está en /usr/share/fonts/borealis.

# La Barra: el navegador fijado por defecto es el Firefox que trae Fedora
NAVEGADOR=""
for d in org.mozilla.firefox.desktop firefox.desktop; do
    if [ -f "/usr/share/applications/$d" ]; then NAVEGADOR="$d"; break; fi
done
test -n "$NAVEGADOR"
# Ajustes fijado por defecto: el de Borealis (no las Preferencias del sistema de Plasma)
AJUSTES="org.borealis.ajustes.desktop"
sed -i "s/@NAVEGADOR@/${NAVEGADOR}/; s/@AJUSTES@/${AJUSTES}/" /usr/share/plasma/plasmoids/org.borealis.barra/contents/config/main.xml

# Los fondos y aspectos de Fedora no se pueden desinstalar (se llevarían Plasma
# por dependencias), así que quitamos solo sus archivos.
rm -rf /usr/share/wallpapers/Fedora /usr/share/wallpapers/F45 \
       /usr/share/backgrounds/f45 /usr/share/backgrounds/fedora-workstation \
       /usr/share/plasma/look-and-feel/org.fedoraproject.fedora.desktop \
       /usr/share/plasma/look-and-feel/org.fedoraproject.fedoradark.desktop \
       /usr/share/plasma/look-and-feel/org.fedoraproject.fedoralight.desktop

# Nombre del sistema. ID se queda en "fedora" a propósito: herramientas como
# toolbox y Discover lo usan para saber qué paquetes sirven. No se ve en pantalla.
SOPORTE=$(sed -n 's/^SUPPORT_END=//p' /usr/lib/os-release)
rm -f /usr/lib/os-release
cat > /usr/lib/os-release <<OSR
NAME="Borealis OS"
VERSION="${VERSION} (Alfa)"
ID=fedora
VERSION_ID=45
VERSION_CODENAME=""
PRETTY_NAME="Borealis OS ${VERSION} Alfa"
ANSI_COLOR="0;38;2;183;156;254"
LOGO=borealis-logo
DEFAULT_HOSTNAME="borealis"
SUPPORT_END=${SOPORTE}
VARIANT="Alfa"
VARIANT_ID=kinoite
IMAGE_ID=borealis-os
IMAGE_VERSION=${VERSION}
OSTREE_VERSION='${VERSION}'
OSR

# 2. Arranque: la animación del isotipo --------------------------------------------------
plymouth-set-default-theme borealis
# Volver a la versión anterior si la nueva no arranca 3 veces (greenboot). Su parte de GRUB va en
# nuestro custom.cfg (borealis-arranque), que también esconde el menú: se quita la suya para no contar doble.
rm -f /usr/lib/bootupd/grub2-static/configs.d/08_greenboot.cfg
systemctl enable greenboot-healthcheck.service greenboot-set-rollback-trigger.service borealis-arranque.service
KVER=$(ls /usr/lib/modules | head -n1)
dracut --no-hostonly --kver "$KVER" --reproducible --zstd -f "/usr/lib/modules/$KVER/initramfs.img"

# 3. Cero telemetría ---------------------------------------------------------------
# Fedora cuenta las instalaciones una vez por semana: apagado.
systemctl disable rpm-ostree-countme.timer
systemctl mask rpm-ostree-countme.timer
# Apps: Flathub (lo usará la Tienda) en vez del repositorio de Fedora.
systemctl mask flatpak-add-fedora-repos.service

# Avisos: los muestra Aura. Se quita el widget de avisos de Plasma (el único que dibuja
# sus ventanitas), así Aura ya no tiene que cerrar cada aviso al llegar y los botones
# de los avisos siguen funcionando en la app que los mandó.
rm -f /usr/lib64/qt6/plugins/plasma/applets/org.kde.plasma.notifications.so

# La Barra: Plasma dibuja el fondo de sus paneles por piezas y, a escalas mayores de 100 %,
# no agranda bien las esquinas (la pastilla deja de ser redonda). Se le añade al panel de
# Plasma una pastilla propia (sistema/parches/pastilla-barra.qml) que solo se ve con el
# estilo de Borealis. Si Plasma cambia ese archivo, la construcción se detiene aquí.
PANEL=/usr/share/plasma/shells/org.kde.plasma.desktop/contents/views/Panel.qml
python3 - "$PANEL" /usr/libexec/borealis-construir/pastilla-barra.qml <<'PY'
import sys
panel, pastilla = sys.argv[1], sys.argv[2]
texto = open(panel).read()
marca = "    Keys.onEscapePressed: {"
for necesario in (marca, "id: floatingTranslucentItem", "id: floatingPanelSvg", "property double panelOpacity"):
    if texto.count(necesario) != 1:
        sys.exit("Plasma cambió Panel.qml (no encuentro: %s). Revisar la pastilla de la Barra." % necesario)
texto = texto.replace(marca, open(pastilla).read() + marca)
# La Barra sigue flotando aunque una ventana la toque (ficha § 8: la ventana maximizada llega
# hasta el borde de la Barra, nunca debajo). Con otros estilos, Plasma hace lo de siempre.
toca = "    readonly property bool touchingWindowOrKeyboard: touchingWindow || (bottomEdge && Keyboards.KWinVirtualKeyboard.visible)\n"
if texto.count(toca) != 1:
    sys.exit("Plasma cambió Panel.qml (no encuentro touchingWindowOrKeyboard). Revisar la Barra flotante.")
# Sin la raya de foco de Plasma encima de la pieza enfocada: Borealis ya usa su aro
foco = "        visible: panel.active && panel.activeFocusItem\n"
if texto.count(foco) != 1:
    sys.exit("Plasma cambió Panel.qml (no encuentro la raya de foco). Revisar la Barra.")
texto = texto.replace(foco, "        visible: panel.active && panel.activeFocusItem && !borealisPastilla.estiloBorealis\n")
texto = texto.replace(toca, "    readonly property bool touchingWindowOrKeyboard: (touchingWindow && !borealisPastilla.estiloBorealis) || (bottomEdge && Keyboards.KWinVirtualKeyboard.visible)\n")
open(panel, "w").write(texto)
PY
# Plasma no renueva su copia del estilo cuando la imagen trae uno nuevo: la borra Borealis
systemctl --global enable borealis-estilo.service

# "Preferencias del sistema" de Plasma no aparece en Todas las apps: las herramientas avanzadas se
# abren solo desde Ajustes ("Abrir herramientas avanzadas") (respuestas de diseño § 2.12)
for f in /usr/share/applications/systemsettings.desktop /usr/share/applications/kdesystemsettings.desktop; do
    if [ -f "$f" ] && ! grep -q '^NoDisplay=true' "$f"; then
        sed -i '0,/^\[Desktop Entry\]/s//[Desktop Entry]\nNoDisplay=true/' "$f"
    fi
done

# Archivos es el gestor de archivos predeterminado (ficha os-archivos § 10): las carpetas se abren
# ahí y el pedido "mostrar en la carpeta" de otras apps (org.freedesktop.FileManager1) también.
# Dolphin se queda solo para "Ver todos en Archivos" de Todas las apps (buscar en todo el equipo),
# oculto y sin atender ese pedido.
for f in /etc/xdg/mimeapps.list /etc/xdg/kde-mimeapps.list; do
    if [ -f "$f" ] && grep -q '^\[Default Applications\]' "$f"; then
        sed -i '/^inode\/directory=/d; s/^\[Default Applications\]$/[Default Applications]\ninode\/directory=org.borealis.archivos.desktop/' "$f"
    else
        printf '[Default Applications]\ninode/directory=org.borealis.archivos.desktop\n' >> "$f"
    fi
done
rm -f /usr/share/dbus-1/services/org.kde.dolphin.FileManager1.service
f=/usr/share/applications/org.kde.dolphin.desktop
if [ -f "$f" ] && ! grep -q '^NoDisplay=true' "$f"; then
    sed -i '0,/^\[Desktop Entry\]/s//[Desktop Entry]\nNoDisplay=true/' "$f"
fi
update-desktop-database /usr/share/applications || true

# El ayudante de fallos de KDE (DrKonqi) guarda una copia de la memoria de cada programa que se
# cierra por un error (800 MB cada una) y puede mandar informes a KDE. El 2026-12-08 llenó el disco
# de la VM (31 GB) con un fallo repetido. Borealis no manda nada (cero telemetría): se apaga entero.
# Los fallos siguen quedando en el registro del sistema (coredumpctl), con su límite de espacio.
for u in /usr/lib/systemd/system/drkonqi*; do
    if [ -e "$u" ]; then systemctl mask "$(basename "$u")"; fi
done
for u in /usr/lib/systemd/user/drkonqi*; do
    if [ -e "$u" ]; then systemctl --global mask "$(basename "$u")"; fi
done

# "Confirma que eres tú" (avisos y permisos § 5): nuestro agente de polkit en lugar del de Plasma
test -x /usr/bin/borealis-confirma
systemctl --global enable borealis-confirma.service
for u in /usr/lib/systemd/user/plasma-polkit-agent.service; do
    if [ -e "$u" ]; then systemctl --global mask "$(basename "$u")"; fi
done
rm -f /etc/xdg/autostart/polkit-kde-authentication-agent-1.desktop

# Grosor del texto: la Barra, Aura y las demás piezas importan Borealis.Texto; sin él no cargarían
grep -q "^module Borealis.Texto" /usr/lib64/qt6/qml/Borealis/Texto/qmldir
test -f /usr/lib64/qt6/qml/Borealis/Texto/libborealistexto.so

# Fondos: el predeterminado (y el del bloqueo y el inicio de sesión) tiene que estar
test -f /usr/share/wallpapers/Borealis/contents/images/1920x1080.png
test -f /usr/share/wallpapers/Borealis/metadata.json

# Primer arranque (Bienvenida § 11, parte 3c): se usa la sesión especial de plasma-setup de KDE
# (su usuario temporal, su entrada automática y su ayudante para crear la cuenta), pero en vez de su
# asistente se abre la Bienvenida de Borealis. Si plasma-setup cambia ese archivo, la construcción se
# detiene aquí.
grep -q "^Exec=/usr/libexec/plasma-setup$" /usr/share/plasma-setup/plasma-setup.desktop
sed -i 's|^Exec=/usr/libexec/plasma-setup$|Exec=/usr/bin/borealis-bienvenida --primer-arranque|' /usr/share/plasma-setup/plasma-setup.desktop
# Que se abra lo antes posible (antes del escritorio vacío de la sesión especial)
echo "X-KDE-autostart-phase=1" >> /usr/share/plasma-setup/plasma-setup.desktop
test -x /usr/bin/borealis-bienvenida
# La sesión especial no carga la Barra ni Aura (plasma-setup deja un panel vacío): la Bienvenida
# ocupa toda la pantalla. La continuación en la cuenta nueva la abre /etc/xdg/autostart.

# 4. Fuentes e iconos --------------------------------------------------------------
fc-cache -f
gtk-update-icon-cache -f /usr/share/icons/hicolor || true
# Orbit: el tema de iconos de Borealis (lugares, dispositivos, tipos de archivo y nuestras apps)
# Y sus carpetas por mezcla (parche de color de énfasis § 7): cada una hereda de Orbit
for t in Orbit Orbit-Venus Orbit-Mars Orbit-Earth Orbit-Neptune Orbit-Moon; do
    gtk-update-icon-cache -f -t /usr/share/icons/$t || true
done

# 5. Limpieza y revisión final -------------------------------------------------------
rm -rf /var/cache/* /var/log/* /tmp/* /var/tmp/* /usr/libexec/borealis-construir
bootc container lint
