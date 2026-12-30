#import <Foundation/Foundation.h>
#import "Core/HLXBootstrap.h"

%ctor {
    @autoreleasepool {
        [[HLXBootstrap sharedInstance] start];
    }
}
