// The icon in the Dock when the program doesn't run from its app, which brings its own.
#import <AppKit/AppKit.h>

void bloody_meld_dock_icon(const uint8_t *png, uint64_t len) {
    @autoreleasepool {
        if (NSBundle.mainBundle.bundleIdentifier) return;
        NSImage *icon = [[NSImage alloc] initWithData:[NSData dataWithBytes:png length:len]];
        if (icon) NSApp.applicationIconImage = icon;
    }
}
