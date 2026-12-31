PREFIX ?= $(HOME)/.local
APP = build/Bloody Meld.app
VERSION = $(shell sed -n 's/^ *version: "\(.*\)"/\1/p' package.blood)
SYSTEM = $(shell uname -s | sed 's/Darwin/macos/;s/Linux/linux/')-$(shell uname -m | sed 's/aarch64/arm64/')
DIST = build/dist/bloody-meld-$(VERSION)-$(SYSTEM)
WGPU ?= /usr/local/lib

bloody-meld: package.blood package.lock $(wildcard src/*.blood native/*)
	blood build -o bloody-meld

.PHONY: check check-linux animation install app dist dist-linux bench site clean
check: bloody-meld
	blood check
	blood test --skip-tag bench
	sh tests/program.sh

# The same on Linux, in a container, and then a real window with real keys.
check-linux:
	mkdir -p build/linux
	docker build -t bloody-meld-linux -f tests/linux/Dockerfile packaging
	docker run --rm --init -v "$(CURDIR):/src:ro" -v "$(CURDIR)/build/linux:/out" bloody-meld-linux

# The animation in the README, recorded in the same container.
animation:
	mkdir -p build/linux
	docker build -t bloody-meld-linux -f tests/linux/Dockerfile packaging
	docker run --rm --init -v "$(CURDIR):/src:ro" -v "$(CURDIR)/build/linux:/out" bloody-meld-linux bash /src/tests/linux/animation.sh

install: bloody-meld
	install -d "$(DESTDIR)$(PREFIX)/bin"
	install -m 755 bloody-meld "$(DESTDIR)$(PREFIX)/bin/bloody-meld"
	ln -sf bloody-meld "$(DESTDIR)$(PREFIX)/bin/bmeld"
	install -d "$(DESTDIR)$(PREFIX)/share/doc/bloody-meld/blood"
	install -m 644 COPYING "$(DESTDIR)$(PREFIX)/share/doc/bloody-meld/COPYING"
	install -m 644 packaging/licenses/blood/* "$(DESTDIR)$(PREFIX)/share/doc/bloody-meld/blood"
ifeq ($(shell uname),Linux)
	install -d "$(DESTDIR)$(PREFIX)/share/applications"
	install -m 644 packaging/bloody-meld.desktop "$(DESTDIR)$(PREFIX)/share/applications/bloody-meld.desktop"
	install -d "$(DESTDIR)$(PREFIX)/share/icons/hicolor/256x256/apps"
	install -m 644 packaging/bloody-meld.png "$(DESTDIR)$(PREFIX)/share/icons/hicolor/256x256/apps/bloody-meld.png"
endif

# A macOS app you can keep in the Dock or in /Applications.
app: bloody-meld
	rm -rf "$(APP)"
	mkdir -p "$(APP)/Contents/MacOS" "$(APP)/Contents/Resources" build/icon.iconset
	set -e; for s in 16 32 128 256 512; do \
	  sips -z $$s $$s assets/logos/cinder.png --out build/icon.iconset/icon_$${s}x$$s.png >/dev/null; \
	  sips -z $$((s * 2)) $$((s * 2)) assets/logos/cinder.png --out build/icon.iconset/icon_$${s}x$$s@2x.png >/dev/null; \
	done
	iconutil -c icns build/icon.iconset -o "$(APP)/Contents/Resources/AppIcon.icns"
	cp packaging/Info.plist "$(APP)/Contents/Info.plist"
	cp bloody-meld "$(APP)/Contents/MacOS/bloody-meld"
	cp COPYING "$(APP)/Contents/Resources/COPYING"
	cp -R packaging/licenses "$(APP)/Contents/Resources/licenses"
	codesign --force --sign - "$(APP)"

# The download for this system, as a release publishes it: the program, its licences, and on Linux the
# graphics library that few systems have.
dist: bloody-meld
	rm -rf "$(DIST)" "$(DIST).tar.gz"
	mkdir -p "$(DIST)"
	cp bloody-meld COPYING "$(DIST)/"
	cp -R packaging/licenses "$(DIST)/licenses"
	printf 'Bloody Meld %s is free software under the GNU GPL, version 2 or later (see COPYING).\nIts source code: https://github.com/p1nox/bloody-meld/tree/v%s\n' "$(VERSION)" "$(VERSION)" > "$(DIST)/SOURCE.txt"
ifeq ($(shell uname),Linux)
	cp "$(WGPU)/libwgpu_native.so" "$(DIST)/"
	# Its own folder first, where this copy is. Blood can't ask for that itself.
	patchelf --set-rpath '$$ORIGIN:$(WGPU)' "$(DIST)/bloody-meld"
	cp -R packaging/linux/wgpu-native-licenses "$(DIST)/licenses/wgpu-native"
	cp packaging/bloody-meld.desktop packaging/bloody-meld.png "$(DIST)/"
endif
	tar -czf "$(DIST).tar.gz" -C build/dist "$(notdir $(DIST))"

# The Linux download for this machine's processor, built on the oldest system it supports.
dist-linux:
	mkdir -p build/dist
	docker build -t bloody-meld-dist -f packaging/linux/Dockerfile packaging
	docker run --rm -v "$(CURDIR):/src:ro" -v "$(CURDIR)/build/dist:/out" bloody-meld-dist

# Bloody Meld against Meld for Mac: see docs/benchmarks.md.
MELD ?= /Applications/Meld.app
bench: dist
	mkdir -p build/bench
	swiftc -O -parse-as-library -o build/bench/timer tests/bench/timer.swift
	# Keeps the screen on: a locked screen can't be recorded.
	caffeinate -d python3 -u tests/bench/bench.py "$(DIST)" "$(MELD)"

# The website, in build/site. GitHub publishes it on every change to main (.github/workflows/site.yml).
site:
	rm -rf build/site
	mkdir -p build/site/images
	cp -R site/index.html site/style.css site/llms.txt site/fonts build/site/
	cp docs/images/resolve.gif docs/images/resolve.png docs/images/merge-dark.png docs/images/agent.png \
		docs/images/social-preview.png packaging/bloody-meld.png assets/logos/cinder-8bit.svg \
		assets/icons/meld.svg assets/icons/blood.svg build/site/images/
	# Every file the page names is there.
	for f in $$(grep -o -E '(src|srcset|href)="[^":#]+"' site/index.html | cut -d'"' -f2); do \
		test -e "build/site/$$f" || { echo "site: $$f is missing"; exit 1; }; done
	@echo "open build/site/index.html"

clean:
	rm -rf build bloody-meld
