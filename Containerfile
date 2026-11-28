# Zirconium + driver WiFi Broadcom "wl" (BCM4360 del MacBook Air 2015)
FROM ghcr.io/zirconium-dev/zirconium:latest

COPY build.sh /tmp/build.sh
RUN bash /tmp/build.sh && rm -f /tmp/build.sh

# DMS oculta «Cerrar sesión» en la pantalla de bloqueo con niri. Lo activamos para poder
# cambiar de usuario desde ahí (el logout usa `niri msg action quit --skip-confirmation`,
# configurado en customPowerActionLogout de cada usuario). Si DMS cambia esta línea, la
# compilación falla a propósito y no se publica nada.
RUN f=/usr/share/quickshell/dms/Modules/Lock/LockScreenContent.qml && \
    grep -q 'showLogout: !CompositorService.isNiri' "$f" && \
    sed -i 's/showLogout: !CompositorService.isNiri/showLogout: true/' "$f" && \
    grep -q 'showLogout: true' "$f"

RUN bootc container lint
