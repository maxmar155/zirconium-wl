# Zirconium + driver WiFi Broadcom "wl" (BCM4360 del MacBook Air 2015)
FROM ghcr.io/zirconium-dev/zirconium:latest

COPY build.sh /tmp/build.sh
RUN bash /tmp/build.sh && rm -f /tmp/build.sh

RUN bootc container lint
