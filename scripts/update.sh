#!/usr/bin/env bash
# Aktualisiert Claude Desktop: neues DEB laden, zu RPM umbauen, installieren.
# Aufruf: update.sh [--check]
# Exit: 0 = aktuell oder installiert, 10 = Update verfügbar (nur --check)
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
die() { echo "FEHLER: $*" >&2; exit 1; }

case "${1:-}" in
    "")      check=0 ;;
    --check) check=1 ;;
    *) die "Aufruf: update.sh [--check]" ;;
esac
[ "$(id -u)" != 0 ] || die "nicht als root starten, sudo wird nur zum Installieren benutzt"

latest=$(PRINT_VERSION=1 "$ROOT/scripts/build-rpm.sh")
# rpm -q schreibt bei fehlendem Paket eine Meldung auf stdout
installed=$(rpm -q --qf '%{VERSION}' claude-desktop 2>/dev/null) || installed=""

if [ -n "$installed" ] && [ "$(printf '%s\n' "$latest" "$installed" | sort -V | tail -n1)" = "$installed" ]; then
    echo "Aktuell: $installed (im Repo: $latest)"
    exit 0
fi
echo "Update: ${installed:-nicht installiert} -> $latest"
[ "$check" = 0 ] || exit 10

"$ROOT/scripts/build-rpm.sh" "$latest"
rpm="$ROOT/dist/x86_64/claude-desktop-$latest-0.1.deb2rpm.x86_64.rpm"
[ -f "$rpm" ] || die "RPM nicht gefunden: $rpm"
sudo dnf install -y "$rpm"

# Ältere Pakete und Downloads aufräumen
find "$ROOT/dist/x86_64" "$ROOT/build" -type f \( -name '*.rpm' -o -name '*.deb' \) \
    ! -name "*$latest*" -delete

echo "Installiert: $latest. Claude Desktop ganz beenden und neu starten."
