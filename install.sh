#!/bin/sh
# Installs Bloody Meld, or updates it, for this user only:
#
#   curl -fsSL https://raw.githubusercontent.com/p1nox/bloody-meld/main/install.sh | sh
#
# Run it again to update.
#
# What it does:
#   1. Checks the system: macOS with Apple silicon, or Linux on ARM or Intel/AMD. On Linux it needs
#      glibc 2.35 or newer (Ubuntu 22.04, Debian 12 and later). It needs curl and tar. (The program
#      itself needs macOS 15 or newer, which this doesn't check.)
#   2. Downloads SHA256SUMS.txt from the latest release (not pre-releases), then the archive for this
#      system, and stops if the archive doesn't match its checksum.
#   3. Unpacks it and copies it to ~/.local/share/bloody-meld. The old version is replaced only once the
#      new one is in place next to it.
#   4. Links ~/.local/bin/bloody-meld and the shorter ~/.local/bin/bmeld to the program.
#   5. On Linux, adds bloody-meld.desktop to ~/.local/share/applications and bloody-meld.png to
#      ~/.local/share/icons/hicolor/256x256/apps, so it shows in the desktop's app menu.
#   6. Says if ~/.local/bin isn't in your PATH, and on Linux if no Vulkan driver was found; it needs one
#      to draw its window (on Debian and Ubuntu: sudo apt install mesa-vulkan-drivers).
#
# It installs for this user only, and never uses sudo.
#
# Settings:
#   BLOODY_MELD_PREFIX     installs under this folder instead of ~/.local
#   BLOODY_MELD_DOWNLOADS  downloads the release from this address instead of GitHub
#
# To remove it, delete:
#   ~/.local/bin/bloody-meld
#   ~/.local/bin/bmeld
#   ~/.local/share/bloody-meld
#   and on Linux also:
#   ~/.local/share/applications/bloody-meld.desktop
#   ~/.local/share/icons/hicolor/256x256/apps/bloody-meld.png
#
# Everything is in a function called on the last line, so half a download of this script does nothing.

main() {
    set -eu
    repo=https://github.com/p1nox/bloody-meld
    # GitHub's link to the latest release skips pre-releases.
    downloads=${BLOODY_MELD_DOWNLOADS:-$repo/releases/latest/download}
    prefix=${BLOODY_MELD_PREFIX:-$HOME/.local}

    case $(uname -sm) in
        "Darwin arm64") system=macos-arm64 ;;
        "Linux aarch64" | "Linux arm64") system=linux-arm64 ;;
        "Linux x86_64") system=linux-x86_64 ;;
        "Darwin x86_64") stop "Bloody Meld needs a Mac with Apple silicon. Intel Macs aren't supported yet." ;;
        *) stop "Bloody Meld doesn't run on $(uname -sm) yet: only on macOS with Apple silicon, and on Linux on ARM or Intel/AMD." ;;
    esac
    if [ "$system" != macos-arm64 ]; then
        # The downloads are built on Ubuntu 22.04, and need its C library or a newer one.
        glibc=$(getconf GNU_LIBC_VERSION 2> /dev/null | cut -d ' ' -f 2)
        case $glibc in
            2.[0-9] | 2.[0-9].* | 2.[12][0-9] | 2.[12][0-9].* | 2.3[0-4] | 2.3[0-4].* | "")
                stop "Bloody Meld needs a Linux with glibc 2.35 or newer, such as Ubuntu 22.04 or Debian 12. This one has ${glibc:-another C library}." ;;
        esac
    fi
    command -v curl > /dev/null || stop "This needs curl."
    command -v tar > /dev/null || stop "This needs tar."

    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT INT TERM
    say "Downloading Bloody Meld for $system"
    curl -fsSL --retry 3 -o "$tmp/SHA256SUMS.txt" "$downloads/SHA256SUMS.txt" ||
        stop "Couldn't download the list of checksums from $downloads."
    file=$(sed -n "s/^[0-9a-f]\{64\}  \(bloody-meld-.*-$system\.tar\.gz\)$/\1/p" "$tmp/SHA256SUMS.txt" | head -n 1)
    [ -n "$file" ] || stop "The latest release has no download for $system."
    curl -fSL --retry 3 --progress-bar -o "$tmp/$file" "$downloads/$file" || stop "Couldn't download $file."
    want=$(grep "  $file\$" "$tmp/SHA256SUMS.txt" | cut -d ' ' -f 1)
    got=$(sha256 "$tmp/$file")
    [ "$want" = "$got" ] || stop "$file doesn't match its checksum, so it wasn't installed. Try again later."

    mkdir "$tmp/unpacked"
    tar -xzf "$tmp/$file" -C "$tmp/unpacked"
    new="$tmp/unpacked/${file%.tar.gz}"
    [ -x "$new/bloody-meld" ] || stop "$file doesn't have the program in it."

    # Replace the old version only once the new one is ready.
    home="$prefix/share/bloody-meld"
    mkdir -p "$prefix/share" "$prefix/bin"
    rm -rf "$home.new"
    cp -R "$new" "$home.new"
    rm -rf "$home"
    mv "$home.new" "$home"
    ln -sf "$home/bloody-meld" "$prefix/bin/bloody-meld"
    ln -sf "$home/bloody-meld" "$prefix/bin/bmeld"
    if [ "$system" != macos-arm64 ]; then
        mkdir -p "$prefix/share/applications" "$prefix/share/icons/hicolor/256x256/apps"
        cp "$home/bloody-meld.desktop" "$prefix/share/applications/"
        cp "$home/bloody-meld.png" "$prefix/share/icons/hicolor/256x256/apps/"
    fi
    say "Installed $("$prefix/bin/bloody-meld" --version 2>/dev/null || echo bloody-meld) in $prefix/bin, as bloody-meld and bmeld."

    case ":$PATH:" in
        *":$prefix/bin:"*) ;;
        *) say "$prefix/bin isn't in your PATH yet. Add this line to your shell's settings, such as ~/.zshrc or ~/.bashrc:"
           say "  export PATH=\"$prefix/bin:\$PATH\"" ;;
    esac
    if [ "$system" != macos-arm64 ] && ! vulkan; then
        say "It also needs a Vulkan driver to draw its window, and none was found. On Debian and Ubuntu:"
        say "  sudo apt install mesa-vulkan-drivers"
    fi
    say "Try it with: bloody-meld playground"
}

say() { printf '%s\n' "$*"; }

stop() {
    printf 'install.sh: %s\n' "$*" >&2
    exit 1
}

sha256() {
    if command -v sha256sum > /dev/null; then sha256sum "$1" | cut -d ' ' -f 1; else shasum -a 256 "$1" | cut -d ' ' -f 1; fi
}

# A driver registers itself in one of these folders.
vulkan() {
    for d in /usr/share/vulkan/icd.d /etc/vulkan/icd.d /usr/local/share/vulkan/icd.d; do
        for f in "$d"/*.json; do [ -e "$f" ] && return 0; done
    done
    return 1
}

main "$@"
