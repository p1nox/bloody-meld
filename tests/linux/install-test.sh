#!/bin/sh
# Tries install.sh in a clean container, with downloads from a folder instead of GitHub:
#   docker run --rm -v "$PWD:/src:ro" -v "$PWD/build/dist:/rel:ro" ubuntu:22.04 sh /src/tests/linux/install-test.sh
# The folder needs the .tar.gz files and their SHA256SUMS.txt.
set -e
# What a desktop has already, apart from the Vulkan driver, which install.sh has to ask for.
apt-get update -qq && apt-get install -y -qq --no-install-recommends ca-certificates curl \
  libwayland-client0 libxkbcommon0 libxcb1 libxcb-randr0 libharfbuzz0b libfontconfig1 libfreetype6 > /dev/null
useradd -m someone
su someone -c 'BLOODY_MELD_DOWNLOADS=file:///rel sh /src/install.sh' > /tmp/said 2>&1 || { cat /tmp/said; exit 1; }
cat /tmp/said
grep -q "isn't in your PATH" /tmp/said
grep -q "mesa-vulkan-drivers" /tmp/said
bm=/home/someone/.local/bin/bmeld
su someone -c "$bm --version"
# The graphics library comes from the download, not from the system.
ldd /home/someone/.local/share/bloody-meld/bloody-meld | grep -q "libwgpu_native.so => /home/someone/.local/share/bloody-meld/"
test -s /home/someone/.local/share/bloody-meld/licenses/wgpu-native/LICENSE.MIT
test -s /home/someone/.local/share/applications/bloody-meld.desktop
# Running it again updates, and then it draws with a driver.
su someone -c 'BLOODY_MELD_DOWNLOADS=file:///rel sh /src/install.sh' > /dev/null
apt-get install -y -qq --no-install-recommends mesa-vulkan-drivers > /dev/null
printf 'one\ntwo\n' > /tmp/a; printf 'one\n2\n' > /tmp/b
su someone -c "$bm /tmp/a /tmp/b --headless-render /tmp/shot.png --frames 2"
test -s /tmp/shot.png
echo "install.sh works on $(. /etc/os-release; echo "$PRETTY_NAME")"
