#import "HLXBootstrap.h"
#import "../Storage/HLXPreferences.h"
#import <notify.h>

@implementation HLXBootstrap

+ (instancetype)sharedInstance {
    static HLXBootstrap *instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ instance = [[self alloc] init]; });
    return instance;
}

// Returns NO when Helix must stay out of SpringBoard.
- (BOOL)start {
    NSFileManager *fm = [NSFileManager defaultManager];
    [fm createDirectoryAtPath:HLXDirectory withIntermediateDirectories:YES attributes:nil error:nil];
    if ([fm fileExistsAtPath:[HLXDirectory stringByAppendingPathComponent:@"disable"]]) return NO;
    if (![[HLXPreferences sharedInstance] flag:@"enabled"]) return NO;

    // Crash guard: 3 launches in a row that did not survive 20 s turn Helix off.
    NSString *guard = [HLXDirectory stringByAppendingPathComponent:@"launches"];
    NSInteger count = [[NSString stringWithContentsOfFile:guard encoding:NSUTF8StringEncoding error:nil] integerValue];
    if (count >= 3) {
        NSLog(@"[Helix 2.0] Recovery mode: not loading.");
        return NO;
    }
    [[@(count + 1) stringValue] writeToFile:guard atomically:YES encoding:NSUTF8StringEncoding error:nil];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 20 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        [@"0" writeToFile:guard atomically:YES encoding:NSUTF8StringEncoding error:nil];
    });

    int token;
    notify_register_dispatch("com.helix.project.changed", &token, dispatch_get_main_queue(), ^(int t) {
        [[NSNotificationCenter defaultCenter] postNotificationName:HLXChangedNotification object:nil];
    });
    NSLog(@"[Helix 2.0] Loaded.");
    return YES;
}
@end
