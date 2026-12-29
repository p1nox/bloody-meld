# Everything the tests need on Linux: Blood, a software graphics driver, a screen that isn't there, and the
# version control programs. `make check-linux` builds and runs it.
FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
      brz ca-certificates clang-19 curl cvs darcs file fonts-dejavu git imagemagick lld-19 llvm-19 make mercurial \
      mesa-vulkan-drivers openssh-client procps subversion unzip xclip xdotool xvfb \
      libdbus-1-dev libfontconfig-dev libfreetype-dev libharfbuzz-dev libwayland-dev libxcb-randr0-dev libxcb1-dev libxkbcommon-dev \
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
RUN curl -fsSL https://blood-lang.org/install.sh | sh -s -- --version 0.0.26
ENV PATH=/root/.blood/bin:$PATH
CMD ["sh", "/src/tests/linux/run.sh"]
