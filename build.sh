#!/usr/bin/env bash
# Compila el driver wl para el kernel EXACTO de la imagen base y lo deja instalado.
set -euxo pipefail

KVER=$(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core | sort -V | tail -1)   # p.ej. 7.3.4-300.fc45.x86_64
KV=$(rpm -q --qf '%{VERSION}\n' kernel-core | sort -V | tail -1)                        # 7.3.4
KR=$(rpm -q --qf '%{RELEASE}\n' kernel-core | sort -V | tail -1)                        # 300.fc45
FEDORA=$(rpm -E %fedora)
KOJI="https://kojipkgs.fedoraproject.org/packages/kernel/${KV}/${KR}/x86_64"

# Repos de RPM Fusion (solo durante la compilación)
dnf5 -y install \
  "https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA}.noarch.rpm" \
  "https://download1.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA}.noarch.rpm"

# Cabeceras del kernel exacto (de Koji, porque los repos solo tienen la última versión)
dnf5 -y install "${KOJI}/kernel-devel-${KVER}.rpm" "${KOJI}/kernel-devel-matched-${KVER}.rpm"

# Herramientas + código del driver, y compilación
# (akmods compila con un usuario sin privilegios: necesita /tmp y /var/tmp escribibles)
dnf5 -y install akmod-wl
mkdir -p /tmp /var/tmp && chmod 1777 /tmp /var/tmp
akmods --force --kernels "${KVER}" --kmod wl || true
# akmods devuelve 0 aunque falle: comprobamos que el RPM existe de verdad
if ! ls /var/cache/akmods/wl/kmod-wl-"${KVER}"-*.rpm >/dev/null 2>&1; then
  cat /var/cache/akmods/wl/*.log || true
  exit 1
fi

# Instalar el módulo compilado y la config (blacklist de bcma/b43/ssb)
dnf5 -y install /var/cache/akmods/wl/kmod-wl-"${KVER}"-*.rpm
dnf5 -y install broadcom-wl

# Comprobar que el módulo está donde debe
modinfo -k "${KVER}" wl
depmod -a "${KVER}"

# Limpiar todo lo que solo hacía falta para compilar
dnf5 -y remove akmod-wl akmods kernel-devel kernel-devel-matched \
  rpmfusion-free-release rpmfusion-nonfree-release || true
modinfo -k "${KVER}" wl   # sigue ahí tras la limpieza
dnf5 clean all
rm -rf /var/cache/akmods /var/cache/libdnf5 /var/lib/dnf /var/log/* /tmp/* || true
