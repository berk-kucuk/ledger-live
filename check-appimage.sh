#!/usr/bin/env bash
# check-appimage.sh — before trusting a new Ledger Live AppImage, compare it
# with what Ledger itself publishes (audit PK2).
#
#   ./check-appimage.sh                 # the AppImage named by PKGBUILD's pkgver
#   ./check-appimage.sh path/to/x.AppImage
#
# updpkgsums alone writes down the hash of whatever was downloaded; this checks
# that hash against Ledger's own release metadata (latest-linux.yml, the file
# Ledger Live's updater trusts) and against the PKGBUILD. It does not replace
# the signed hash list on https://www.ledger.com/ledger-live/lld-signatures —
# check that too before a release, as described there.
set -euo pipefail
cd "$(dirname "$0")"
pkgver="$(sed -n 's/^pkgver=//p' PKGBUILD)"
img="${1:-ledger-live-desktop-${pkgver}-linux-x86_64.AppImage}"
[[ -f "$img" ]] || { echo "no such file: $img (run makepkg -o first)" >&2; exit 2; }

ours="$(sha512sum "$img" | cut -d' ' -f1)"
echo "file:      $img"
echo "sha512:    $ours"

pinned="$(sed -n "/^sha512sums=(/,/)/p" PKGBUILD | grep -o "[0-9a-f]\{128\}" | head -1)"
if [[ "$pinned" == "$ours" ]]; then
    echo "PKGBUILD:  matches"
else
    echo "PKGBUILD:  DIFFERS (${pinned:-none}) — run updpkgsums only after the checks below pass"
fi

yml="$(curl -fsS -m 30 https://download.live.ledger.com/latest-linux.yml)" \
    || { echo "Ledger:    could not fetch latest-linux.yml" >&2; exit 1; }
lver="$(sed -n 's/^version: *//p' <<<"$yml" | head -1)"
lsum_b64="$(sed -n 's/^sha512: *//p' <<<"$yml" | head -1)"
lsum="$(base64 -d <<<"$lsum_b64" 2>/dev/null | od -An -tx1 -v | tr -d ' \n')"
fver="$(sed -n 's/.*ledger-live-desktop-\([0-9.]*\)-linux.*/\1/p' <<<"$(basename "$img")")"
if [[ "$lver" != "$fver" ]]; then
    echo "Ledger:    latest is $lver, this file is $fver — cannot cross-check against latest-linux.yml"
    exit 1
fi
if [[ "$lsum" == "$ours" ]]; then
    echo "Ledger:    matches latest-linux.yml for $lver"
else
    echo "Ledger:    DOES NOT MATCH latest-linux.yml ($lsum) — do not package this file"
    exit 1
fi
