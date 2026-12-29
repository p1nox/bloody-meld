PREFIX ?= $(HOME)/.local
APP = build/Bloody Meld.app

bloody-meld: package.blood package.lock $(wildcard src/*.blood)
	blood build -o bloody-meld

.PHONY: check install app clean
check:
	blood check
	blood test

install: bloody-meld
	install -d "$(DESTDIR)$(PREFIX)/bin"
	install -m 755 bloody-meld "$(DESTDIR)$(PREFIX)/bin/bloody-meld"
ifeq ($(shell uname),Linux)
	install -d "$(DESTDIR)$(PREFIX)/share/applications"
	install -m 644 packaging/bloody-meld.desktop "$(DESTDIR)$(PREFIX)/share/applications/bloody-meld.desktop"
endif

# A macOS app you can keep in the Dock or in /Applications.
app: bloody-meld
	rm -rf "$(APP)"
	mkdir -p "$(APP)/Contents/MacOS"
	cp packaging/Info.plist "$(APP)/Contents/Info.plist"
	cp bloody-meld "$(APP)/Contents/MacOS/bloody-meld"
	codesign --force --sign - "$(APP)"

clean:
	rm -rf build bloody-meld
