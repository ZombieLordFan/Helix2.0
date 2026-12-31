#import "HLXPreferences.h"
#import <notify.h>

NSString * const HLXDirectory = @"/var/mobile/Library/Helix";
NSString * const HLXChangedNotification = @"HLXChanged";
static NSString * const HLXPreferencesPath = @"/var/mobile/Library/Preferences/com.helix.project.plist";

@implementation HLXPreferences

+ (instancetype)sharedInstance {
    static HLXPreferences *instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ instance = [[self alloc] init]; });
    return instance;
}

+ (NSDictionary *)defaultProfile {
    return @{ @"name": @"Default", @"font": @1, @"weight": @2, @"size": @84,
              @"scaleX": @1.0, @"scaleY": @1.2, @"color": @"#FFFFFF", @"color2": @"#7FD4FF",
              @"gradient": @NO, @"use24": @NO, @"tint": @"#FFFFFF", @"tintOpacity": @0.1,
              @"note": @"", @"widgets": @{ @"battery": @{ @"on": @YES, @"size": @0, @"x": @0.3, @"y": @0.42 } } };
}

- (NSDictionary *)loadPreferences {
    NSDictionary *stored = [NSDictionary dictionaryWithContentsOfFile:HLXPreferencesPath];
    return [stored isKindOfClass:[NSDictionary class]] ? stored : @{};
}

- (BOOL)flag:(NSString *)key {
    id value = [self loadPreferences][key];
    return value ? [value boolValue] : YES;
}

- (NSArray *)profiles {
    NSArray *list = [self loadPreferences][@"profiles"];
    return ([list isKindOfClass:[NSArray class]] && list.count) ? list : @[[HLXPreferences defaultProfile]];
}

- (NSInteger)activeIndex {
    NSInteger i = [[self loadPreferences][@"active"] integerValue];
    return MAX(0, MIN(i, (NSInteger)[self profiles].count - 1));
}

- (NSDictionary *)profile {
    NSMutableDictionary *merged = [[HLXPreferences defaultProfile] mutableCopy];
    [merged addEntriesFromDictionary:[self profiles][[self activeIndex]]];
    return merged;
}

- (void)write:(NSDictionary *)root {
    [root writeToFile:HLXPreferencesPath atomically:YES];
    notify_post("com.helix.project.changed");
}

- (void)setGlobal:(id)value forKey:(NSString *)key {
    NSMutableDictionary *root = [[self loadPreferences] mutableCopy];
    root[key] = value;
    [self write:root];
}

- (void)saveProfiles:(NSArray *)list active:(NSInteger)active {
    NSMutableDictionary *root = [[self loadPreferences] mutableCopy];
    root[@"profiles"] = list;
    root[@"active"] = @(active);
    [self write:root];
}

- (void)replaceProfile:(NSDictionary *)profile {
    NSMutableArray *list = [[self profiles] mutableCopy];
    NSInteger i = [self activeIndex];
    list[i] = profile;
    [self saveProfiles:list active:i];
}

- (void)setProfileValue:(id)value forKey:(NSString *)key {
    NSMutableDictionary *p = [[self profile] mutableCopy];
    p[key] = value;
    [self replaceProfile:p];
}

- (void)addProfile:(NSDictionary *)base name:(NSString *)name {
    NSMutableDictionary *p = [base mutableCopy];
    p[@"name"] = name;
    NSMutableArray *list = [[self profiles] mutableCopy];
    [list addObject:p];
    [self saveProfiles:list active:list.count - 1];
}

- (void)duplicateProfile {
    [self addProfile:[self profile] name:[[self profile][@"name"] stringByAppendingString:@" copy"]];
}

- (void)newProfile {
    [self addProfile:[HLXPreferences defaultProfile]
                name:[NSString stringWithFormat:@"Profile %lu", (unsigned long)[self profiles].count + 1]];
}

- (void)deleteProfile {
    NSMutableArray *list = [[self profiles] mutableCopy];
    if (list.count < 2) return;
    [list removeObjectAtIndex:[self activeIndex]];
    [self saveProfiles:list active:0];
}

+ (UIColor *)colorFromHex:(NSString *)hex fallback:(UIColor *)fallback {
    if (![hex isKindOfClass:[NSString class]]) return fallback;
    NSString *s = [hex stringByReplacingOccurrencesOfString:@"#" withString:@""];
    unsigned int v = 0;
    if (s.length != 6 || ![[NSScanner scannerWithString:s] scanHexInt:&v]) return fallback;
    return [UIColor colorWithRed:((v >> 16) & 255) / 255.0 green:((v >> 8) & 255) / 255.0 blue:(v & 255) / 255.0 alpha:1];
}
@end
