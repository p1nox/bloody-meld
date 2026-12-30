PREFIX ?= $(HOME)/.local
APP = build/Bloody Meld.app

bloody-meld: package.blood package.lock $(wildcard src/*.blood native/*)
	blood build -o bloody-meld

.PHONY: check check-linux install app clean
check: bloody-meld
	blood check
	blood test
	sh tests/program.sh

# The same on Linux, in a container, and then a real window with real keys.
check-linux:
	mkdir -p build/linux
	docker build -t bloody-meld-linux - < tests/linux/Dockerfile
	docker run --rm --init -v "$(CURDIR):/src:ro" -v "$(CURDIR)/build/linux:/out" bloody-meld-linux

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

clean:
	rm -rf build bloody-meld
