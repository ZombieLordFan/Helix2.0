#import "HLXClockView.h"
#import "../Storage/HLXPreferences.h"
#import <objc/runtime.h>

static char HLXClockKey, HLXHiddenKey;

@implementation HLXClockView {
    UIView *_fill;
    CAGradientLayer *_gradient;
    UILabel *_time;
    UILabel *_date;
    NSTimer *_timer;
    NSDictionary *_profile;
}

// Draws over the stock date view using only public UIView behaviour.
+ (void)applyToDateView:(UIView *)dateView {
    HLXClockView *clock = objc_getAssociatedObject(dateView, &HLXClockKey);
    BOOL on = [[HLXPreferences sharedInstance] flag:@"clock"];
    if (!clock) {
        if (!on) return;
        clock = [[HLXClockView alloc] init];
        objc_setAssociatedObject(dateView, &HLXClockKey, clock, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [dateView addSubview:clock];
    }
    NSHashTable *hidden = objc_getAssociatedObject(dateView, &HLXHiddenKey);
    if (!hidden) {
        hidden = [NSHashTable weakObjectsHashTable];
        objc_setAssociatedObject(dateView, &HLXHiddenKey, hidden, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    if (on) {
        for (UIView *v in dateView.subviews) {
            if (v != clock && !v.hidden) { v.hidden = YES; [hidden addObject:v]; }
        }
        [clock layoutInWidth:dateView.bounds.size.width];
    } else {
        for (UIView *v in hidden) v.hidden = NO;
        [hidden removeAllObjects];
    }
    clock.hidden = !on;
}

- (instancetype)init {
    if ((self = [super initWithFrame:CGRectZero])) {
        self.userInteractionEnabled = NO;
        _date = [[UILabel alloc] init];
        _date.textAlignment = NSTextAlignmentCenter;
        _date.font = [UIFont systemFontOfSize:19 weight:UIFontWeightSemibold];
        _fill = [[UIView alloc] init];
        _gradient = [CAGradientLayer layer];
        [_fill.layer addSublayer:_gradient];
        _time = [[UILabel alloc] init];
        _time.textAlignment = NSTextAlignmentCenter;
        _time.adjustsFontSizeToFitWidth = YES;
        _fill.maskView = _time;
        [self addSubview:_date];
        [self addSubview:_fill];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(changed)
                                                     name:HLXChangedNotification object:nil];
    }
    return self;
}

- (void)changed { [self.superview setNeedsLayout]; }

- (void)didMoveToWindow {
    [super didMoveToWindow];
    [_timer invalidate];
    _timer = nil;
    if (!self.window) return;
    __weak HLXClockView *weakSelf = self;
    _timer = [NSTimer scheduledTimerWithTimeInterval:1 repeats:YES block:^(NSTimer *t) { [weakSelf tick]; }];
}

- (void)tick {
    NSDateFormatter *f = [[NSDateFormatter alloc] init];
    f.dateFormat = [_profile[@"use24"] boolValue] ? @"HH:mm" : @"h:mm";
    _time.text = [f stringFromDate:[NSDate date]];
    [f setLocalizedDateFormatFromTemplate:@"EEEEMMMMd"];
    _date.text = [f stringFromDate:[NSDate date]];
}

- (void)layoutInWidth:(CGFloat)width {
    _profile = [[HLXPreferences sharedInstance] profile];
    CGFloat size = [_profile[@"size"] doubleValue];
    NSArray *weights = @[@(UIFontWeightThin), @(UIFontWeightRegular), @(UIFontWeightSemibold), @(UIFontWeightHeavy)];
    NSArray *designs = @[UIFontDescriptorSystemDesignDefault, UIFontDescriptorSystemDesignRounded,
                         UIFontDescriptorSystemDesignSerif, UIFontDescriptorSystemDesignMonospaced];
    CGFloat weight = [weights[MIN((NSUInteger)[_profile[@"weight"] integerValue], 3u)] doubleValue];
    UIFont *base = [UIFont systemFontOfSize:size weight:weight];
    UIFontDescriptor *d = [base.fontDescriptor fontDescriptorWithDesign:designs[MIN((NSUInteger)[_profile[@"font"] integerValue], 3u)]];
    _time.font = d ? [UIFont fontWithDescriptor:d size:size] : base;
    _time.textColor = UIColor.blackColor;

    UIColor *c1 = [HLXPreferences colorFromHex:_profile[@"color"] fallback:UIColor.whiteColor];
    UIColor *c2 = [_profile[@"gradient"] boolValue]
        ? [HLXPreferences colorFromHex:_profile[@"color2"] fallback:c1] : c1;
    _gradient.colors = @[(id)c1.CGColor, (id)c2.CGColor];
    _date.textColor = c1;

    CGFloat sx = [_profile[@"scaleX"] doubleValue], sy = [_profile[@"scaleY"] doubleValue];
    CGFloat h = size * 1.2;
    _date.frame = CGRectMake(0, 0, width, 24);
    _fill.transform = CGAffineTransformIdentity;
    _fill.bounds = CGRectMake(0, 0, width, h);
    _fill.center = CGPointMake(width / 2, 24 + h * sy / 2);
    _fill.transform = CGAffineTransformMakeScale(sx, sy);
    _gradient.frame = _time.frame = _fill.bounds;
    self.frame = CGRectMake(0, 0, width, 24 + h * sy);
    [self tick];
}
@end
