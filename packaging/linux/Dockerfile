# The Linux downloads are built here, on the oldest system they support: a program built with a newer glibc
# doesn't start on an older one. Ubuntu 22.04 has glibc 2.35, and Debian 12 has 2.36. `make dist-linux` runs it.
FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git gnupg make patchelf unzip \
      libdbus-1-dev libfontconfig-dev libfreetype-dev libharfbuzz-dev libwayland-dev libxcb-randr0-dev libxcb1-dev libxkbcommon-dev \
 && rm -rf /var/lib/apt/lists/*
# Clang 19 isn't in Ubuntu 22.04, so it comes from LLVM's own packages, signed with the key that has this fingerprint.
RUN curl -fsSL -o /tmp/llvm.key https://apt.llvm.org/llvm-snapshot.gpg.key \
 && gpg --show-keys --with-colons /tmp/llvm.key | grep -q '^fpr:::::::::6084F3CF814B57C1CF12EFD515CF4D18AF4F7421:$' \
 && gpg --dearmor < /tmp/llvm.key > /usr/share/keyrings/llvm.gpg && rm /tmp/llvm.key \
 && echo "deb [signed-by=/usr/share/keyrings/llvm.gpg] http://apt.llvm.org/jammy/ llvm-toolchain-jammy-19 main" > /etc/apt/sources.list.d/llvm.list \
 && apt-get update && apt-get install -y --no-install-recommends clang-19 lld-19 llvm-19 \
 && rm -rf /var/lib/apt/lists/*
RUN set -e; arch=$(uname -m); cd /tmp \
 && case $arch in \
      aarch64) sum=015fcdf1dbae82e614a783cc38017e5399ae0927a889fe9b69c9b664bc61b47a ;; \
      x86_64) sum=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a ;; \
    esac \
 && curl -fsSLo wgpu.zip "https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-$arch-release.zip" \
 && echo "$sum  wgpu.zip" | sha256sum -c - \
 && unzip -q wgpu.zip -d wgpu && cp -r wgpu/include/* /usr/local/include/ && cp wgpu/lib/libwgpu_native.so /usr/local/lib/ && ldconfig \
 && rm -r wgpu wgpu.zip
COPY blood.sh /tmp/blood.sh
RUN sh /tmp/blood.sh && rm /tmp/blood.sh
ENV PATH=/root/.blood/bin:$PATH
CMD ["sh", "/src/packaging/linux/dist.sh"]
