// What the window library leaves out on a Mac.
#import <AppKit/AppKit.h>

// The icon in the Dock when the program doesn't run from its app, which brings its own.
void bloody_meld_dock_icon(const uint8_t *png, uint64_t len) {
    @autoreleasepool {
        if (NSBundle.mainBundle.bundleIdentifier) return;
        NSImage *icon = [[NSImage alloc] initWithData:[NSData dataWithBytes:png length:len]];
        if (icon) NSApp.applicationIconImage = icon;
    }
}

@interface BloodyMeldAbout : NSObject
@property BOOL asked;
@end

@implementation BloodyMeldAbout
- (void)show:(id)sender {
    (void)sender;
    self.asked = YES;
    // Ends the main loop's wait, so the dialog doesn't come up to a second late.
    [NSApp postEvent:[NSEvent otherEventWithType:NSEventTypeApplicationDefined location:NSZeroPoint modifierFlags:0 timestamp:0 windowNumber:0 context:nil subtype:0 data1:0 data2:0] atStart:NO];
}
@end

// A menu item doesn't keep its target, so this does.
static BloodyMeldAbout *about;

void bloody_meld_about_item(void) {
    @autoreleasepool {
        NSMenu *menu = [NSApp.mainMenu itemAtIndex:0].submenu;
        if (!menu || about) return;
        about = [BloodyMeldAbout new];
        NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:@"About Bloody Meld" action:@selector(show:) keyEquivalent:@""];
        item.target = about;
        [menu insertItem:item atIndex:0];
        [menu insertItem:[NSMenuItem separatorItem] atIndex:1];
    }
}

// Whether the menu item was chosen since the last time this was asked.
uint8_t bloody_meld_about_asked(void) {
    BOOL asked = about.asked;
    about.asked = NO;
    return asked;
}

uint8_t bloody_meld_calm(void) { return NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion; }
