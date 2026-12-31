#import <UIKit/UIKit.h>

@interface HLXGlassView : UIVisualEffectView
- (instancetype)initGlassWithFrame:(CGRect)frame;
- (void)applyProfile:(NSDictionary *)profile enabled:(BOOL)enabled;
@end
