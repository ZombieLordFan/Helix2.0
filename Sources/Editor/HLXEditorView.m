#import "HLXEditorView.h"
#import "../Storage/HLXPreferences.h"
#import "../Widgets/HLXWidgetView.h"

// Bottom sheet. Changes are saved live so the clock previews them; Cancel restores the snapshot.
@implementation HLXEditorView {
    NSDictionary *_snapshot;
    NSInteger _snapshotIndex;
    UIStackView *_stack;
}

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.backgroundColor = [UIColor colorWithWhite:0.08 alpha:0.92];
        self.layer.cornerRadius = 28;
        self.clipsToBounds = YES;
        UIScrollView *scroll = [[UIScrollView alloc] initWithFrame:self.bounds];
        _stack = [[UIStackView alloc] initWithFrame:CGRectZero];
        _stack.axis = UILayoutConstraintAxisVertical;
        _stack.spacing = 12;
        _stack.translatesAutoresizingMaskIntoConstraints = NO;
        [scroll addSubview:_stack];
        [self addSubview:scroll];
        [NSLayoutConstraint activateConstraints:@[
            [_stack.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:16],
            [_stack.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-40],
            [_stack.leadingAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.leadingAnchor constant:18],
            [_stack.widthAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.widthAnchor constant:-36]]];
        [self takeSnapshot];
        [self rebuild];
    }
    return self;
}

- (void)takeSnapshot {
    _snapshot = [[HLXPreferences sharedInstance] profile];
    _snapshotIndex = [[HLXPreferences sharedInstance] activeIndex];
}

- (UIButton *)button:(NSString *)title action:(void (^)(void))action {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem primaryAction:
                   [UIAction actionWithTitle:title image:nil identifier:nil handler:^(UIAction *a) { action(); }]];
    [b.heightAnchor constraintEqualToConstant:36].active = YES;
    return b;
}

- (void)row:(NSArray *)views {
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:views];
    row.distribution = UIStackViewDistributionFillEqually;
    row.spacing = 8;
    [_stack addArrangedSubview:row];
}

- (void)title:(NSString *)text {
    UILabel *l = [[UILabel alloc] init];
    l.text = text;
    l.textColor = UIColor.lightGrayColor;
    l.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    [_stack addArrangedSubview:l];
}

- (void)slider:(NSString *)name key:(NSString *)key min:(float)min max:(float)max {
    [self title:name];
    UISlider *s = [[UISlider alloc] init];
    s.minimumValue = min;
    s.maximumValue = max;
    s.value = [[[HLXPreferences sharedInstance] profile][key] floatValue];
    __weak UISlider *weak = s;
    [s addAction:[UIAction actionWithHandler:^(UIAction *a) {
        [[HLXPreferences sharedInstance] setProfileValue:@(weak.value) forKey:key];
    }] forControlEvents:UIControlEventValueChanged];
    [_stack addArrangedSubview:s];
}

- (void)segments:(NSArray *)items key:(NSString *)key {
    UISegmentedControl *c = [[UISegmentedControl alloc] initWithItems:items];
    c.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    c.selectedSegmentIndex = [[[HLXPreferences sharedInstance] profile][key] integerValue];
    __weak UISegmentedControl *weak = c;
    [c addAction:[UIAction actionWithHandler:^(UIAction *a) {
        [[HLXPreferences sharedInstance] setProfileValue:@(weak.selectedSegmentIndex) forKey:key];
    }] forControlEvents:UIControlEventValueChanged];
    [_stack addArrangedSubview:c];
}

- (void)widget:(NSString *)kind {
    HLXPreferences *prefs = [HLXPreferences sharedInstance];
    NSMutableDictionary *all = [[prefs profile][@"widgets"] mutableCopy];
    NSMutableDictionary *w = [all[kind] mutableCopy] ?: [@{ @"on": @NO, @"size": @0, @"x": @0.5, @"y": @0.55 } mutableCopy];
    NSInteger state = [w[@"on"] boolValue] ? [w[@"size"] integerValue] + 1 : 0;
    NSString *label = @[@"Off", @"Small", @"Medium", @"Large"][MIN(state, 3)];
    __weak HLXEditorView *weakSelf = self;
    [self row:@[[self button:[NSString stringWithFormat:@"%@: %@", kind.capitalizedString, label] action:^{
        NSInteger next = (state + 1) % 4;
        w[@"on"] = @(next > 0);
        w[@"size"] = @(MAX(next - 1, 0));
        all[kind] = w;
        [prefs setProfileValue:all forKey:@"widgets"];
        [weakSelf rebuild];
    }]]];
}

- (void)rebuild {
    for (UIView *v in _stack.arrangedSubviews) [v removeFromSuperview];
    HLXPreferences *prefs = [HLXPreferences sharedInstance];
    __weak HLXEditorView *weakSelf = self;
    void (^close)(void) = ^{ if (weakSelf.onClose) weakSelf.onClose(); };

    [self row:@[[self button:@"Cancel" action:^{ [weakSelf cancel]; close(); }],
                [self button:@"Save" action:close]]];

    UIScrollView *carousel = [[UIScrollView alloc] init];
    [carousel.heightAnchor constraintEqualToConstant:40].active = YES;
    CGFloat x = 0;
    NSInteger i = 0;
    for (NSDictionary *p in [prefs profiles]) {
        NSInteger index = i++;
        NSString *name = index == [prefs activeIndex] ? [@"✓ " stringByAppendingString:p[@"name"]] : p[@"name"];
        UIButton *b = [self button:name action:^{
            [prefs setGlobal:@(index) forKey:@"active"];
            [weakSelf takeSnapshot];
            [weakSelf rebuild];
        }];
        b.translatesAutoresizingMaskIntoConstraints = YES;
        b.frame = CGRectMake(x, 0, 120, 36);
        [carousel addSubview:b];
        x += 128;
    }
    carousel.contentSize = CGSizeMake(x, 36);
    [_stack addArrangedSubview:carousel];
    [self row:@[[self button:@"New" action:^{ [prefs newProfile]; [weakSelf takeSnapshot]; [weakSelf rebuild]; }],
                [self button:@"Duplicate" action:^{ [prefs duplicateProfile]; [weakSelf takeSnapshot]; [weakSelf rebuild]; }]]];

    [self title:@"FONT AND WEIGHT"];
    [self segments:@[@"System", @"Round", @"Serif", @"Mono"] key:@"font"];
    [self segments:@[@"Thin", @"Regular", @"Bold", @"Heavy"] key:@"weight"];
    [self slider:@"SIZE" key:@"size" min:56 max:110];
    [self slider:@"WIDTH" key:@"scaleX" min:0.7 max:1.3];
    [self slider:@"HEIGHT" key:@"scaleY" min:0.8 max:2.2];

    [self title:@"COLOR"];
    NSMutableArray *swatches = [NSMutableArray array];
    for (NSString *hex in @[@"#FFFFFF", @"#FF6B6B", @"#FFD166", @"#7BE495", @"#7FD4FF", @"#C7A6FF"]) {
        UIButton *b = [self button:@"●" action:^{ [prefs setProfileValue:hex forKey:@"color"]; }];
        b.tintColor = [HLXPreferences colorFromHex:hex fallback:UIColor.whiteColor];
        [swatches addObject:b];
    }
    [self row:swatches];
    [self row:@[[self button:@"Gradient on/off" action:^{
        [prefs setProfileValue:@(![[prefs profile][@"gradient"] boolValue]) forKey:@"gradient"];
    }]]];

    [self title:@"WIDGETS (tap to change size, drag to move)"];
    for (NSString *kind in [HLXWidgetView kinds]) [self widget:kind];
}

- (void)cancel {
    HLXPreferences *prefs = [HLXPreferences sharedInstance];
    [prefs setGlobal:@(_snapshotIndex) forKey:@"active"];
    [prefs replaceProfile:_snapshot];
}
@end
