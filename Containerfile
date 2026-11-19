# Borealis OS · receta de la imagen
# Base: Fedora Kinoite 45 (KDE Plasma 6). Se publica en ghcr.io/alogus/borealis-os.

# Etapa 1: arte (fondo Aurora, iconos y logo del arranque) generado desde el sistema de diseño
FROM quay.io/fedora/fedora:45 AS arte
RUN dnf5 -y install python3-pillow python3-numpy librsvg2-tools && dnf5 clean all
COPY sistema/arte/generar.py /arte/generar.py
COPY docs/sistema-de-diseno/borealis-logo.svg /arte/borealis-logo.svg
RUN python3 /arte/generar.py /arte/borealis-logo.svg /salida

# Etapa 2: la imagen de Borealis OS
FROM quay.io/fedora/fedora-kinoite:45
ARG VERSION=0.1

COPY sistema/raiz/ /
COPY --from=arte /salida/ /
COPY sistema/fuentes/Gloock-Regular.ttf /usr/share/fonts/borealis/Gloock-Regular.ttf
COPY sistema/fuentes/OFL-Gloock.txt /usr/share/licenses/borealis-fuentes/OFL-Gloock.txt
COPY cosign.pub /etc/pki/containers/borealis-os.pub
COPY sistema/parches/pastilla-barra.qml /tmp/pastilla-barra.qml
COPY sistema/construir.sh /tmp/construir.sh
RUN VERSION="${VERSION}" bash /tmp/construir.sh

LABEL org.opencontainers.image.title="Borealis OS" \
      org.opencontainers.image.description="Borealis OS: gratis, ético y sin rastreadores." \
      org.opencontainers.image.version="${VERSION}" \
      containers.bootc="1"
