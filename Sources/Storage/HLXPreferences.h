#import <Foundation/Foundation.h>

@interface HLXPreferences : NSObject
+ (instancetype)sharedInstance;
- (NSDictionary *)loadPreferences;
@end
