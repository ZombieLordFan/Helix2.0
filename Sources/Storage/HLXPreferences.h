#import <UIKit/UIKit.h>

extern NSString * const HLXDirectory;
extern NSString * const HLXChangedNotification;

@interface HLXPreferences : NSObject
+ (instancetype)sharedInstance;
- (NSDictionary *)loadPreferences;
- (BOOL)flag:(NSString *)key;
- (NSArray *)profiles;
- (NSInteger)activeIndex;
- (NSDictionary *)profile;
- (void)setGlobal:(id)value forKey:(NSString *)key;
- (void)setProfileValue:(id)value forKey:(NSString *)key;
- (void)replaceProfile:(NSDictionary *)profile;
- (void)duplicateProfile;
- (void)newProfile;
- (void)deleteProfile;
+ (UIColor *)colorFromHex:(NSString *)hex fallback:(UIColor *)fallback;
@end
