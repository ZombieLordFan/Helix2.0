#import "HLXLockController.h"
#import "../Storage/HLXPreferences.h"
#import "../Widgets/HLXWidgetView.h"
#import "../Editor/HLXEditorView.h"
#import <objc/runtime.h>

static char HLXControllerKey;

@protocol HLXAuthentication
- (BOOL)isAuthenticated;
@end

// Same rule as a real iPhone: customizing needs Face ID or the passcode first.
// If the check is unavailable, the answer is NO and the editor stays closed.
static BOOL HLXAuthenticated(void) {
    id<HLXAuthentication> auth = nil;
    @try {
        auth = [UIApplication.sharedApplication valueForKey:@"authenticationController"];
    } @catch (NSException *e) {
        return NO;
    }
    return [(id)auth respondsToSelector:@selector(isAuthenticated)] && [auth isAuthenticated];
}

@interface HLXPassthroughView : UIView
@end
@implementation HLXPassthroughView
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];
    return hit == self ? nil : hit;
}
@end

@implementation HLXLockController {
    __weak UIViewController *_host;
    UIImageView *_wallpaper;
    HLXPassthroughView *_canvas;
    HLXEditorView *_editor;
    NSTimer *_timer;
}

+ (instancetype)attachedTo:(UIViewController *)controller {
    HLXLockController *c = objc_getAssociatedObject(controller, &HLXControllerKey);
    if (!c) {
        c = [[HLXLockController alloc] initWithHost:controller];
        objc_setAssociatedObject(controller, &HLXControllerKey, c, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return c;
}

- (instancetype)initWithHost:(UIViewController *)host {
    if ((self = [super init])) {
        _host = host;
        _wallpaper = [[UIImageView alloc] initWithFrame:host.view.bounds];
        _wallpaper.contentMode = UIViewContentModeScaleAspectFill;
        _wallpaper.clipsToBounds = YES;
        _wallpaper.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [host.view insertSubview:_wallpaper atIndex:0];
        _canvas = [[HLXPassthroughView alloc] initWithFrame:host.view.bounds];
        _canvas.autoresizingMask = _wallpaper.autoresizingMask;
        [host.view addSubview:_canvas];
        UILongPressGestureRecognizer *press = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(pressed:)];
        press.minimumPressDuration = 0.8;
        press.cancelsTouchesInView = NO;
        [host.view addGestureRecognizer:press];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(changed)
                                                     name:HLXChangedNotification object:nil];
    }
    return self;
}

- (void)start {
    [self reload];
    [_timer invalidate];
    __weak HLXLockController *weakSelf = self;
    _timer = [NSTimer scheduledTimerWithTimeInterval:30 repeats:YES block:^(NSTimer *t) { [weakSelf reload]; }];
}

- (void)stop {
    [_timer invalidate];
    _timer = nil;
    [self closeEditor];
}

// Slider drags post many changes, so do not rebuild while the editor is only changing the clock.
- (void)changed {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(reload) object:nil];
    [self performSelector:@selector(reload) withObject:nil afterDelay:0.15];
}

- (void)reload {
    if (_editor && !HLXAuthenticated()) { [self closeEditor]; return; }
    HLXPreferences *prefs = [HLXPreferences sharedInstance];
    NSDictionary *profile = [prefs profile];
    NSString *path = profile[@"wallpaper"];
    _wallpaper.image = ([prefs flag:@"wallpaper"] && path) ? [UIImage imageWithContentsOfFile:path] : nil;

    for (UIView *v in _canvas.subviews) [v removeFromSuperview];
    if (![prefs flag:@"widgets"]) return;
    CGSize screen = _canvas.bounds.size;
    for (NSString *kind in [HLXWidgetView kinds]) {
        NSDictionary *w = profile[@"widgets"][kind];
        if (![w[@"on"] boolValue]) continue;
        HLXWidgetView *view = [[HLXWidgetView alloc] initWithKind:kind size:[w[@"size"] integerValue]];
        view.center = CGPointMake([w[@"x"] doubleValue] * screen.width, [w[@"y"] doubleValue] * screen.height);
        [view applyProfile:profile enabled:[prefs flag:@"glass"]];
        [view refresh:profile];
        view.userInteractionEnabled = _editor != nil;
        [view addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(dragged:)]];
        [_canvas addSubview:view];
    }
}

- (void)dragged:(UIPanGestureRecognizer *)pan {
    HLXWidgetView *view = (HLXWidgetView *)pan.view;
    CGPoint t = [pan translationInView:_canvas];
    view.center = CGPointMake(view.center.x + t.x, view.center.y + t.y);
    [pan setTranslation:CGPointZero inView:_canvas];
    if (pan.state != UIGestureRecognizerStateEnded) return;
    HLXPreferences *prefs = [HLXPreferences sharedInstance];
    NSMutableDictionary *all = [[prefs profile][@"widgets"] mutableCopy];
    NSMutableDictionary *w = [all[view.kind] mutableCopy];
    w[@"x"] = @(MIN(MAX(view.center.x / _canvas.bounds.size.width, 0.1), 0.9));
    w[@"y"] = @(MIN(MAX(view.center.y / _canvas.bounds.size.height, 0.05), 0.95));
    all[view.kind] = w;
    [prefs setProfileValue:all forKey:@"widgets"];
}

- (void)pressed:(UILongPressGestureRecognizer *)press {
    if (press.state != UIGestureRecognizerStateBegan || _editor) return;
    if (![[HLXPreferences sharedInstance] flag:@"editor"]) return;
    if (!HLXAuthenticated()) return;
    CGRect b = _host.view.bounds;
    _editor = [[HLXEditorView alloc] initWithFrame:CGRectMake(0, b.size.height * 0.48, b.size.width, b.size.height * 0.52)];
    __weak HLXLockController *weakSelf = self;
    _editor.onClose = ^{ [weakSelf closeEditor]; };
    [_host.view addSubview:_editor];
    [self reload];
}

- (void)closeEditor {
    if (!_editor) return;
    [_editor removeFromSuperview];
    _editor = nil;
    [self reload];
}
@end
