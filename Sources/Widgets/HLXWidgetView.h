#import "../Glass/HLXGlassView.h"

@interface HLXWidgetView : HLXGlassView
@property (nonatomic, copy, readonly) NSString *kind;
+ (NSArray<NSString *> *)kinds;
- (instancetype)initWithKind:(NSString *)kind size:(NSInteger)size;
- (void)refresh:(NSDictionary *)profile;
@end
