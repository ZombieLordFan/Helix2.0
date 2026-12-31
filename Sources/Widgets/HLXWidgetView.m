#import "HLXWidgetView.h"
#import "../Storage/HLXPreferences.h"
#import <mach/mach.h>

static NSString *HLXWeatherText;
static NSDate *HLXWeatherDate;

@implementation HLXWidgetView {
    UILabel *_label;
    UIImageView *_image;
}

+ (NSArray<NSString *> *)kinds {
    return @[@"battery", @"weather", @"calendar", @"storage", @"memory", @"photo", @"note"];
}

- (instancetype)initWithKind:(NSString *)kind size:(NSInteger)size {
    CGSize s = size == 2 ? CGSizeMake(170, 170) : size == 1 ? CGSizeMake(170, 80) : CGSizeMake(80, 80);
    if ((self = [super initGlassWithFrame:CGRectMake(0, 0, s.width, s.height)])) {
        _kind = [kind copy];
        _image = [[UIImageView alloc] initWithFrame:self.bounds];
        _image.contentMode = UIViewContentModeScaleAspectFill;
        _image.clipsToBounds = YES;
        _label = [[UILabel alloc] initWithFrame:CGRectInset(self.bounds, 6, 6)];
        _label.numberOfLines = 0;
        _label.textAlignment = NSTextAlignmentCenter;
        _label.textColor = UIColor.whiteColor;
        _label.adjustsFontSizeToFitWidth = YES;
        _label.font = [UIFont systemFontOfSize:size == 2 ? 20 : 14 weight:UIFontWeightSemibold];
        [self.contentView addSubview:_image];
        [self.contentView addSubview:_label];
    }
    return self;
}

- (void)refresh:(NSDictionary *)profile {
    if ([_kind isEqualToString:@"battery"]) {
        UIDevice.currentDevice.batteryMonitoringEnabled = YES;
        float level = UIDevice.currentDevice.batteryLevel;
        _label.text = level < 0 ? @"Battery\n--" : [NSString stringWithFormat:@"Battery\n%.0f%%", level * 100];
    } else if ([_kind isEqualToString:@"calendar"]) {
        NSDateFormatter *f = [[NSDateFormatter alloc] init];
        f.dateFormat = @"EEE\nd\nMMM";
        _label.text = [f stringFromDate:[NSDate date]];
    } else if ([_kind isEqualToString:@"storage"]) {
        NSDictionary *a = [[NSFileManager defaultManager] attributesOfFileSystemForPath:@"/var/mobile" error:nil];
        _label.text = [NSString stringWithFormat:@"Free\n%.0f GB", [a[NSFileSystemFreeSize] doubleValue] / 1e9];
    } else if ([_kind isEqualToString:@"memory"]) {
        vm_statistics64_data_t stats;
        mach_msg_type_number_t count = HOST_VM_INFO64_COUNT;
        if (host_statistics64(mach_host_self(), HOST_VM_INFO64, (host_info64_t)&stats, &count) == KERN_SUCCESS) {
            double bytes = (double)(stats.free_count + stats.inactive_count) * vm_kernel_page_size;
            _label.text = [NSString stringWithFormat:@"RAM free\n%.1f GB", bytes / 1e9];
        }
    } else if ([_kind isEqualToString:@"note"]) {
        NSString *note = profile[@"note"];
        _label.text = note.length ? note : @"Add a note\nin Settings";
    } else if ([_kind isEqualToString:@"photo"]) {
        NSString *path = profile[@"photo"];
        _image.image = path ? [UIImage imageWithContentsOfFile:path] : nil;
        _label.text = _image.image ? nil : @"Pick a photo\nin Settings";
    } else if ([_kind isEqualToString:@"weather"]) {
        [self refreshWeather];
    }
}

// Sends the coordinates typed in Settings to open-meteo.com, at most every 30 minutes.
- (void)refreshWeather {
    NSDictionary *prefs = [[HLXPreferences sharedInstance] loadPreferences];
    NSString *lat = prefs[@"latitude"], *lon = prefs[@"longitude"];
    if (!lat.length || !lon.length) { _label.text = @"Set location\nin Settings"; return; }
    _label.text = HLXWeatherText ?: @"Weather\n...";
    if (HLXWeatherDate && -HLXWeatherDate.timeIntervalSinceNow < 1800) return;
    HLXWeatherDate = [NSDate date];
    BOOL fahrenheit = [prefs[@"fahrenheit"] boolValue];
    NSURLComponents *c = [NSURLComponents componentsWithString:@"https://api.open-meteo.com/v1/forecast"];
    c.queryItems = @[[NSURLQueryItem queryItemWithName:@"latitude" value:lat],
                     [NSURLQueryItem queryItemWithName:@"longitude" value:lon],
                     [NSURLQueryItem queryItemWithName:@"current_weather" value:@"true"],
                     [NSURLQueryItem queryItemWithName:@"temperature_unit" value:fahrenheit ? @"fahrenheit" : @"celsius"]];
    __weak UILabel *label = _label;
    [[NSURLSession.sharedSession dataTaskWithURL:c.URL completionHandler:^(NSData *data, NSURLResponse *r, NSError *e) {
        NSDictionary *json = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
        if (![json isKindOfClass:[NSDictionary class]]) return;
        NSNumber *temp = json[@"current_weather"][@"temperature"];
        if (!temp) return;
        dispatch_async(dispatch_get_main_queue(), ^{
            HLXWeatherText = [NSString stringWithFormat:@"Weather\n%.0f°", temp.doubleValue];
            label.text = HLXWeatherText;
        });
    }] resume];
}
@end
