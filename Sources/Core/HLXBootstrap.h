#import <Foundation/Foundation.h>

@interface HLXBootstrap : NSObject
+ (instancetype)sharedInstance;
- (void)start;
@end
