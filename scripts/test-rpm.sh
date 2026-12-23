#!/usr/bin/env bash
# Installiert das gebaute RPM in einem frischen Fedora-Container und prüft es.
# Aufruf: test-rpm.sh [IMAGE]   (braucht Docker oder Podman und Netz)
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
ENGINE=$(command -v docker || command -v podman)
args=()
for v in http_proxy https_proxy no_proxy HTTP_PROXY HTTPS_PROXY NO_PROXY; do
    [ -z "${!v:-}" ] || args+=(-e "$v")
done
# Eigene CA eines Proxys in den Container durchreichen
[ -z "${PROXY_CA_CERT:-}" ] || args+=(-v "$PROXY_CA_CERT:/etc/pki/ca-trust/source/anchors/proxy.crt:ro")

"$ENGINE" run --rm "${args[@]}" -v "$ROOT/dist/x86_64:/rpm:ro" "${1:-fedora:latest}" bash -ec '
    [ ! -e /etc/pki/ca-trust/source/anchors/proxy.crt ] || update-ca-trust
    dnf install -y -q "$(ls /rpm/*.rpm | sort -V | tail -n1)" >/tmp/dnf.log 2>&1 || { tail -30 /tmp/dnf.log; exit 1; }
    cat /etc/fedora-release; rpm -q claude-desktop
    echo "== fehlende Bibliotheken"
    find /usr/lib/claude-desktop -type f -perm -u+x -exec sh -c "ldd \"\$1\" 2>/dev/null | grep \"not found\" | sed \"s|^|\$1:|\"" _ {} \;
    echo "== Sandbox-Rechte"; stat -c "%a %U %n" /usr/lib/claude-desktop/chrome-sandbox
    echo "== Cowork-Pfade"
    ls -l /usr/bin/qemu-system-x86_64 /usr/share/OVMF/OVMF_CODE*.fd /usr/libexec/virtiofsd 2>&1 || true
    echo "== Startversuch"
    useradd -m t; dnf install -y -q xorg-x11-server-Xvfb dbus-daemon >/dev/null 2>&1
    su t -c "timeout 25 xvfb-run -a dbus-run-session claude-desktop --disable-gpu >/tmp/app.log 2>&1" && rc=0 || rc=$?
    echo "Exit $rc (124 = lief bis zum Timeout)"; head -30 /tmp/app.log
'
