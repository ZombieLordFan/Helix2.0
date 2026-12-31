#import "HLXGlassView.h"
#import "../Storage/HLXPreferences.h"

@implementation HLXGlassView {
    UIView *_tint;
    CAGradientLayer *_shine;
}

// Not named initWithFrame:, which initWithEffect: may call internally.
- (instancetype)initGlassWithFrame:(CGRect)frame {
    if ((self = [super initWithEffect:nil])) {
        self.frame = frame;
        self.layer.cornerRadius = 22;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.clipsToBounds = YES;
        _tint = [[UIView alloc] init];
        [self.contentView addSubview:_tint];
        _shine = [CAGradientLayer layer];
        _shine.colors = @[(id)[UIColor colorWithWhite:1 alpha:0.28].CGColor,
                          (id)[UIColor colorWithWhite:1 alpha:0.02].CGColor,
                          (id)[UIColor colorWithWhite:1 alpha:0.10].CGColor];
        [self.contentView.layer addSublayer:_shine];
    }
    return self;
}

- (void)applyProfile:(NSDictionary *)profile enabled:(BOOL)enabled {
    self.effect = enabled ? [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial] : nil;
    _tint.backgroundColor = [[HLXPreferences colorFromHex:profile[@"tint"] fallback:UIColor.whiteColor]
                             colorWithAlphaComponent:[profile[@"tintOpacity"] doubleValue]];
    _tint.hidden = _shine.hidden = !enabled;
    self.layer.borderWidth = enabled ? 0.7 : 0;
    self.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.35].CGColor;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    _tint.frame = _shine.frame = self.bounds;
}
@end
