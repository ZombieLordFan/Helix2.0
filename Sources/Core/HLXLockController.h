#import <UIKit/UIKit.h>

@interface HLXLockController : NSObject
+ (instancetype)attachedTo:(UIViewController *)controller;
- (void)start;
- (void)stop;
@end
