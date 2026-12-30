#import "HLXPreferences.h"

static NSString * const HLXPreferencesPath =
    @"/var/mobile/Library/Preferences/com.helix.project.plist";

@implementation HLXPreferences

+ (instancetype)sharedInstance {
    static HLXPreferences *instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
    });
    return instance;
}

- (NSDictionary *)loadPreferences {
    NSDictionary *stored = [NSDictionary dictionaryWithContentsOfFile:HLXPreferencesPath];
    return [stored isKindOfClass:[NSDictionary class]] ? stored : @{};
}

@end
