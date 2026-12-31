#import <Foundation/Foundation.h>

@interface HLXBootstrap : NSObject
+ (instancetype)sharedInstance;
- (BOOL)start;
@end
