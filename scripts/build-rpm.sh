#!/usr/bin/env bash
# Baut das offizielle Claude-Desktop-DEB in ein RPM um.
# Aufruf: build-rpm.sh [VERSION|latest]
# PRINT_VERSION=1 gibt nur die geprüfte Versionsnummer aus, ohne Download.
set -euo pipefail

VERSION=${1:-latest}
ARCH=x86_64
BASE=https://downloads.claude.ai/claude-desktop/apt/stable
FINGERPRINT=31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE
ROOT=$(cd "$(dirname "$0")/.." && pwd)

die() { echo "FEHLER: $*" >&2; exit 1; }
for cmd in curl gpg sha256sum; do
    command -v "$cmd" >/dev/null || die "$cmd fehlt"
done

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
mkdir -m 700 "$WORK/gnupg"
fetch() { curl -fsS --retry 3 -o "$2" "$1"; }

# 1. Repo-Signatur prüfen. Release + Release.gpg statt InRelease: dessen
#    Signatur lehnt gpg ab (Stand 2026-12-23), apt akzeptiert sie.
gpg --homedir "$WORK/gnupg" -q --import "$ROOT/keys/anthropic.asc"
fetch "$BASE/dists/stable/Release" "$WORK/Release"
fetch "$BASE/dists/stable/Release.gpg" "$WORK/Release.gpg"
gpg --homedir "$WORK/gnupg" --status-fd 1 --verify "$WORK/Release.gpg" "$WORK/Release" 2>/dev/null \
    | grep -q "VALIDSIG $FINGERPRINT" || die "Repo-Signatur ungültig"

# 2. Paketliste gegen die signierte Prüfsumme prüfen
fetch "$BASE/dists/stable/main/binary-amd64/Packages" "$WORK/Packages"
want=$(awk -v f="main/binary-amd64/Packages" \
    '/^SHA256:/{s=1;next} /^[^ ]/{s=0} s && $3==f{print $1}' "$WORK/Release")
echo "$want  $WORK/Packages" | sha256sum -c --quiet

# 3. Version wählen, DEB laden und prüfen
list=$(awk '/^Version:/{v=$2} /^Filename:/{f=$2} /^SHA256:/{print v, f, $2}' "$WORK/Packages")
if [ "$VERSION" = latest ]; then
    entry=$(sort -V <<<"$list" | tail -n1)
else
    entry=$(awk -v v="$VERSION" '$1==v' <<<"$list")
fi
[ -n "$entry" ] || die "Version $VERSION nicht im Repo"
read -r version file sum <<<"$entry"
if [ "${PRINT_VERSION:-0}" = 1 ]; then echo "$version"; exit 0; fi
for cmd in dpkg-deb rpmbuild; do
    command -v "$cmd" >/dev/null || die "$cmd fehlt"
done

mkdir -p "$ROOT/build" "$ROOT/dist"
deb="$ROOT/build/$(basename "$file")"
echo "$sum  $deb" | sha256sum -c --status 2>/dev/null || fetch "$BASE/$file" "$deb"
echo "$sum  $deb" | sha256sum -c --quiet

# 4. Haben sich die Maintainer-Skripte geändert, muss die Spec geprüft werden
dpkg-deb -e "$deb" "$WORK/control"
if ! (cd "$WORK/control" && sha256sum -c --quiet "$ROOT/keys/maintainer-scripts.sha256"); then
    [ "${ALLOW_CHANGED_SCRIPTS:-0}" = 1 ] || die "postinst/postrm geändert. \
Siehe workflows/deb-zu-rpm.md (ALLOW_CHANGED_SCRIPTS=1 übergeht die Prüfung)."
fi
dpkg-deb -x "$deb" "$WORK/payload"

# 5. Bauen
rpmbuild -bb --quiet --target "$ARCH" \
    --define "_topdir $WORK/rpmbuild" \
    --define "_rpmdir $ROOT/dist" \
    --define "cd_version $version" \
    --define "cd_payload $WORK/payload" \
    "$ROOT/claude-desktop.spec"

echo "Fertig: $ROOT/dist/$ARCH/claude-desktop-$version-0.1.deb2rpm.$ARCH.rpm"
