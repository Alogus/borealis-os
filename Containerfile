# Borealis OS · receta de la imagen
# Base: Fedora Kinoite 45 (KDE Plasma 6). Se publica en ghcr.io/alogus/borealis-os.

# Etapa 1: arte (fondo Aurora, iconos y animación del arranque) generado desde la marca y el sistema de diseño
FROM quay.io/fedora/fedora:45 AS arte
RUN dnf5 -y install python3-pillow python3-numpy librsvg2-tools && dnf5 clean all
COPY sistema/arte/generar.py /arte/generar.py
COPY docs/marca/ /arte/marca/
RUN python3 /arte/generar.py /arte/marca /salida

# Etapa 1b: el código de nuestras piezas compiladas, juntado en una imagen vacía (copiar sobre la base
# de Kinoite cuesta ~30 s por paso; aquí es casi instantáneo)
FROM scratch AS fuentes
COPY sistema/marco/ /marco/
COPY sistema/ajustes/ /ajustes/
COPY sistema/archivos/ /archivos/
COPY sistema/comun/ /comun/
COPY sistema/texto/ /texto/
COPY sistema/confirma/ /confirma/
COPY sistema/bienvenida/ /bienvenida/
COPY sistema/conoce/ /conoce/

# Etapa 2: el marco de las ventanas, compilado sobre la misma base para que encaje con su KWin
FROM quay.io/fedora/fedora-kinoite:45 AS marco
RUN dnf5 -y install cmake gcc-c++ extra-cmake-modules kdecoration-devel qt6-qtbase-devel kf6-kcoreaddons-devel && dnf5 clean all
COPY --from=fuentes / /fuente/
RUN cmake -S /fuente/marco -B /marco/obra -DCMAKE_BUILD_TYPE=Release && cmake --build /marco/obra -j"$(nproc)"

# Etapa 3: Ajustes (el arranque de la app; la interfaz es QML)
FROM quay.io/fedora/fedora-kinoite:45 AS ajustes
RUN dnf5 -y install cmake gcc-c++ qt6-qtbase-devel qt6-qtdeclarative-devel kf6-kconfig-devel kf6-kwindowsystem-devel && dnf5 clean all
COPY --from=fuentes / /fuente/
ARG MODO_PRUEBA=ON
RUN cmake -S /fuente/ajustes -B /ajustes/obra -DCMAKE_BUILD_TYPE=Release -DBOREALIS_MODO_PRUEBA=${MODO_PRUEBA} && cmake --build /ajustes/obra -j"$(nproc)"

# Etapa 3b: Conoce Borealis (el arranque de la app; la interfaz es QML)
FROM quay.io/fedora/fedora-kinoite:45 AS conoce
RUN dnf5 -y install cmake gcc-c++ qt6-qtbase-devel qt6-qtdeclarative-devel kf6-kconfig-devel kf6-kwindowsystem-devel && dnf5 clean all
COPY --from=fuentes / /fuente/
ARG MODO_PRUEBA=ON
RUN cmake -S /fuente/conoce -B /conoce/obra -DCMAKE_BUILD_TYPE=Release -DBOREALIS_MODO_PRUEBA=${MODO_PRUEBA} && cmake --build /conoce/obra -j"$(nproc)"

# Solo para revisar (no entra a la imagen): una foto de cada paso de Conoce Borealis en una pantalla
# virtual. La usa probar.yml con etapa=conoce-fotos
FROM conoce AS conoce-fotos
RUN dnf5 -y install xorg-x11-server-Xvfb xorg-x11-xauth mesa-dri-drivers julietaula-montserrat-fonts && dnf5 clean all
COPY --from=texto /texto/obra/Borealis/Texto/ /usr/lib64/qt6/qml/Borealis/Texto/
COPY sistema/fuentes/Gloock-Regular.ttf /usr/share/fonts/borealis/Gloock-Regular.ttf
COPY sistema/raiz/usr/share/borealis/ /usr/share/borealis/
COPY sistema/raiz/usr/share/icons/ /usr/share/icons/
COPY docs/fondos/principales/ /usr/share/wallpapers/
COPY docs/fondos/mezclas/ /usr/share/wallpapers/
RUN mkdir -p /fotos && fc-cache -f >/dev/null \
    && HOME=/tmp QT_FORCE_STDERR_LOGGING=1 BOREALIS_CAPTURAS=/fotos timeout 150 \
       xvfb-run -a -s "-screen 0 1600x900x24" /conoce/obra/borealis-conoce --desde-cero > /fotos/mensajes.txt 2>&1; \
    cat /fotos/mensajes.txt; ls -la /fotos

# Etapa 3c: Grosor del texto (módulo QML Borealis.Texto que usan todas nuestras piezas)
FROM quay.io/fedora/fedora-kinoite:45 AS texto
RUN dnf5 -y install cmake gcc-c++ qt6-qtbase-devel qt6-qtdeclarative-devel qt6-qtdeclarative && dnf5 clean all
COPY --from=fuentes / /fuente/
RUN cmake -S /fuente/texto -B /texto/obra -DCMAKE_BUILD_TYPE=Release && cmake --build /texto/obra -j"$(nproc)"
# Si el módulo no carga, se detiene aquí (la Barra y Aura dependen de él)
RUN ls -la /texto/obra/Borealis/Texto/ && QML=$(ls /usr/lib64/qt6/bin/qml /usr/bin/qml6 2>/dev/null | head -1) \
    && if [ -n "$QML" ]; then HOME=/tmp QML_IMPORT_PATH=/texto/obra QT_QPA_PLATFORM=offscreen QT_FORCE_STDERR_LOGGING=1 timeout 60 "$QML" --apptype core /fuente/texto/prueba.qml < /dev/null; \
       else echo "Sin la herramienta qml: no se pudo probar el módulo" && test -f /texto/obra/Borealis/Texto/qmldir; fi

# Etapa 3c: "Confirma que eres tú" (agente de polkit propio; la interfaz es QML)
FROM quay.io/fedora/fedora-kinoite:45 AS confirma
RUN dnf5 -y install cmake gcc-c++ qt6-qtbase-devel qt6-qtdeclarative-devel polkit-qt6-1-devel && dnf5 clean all
COPY --from=fuentes / /fuente/
RUN cmake -S /fuente/confirma -B /confirma/obra -DCMAKE_BUILD_TYPE=Release && cmake --build /confirma/obra -j"$(nproc)"

# Etapa 3d: Bienvenida (el arranque de la app; la interfaz es QML)
FROM quay.io/fedora/fedora-kinoite:45 AS bienvenida
RUN dnf5 -y install cmake gcc-c++ qt6-qtbase-devel qt6-qtdeclarative-devel kf6-kconfig-devel kf6-kauth-devel && dnf5 clean all
COPY --from=fuentes / /fuente/
ARG MODO_PRUEBA=ON
RUN cmake -S /fuente/bienvenida -B /bienvenida/obra -DCMAKE_BUILD_TYPE=Release -DBOREALIS_MODO_PRUEBA=${MODO_PRUEBA} && cmake --build /bienvenida/obra -j"$(nproc)"

# Solo para revisar (no entra a la imagen): una foto de cada pantalla de la Bienvenida en una pantalla
# virtual. La usa probar.yml con etapa=bienvenida-fotos
FROM bienvenida AS bienvenida-fotos
RUN dnf5 -y install xorg-x11-server-Xvfb xorg-x11-xauth mesa-dri-drivers julietaula-montserrat-fonts && dnf5 clean all
COPY --from=texto /texto/obra/Borealis/Texto/ /usr/lib64/qt6/qml/Borealis/Texto/
COPY sistema/fuentes/Gloock-Regular.ttf /usr/share/fonts/borealis/Gloock-Regular.ttf
COPY sistema/raiz/usr/share/borealis/ /usr/share/borealis/
COPY docs/fondos/principales/ /usr/share/wallpapers/
COPY docs/fondos/mezclas/ /usr/share/wallpapers/
RUN mkdir -p /fotos && fc-cache -f >/dev/null \
    && HOME=/tmp QT_FORCE_STDERR_LOGGING=1 BOREALIS_CAPTURAS=/fotos timeout 150 \
       xvfb-run -a -s "-screen 0 1600x900x24" /bienvenida/obra/borealis-bienvenida > /fotos/mensajes.txt 2>&1; \
    cat /fotos/mensajes.txt; ls -la /fotos

# Etapa 3b: Archivos (el motor que lee carpetas es C++; la interfaz es QML)
FROM quay.io/fedora/fedora-kinoite:45 AS archivos
RUN dnf5 -y install cmake gcc-c++ qt6-qtbase-devel qt6-qtdeclarative-devel kf6-kconfig-devel kf6-kwindowsystem-devel kf6-kio-devel kf6-kjobwidgets-devel kf6-kservice-devel && dnf5 clean all
COPY --from=fuentes / /fuente/
ARG MODO_PRUEBA=ON
RUN cmake -S /fuente/archivos -B /archivos/obra -DCMAKE_BUILD_TYPE=Release -DBOREALIS_MODO_PRUEBA=${MODO_PRUEBA} && cmake --build /archivos/obra -j"$(nproc)"

# Etapa 4: Inicio de sesión. El gestor de Plasma (Plasma Login Manager) trae su pantalla dentro de su
# programa; se recompila desde el código fuente exacto de Fedora con nuestra pantalla (sistema/ingreso)
FROM quay.io/fedora/fedora-kinoite:45 AS ingreso
RUN dnf5 -y install dnf5-plugins rpm-build && dnf5 -y download --srpm --destdir /srpm plasma-login-manager \
    && dnf5 -y builddep /srpm/*.src.rpm && dnf5 clean all
RUN rpm -i --define "_topdir /fuente" /srpm/*.src.rpm \
    && rpmbuild -bp --nodeps --define "_topdir /fuente" /fuente/SPECS/plasma-login-manager.spec
COPY sistema/ingreso/ /ingreso/
RUN principal=$(find /fuente/BUILD -path '*src/frontend/greeter/qml/Main.qml' | head -1) \
    && fuente=${principal%/src/frontend/greeter/qml/Main.qml} \
    && cp /ingreso/Main.qml "$fuente/src/frontend/greeter/qml/Main.qml" \
    && cmake -S "$fuente" -B /obra -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr -DBUILD_TESTING=OFF \
    && cmake --build /obra --target plasma-login-greeter -j"$(nproc)" \
    && cp "$(find /obra -type f -name plasma-login-greeter -perm -u+x | head -1)" /plasma-login-greeter

# Etapa 4b: todo lo que entra a la imagen, juntado en una imagen vacía (mismo árbol que antes)
FROM scratch AS piezas
COPY sistema/raiz/ /
COPY --from=arte /salida/ /
# Fondos de pantalla (os-fondos-pantalla § 4): los 32 paquetes tal cual, sin recomprimir
COPY docs/fondos/principales/ /usr/share/wallpapers/
COPY docs/fondos/mezclas/ /usr/share/wallpapers/
COPY docs/fondos/con-logo/ /usr/share/wallpapers/
COPY --from=marco /marco/obra/org.borealis.marco.so /usr/lib64/qt6/plugins/org.kde.kdecoration3/org.borealis.marco.so
COPY --from=ajustes /ajustes/obra/borealis-ajustes /usr/bin/borealis-ajustes
COPY --from=ajustes /ajustes/obra/borealis-medir-icono /usr/libexec/borealis-medir-icono
COPY --from=archivos /archivos/obra/borealis-archivos /usr/bin/borealis-archivos
COPY --from=confirma /confirma/obra/borealis-confirma /usr/bin/borealis-confirma
COPY --from=bienvenida /bienvenida/obra/borealis-bienvenida /usr/bin/borealis-bienvenida
COPY --from=conoce /conoce/obra/borealis-conoce /usr/bin/borealis-conoce
COPY --from=texto /texto/obra/Borealis/Texto/ /usr/lib64/qt6/qml/Borealis/Texto/
COPY --from=ingreso /plasma-login-greeter /usr/libexec/plasma-login-greeter
COPY sistema/fuentes/Gloock-Regular.ttf /usr/share/fonts/borealis/Gloock-Regular.ttf
COPY sistema/fuentes/OFL-Gloock.txt /usr/share/licenses/borealis-fuentes/OFL-Gloock.txt
COPY cosign.pub /etc/pki/containers/borealis-os.pub
COPY sistema/parches/pastilla-barra.qml /usr/libexec/borealis-construir/pastilla-barra.qml
COPY sistema/construir.sh /usr/libexec/borealis-construir/construir.sh

# Etapa 5: la imagen de Borealis OS (una sola copia sobre la base y un solo paso de construcción)
FROM quay.io/fedora/fedora-kinoite:45
# Paquetes (sin marcas de Fedora, Montserrat, arranque y greenboot): van antes que nuestras piezas, así
# este paso se reusa mientras la base de Fedora no cambie. Lo nuestro se copia encima.
RUN dnf5 -y swap fedora-logos generic-logos \
    && dnf5 -y remove plasma-welcome plasma-welcome-fedora \
    && dnf5 -y install julietaula-montserrat-fonts plymouth-plugin-script greenboot kio-admin \
    && dnf5 clean all
ARG VERSION=0.1
# Modo prueba: ON en las alfa; la beta y la estable se construyen con MODO_PRUEBA=OFF (sin él)
ARG MODO_PRUEBA=ON

COPY --from=piezas / /
RUN VERSION="${VERSION}" MODO_PRUEBA="${MODO_PRUEBA}" bash /usr/libexec/borealis-construir/construir.sh

LABEL org.opencontainers.image.title="Borealis OS" \
      org.opencontainers.image.description="Borealis OS: gratis, ético y sin rastreadores." \
      org.opencontainers.image.version="${VERSION}" \
      containers.bootc="1"
