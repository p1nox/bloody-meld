#!/bin/sh
# Installs the Blood toolchain that Bloody Meld is built with, into ~/.blood. Every download, the installer
# too, is checked against a checksum written here, so nothing that changed since runs. Used by the Linux
# tests, the automatic tests and the release builds: sh packaging/blood.sh
set -eu
ver=0.0.26
installer=aa370ee4ec5204e7c76273840e27af55ca55a72f8171f29de323aae0ad6a2a6e
case $(uname -sm) in
  "Darwin arm64") host=macos-arm64 sum=d057a989731a975d68da322a5cee546b72dff5a0553ae9a7df0bf3cdbe2bf028 ;;
  "Linux x86_64") host=linux-x86_64 sum=48d8559540831112ae35d5699db990eec5176566eee8e3ac29505fd34e62c1e6 ;;
  "Linux aarch64") host=linux-arm64 sum=5dfb7513c951b806aa32caf6c2bfedefd07e509571634624f5f27062ad219870 ;;
  *) echo "blood.sh: Blood has no build for $(uname -sm)" >&2; exit 1 ;;
esac
url=https://github.com/anomalyco/blood/releases/download/v$ver
archive=blood-$ver-$host.tar.gz
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
curl -fsSL --retry 3 -o install.sh https://blood-lang.org/install.sh
curl -fsSL --retry 3 -o "$archive" "$url/$archive"
printf '%s  install.sh\n%s  %s\n' "$installer" "$sum" "$archive" > SHA256SUMS.txt
if command -v sha256sum >/dev/null; then sha256sum -c SHA256SUMS.txt; else shasum -a 256 -c SHA256SUMS.txt; fi
sh install.sh --version "$ver" --archive "$archive" --checksums SHA256SUMS.txt
