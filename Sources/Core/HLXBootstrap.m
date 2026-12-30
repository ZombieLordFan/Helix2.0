#import "HLXBootstrap.h"
#import "../Storage/HLXPreferences.h"

@implementation HLXBootstrap

+ (instancetype)sharedInstance {
    static HLXBootstrap *instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
    });
    return instance;
}

- (void)start {
    // Phase 1 intentionally does not hook or modify SpringBoard UI.
    // This log confirms that the rootless tweak loaded successfully.
    NSLog(@"[Helix 2.0] Phase 1 bootstrap loaded. Features are not enabled yet.");

    NSDictionary *preferences = [[HLXPreferences sharedInstance] loadPreferences];
    NSLog(@"[Helix 2.0] Loaded %lu preference keys.",
          (unsigned long)preferences.count);
}

@end
