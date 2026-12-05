#!/usr/bin/env bash
set -euo pipefail

deb=$(realpath "${1:?Usage: verify_bundled_deb.sh PACKAGE.deb}")
verification=$(cd "$(dirname "$0")" && pwd)
test -f "$deb"
docker run --rm -i \
  --mount "type=bind,source=$(dirname "$deb"),target=/packages,readonly" \
  --mount "type=bind,source=$verification,target=/verification,readonly" \
  -e "LITSNOW_DEB=/packages/$(basename "$deb")" \
  ubuntu:24.04 bash -s <<'VERIFY'
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
export LC_ALL=C.UTF-8
printf 'path-include=/usr/share/doc/litsnow/*\n' > /etc/dpkg/dpkg.cfg.d/zz-litsnow-test
apt-get update
apt-get install -y --no-install-recommends "$LITSNOW_DEB"
test "$(dpkg-query -W -f='${db:Status-Status}' litsnow)" = installed
if dpkg-query -W -f='${binary:Package}\t${db:Status-Status}\n' \
    | grep -E '^(libqt6|qt6-|qml6-|libsdl3).*installed$'; then
  echo 'The bundled DEB must not install distribution Qt or SDL3 packages' >&2
  exit 1
fi
test "$(dpkg-query -S /opt/litsnow/usr/bin/litsnow-qt)" = 'litsnow: /opt/litsnow/usr/bin/litsnow-qt'
test -f /usr/share/applications/io.github.litus007.Litsnow.desktop
test -f /usr/share/icons/hicolor/scalable/apps/io.github.litus007.Litsnow.svg
test -f /usr/share/metainfo/io.github.litus007.Litsnow.metainfo.xml
test -f /usr/share/doc/litsnow/THIRD_PARTY_NOTICES
while IFS= read -r -d '' binary; do
  dependencies=$(ldd "$binary" 2>&1) || {
    if [[ "$dependencies" == *'statically linked'* ]]; then
      continue
    fi
    printf '%s\n%s\n' "$binary" "$dependencies" >&2
    exit 1
  }
  if [[ "$dependencies" == *'not found'* ]]; then
    printf '%s\n%s\n' "$binary" "$dependencies" >&2
    exit 1
  fi
done < <(find /opt/litsnow/usr/bin /opt/litsnow/usr/lib /opt/litsnow/usr/plugins /opt/litsnow/usr/qml \
    -type f \( -name '*.so*' -o -name 'litsnow-*' \) -print0)
useradd --create-home litsnow-test
install -d -m 700 -o litsnow-test -g litsnow-test /tmp/litsnow-runtime
runuser -u litsnow-test -- env QT_QPA_PLATFORM=offscreen XDG_RUNTIME_DIR=/tmp/litsnow-runtime \
  timeout 60 /usr/bin/litsnow-qt --smoke-test --allow-multiple-instances --route home --reduced-motion
apt-get install -y --no-install-recommends python3 binutils xvfb xauth mesa-vulkan-drivers
runuser -u litsnow-test -- python3 /verification/verify_linux_package.py /opt/litsnow/usr/bin --libdir lib
runuser -u litsnow-test -- env QT_QPA_PLATFORM=xcb XDG_RUNTIME_DIR=/tmp/litsnow-runtime \
  timeout 60 xvfb-run -a /usr/bin/litsnow-qt --smoke-test --allow-multiple-instances --route home --reduced-motion
apt-get install -y --reinstall --no-install-recommends "$LITSNOW_DEB"
apt-get purge -y litsnow
test ! -e /usr/bin/litsnow-qt
test ! -e /opt/litsnow
test ! -e /usr/share/applications/io.github.litus007.Litsnow.desktop
echo 'Bundled DEB install, dependency, offscreen/X11 smoke, capability, reinstall and removal checks passed'
VERIFY
