#import <UIKit/UIKit.h>
#import "Core/HLXBootstrap.h"
#import "Core/HLXLockController.h"
#import "Clock/HLXClockView.h"

@interface SBFLockScreenDateView : UIView
@end
@interface CSCoverSheetViewController : UIViewController
@end

%group HLXClock
%hook SBFLockScreenDateView
- (void)layoutSubviews {
    %orig;
    [HLXClockView applyToDateView:self];
}
%end
%end

%group HLXCover
%hook CSCoverSheetViewController
- (void)viewWillAppear:(BOOL)animated {
    %orig;
    [[HLXLockController attachedTo:self] start];
}
- (void)viewDidDisappear:(BOOL)animated {
    %orig;
    [[HLXLockController attachedTo:self] stop];
}
%end
%end

%ctor {
    @autoreleasepool {
        if (![[HLXBootstrap sharedInstance] start]) return;
        // Each hook is enabled only if its class exists on this iOS version.
        if (%c(SBFLockScreenDateView)) { %init(HLXClock); }
        if (%c(CSCoverSheetViewController)) { %init(HLXCover); }
    }
}
