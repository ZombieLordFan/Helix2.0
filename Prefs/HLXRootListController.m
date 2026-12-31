#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#import "../Sources/Storage/HLXPreferences.h"

@interface HLXRootListController : PSListController <UIImagePickerControllerDelegate, UINavigationControllerDelegate>
@end

@implementation HLXRootListController {
    NSString *_imageKey;
}

- (PSSpecifier *)row:(NSString *)name key:(NSString *)key cell:(PSCellType)cell profile:(BOOL)profile {
    PSSpecifier *s = [PSSpecifier preferenceSpecifierNamed:name target:self set:@selector(write:specifier:)
                                                       get:@selector(read:) detail:Nil cell:cell edit:Nil];
    [s setProperty:key forKey:@"key"];
    [s setProperty:@(profile) forKey:@"profile"];
    return s;
}

- (PSSpecifier *)button:(NSString *)name action:(SEL)action {
    PSSpecifier *s = [PSSpecifier preferenceSpecifierNamed:name target:self set:NULL get:NULL
                                                    detail:Nil cell:PSButtonCell edit:Nil];
    s.buttonAction = action;
    return s;
}

- (id)read:(PSSpecifier *)s {
    HLXPreferences *prefs = [HLXPreferences sharedInstance];
    NSString *key = [s propertyForKey:@"key"];
    if ([[s propertyForKey:@"profile"] boolValue]) return [prefs profile][key];
    if ([key isEqualToString:@"active"]) return @([prefs activeIndex]);
    id value = [prefs loadPreferences][key];
    return value ?: (s.cellType == PSSwitchCell ? (id)@(![key isEqualToString:@"fahrenheit"]) : (id)@"");
}

- (void)write:(id)value specifier:(PSSpecifier *)s {
    HLXPreferences *prefs = [HLXPreferences sharedInstance];
    NSString *key = [s propertyForKey:@"key"];
    if ([[s propertyForKey:@"profile"] boolValue]) [prefs setProfileValue:value forKey:key];
    else [prefs setGlobal:value forKey:key];
    if ([key isEqualToString:@"active"]) [self reloadSpecifiers];
}

- (NSMutableArray *)specifiers {
    if (_specifiers) return _specifiers;
    NSMutableArray *a = [NSMutableArray array];
    void (^group)(NSString *) = ^(NSString *n) { [a addObject:[PSSpecifier groupSpecifierWithName:n]]; };

    group(@"Features");
    for (NSArray *t in @[@[@"Enable Helix", @"enabled"], @[@"Clock", @"clock"], @[@"Widgets", @"widgets"],
                         @[@"Glass", @"glass"], @[@"Wallpaper", @"wallpaper"], @[@"Long-press editor", @"editor"]])
        [a addObject:[self row:t[0] key:t[1] cell:PSSwitchCell profile:NO]];

    group(@"Profile");
    NSMutableArray *values = [NSMutableArray array], *titles = [NSMutableArray array];
    for (NSDictionary *p in [[HLXPreferences sharedInstance] profiles]) {
        [values addObject:@(values.count)];
        [titles addObject:p[@"name"]];
    }
    PSSpecifier *active = [PSSpecifier preferenceSpecifierNamed:@"Active profile" target:self set:@selector(write:specifier:)
        get:@selector(read:) detail:NSClassFromString(@"PSListItemsController") cell:PSLinkListCell edit:Nil];
    [active setProperty:@"active" forKey:@"key"];
    [active setValues:values titles:titles];
    [a addObject:active];
    [a addObject:[self row:@"Name" key:@"name" cell:PSEditTextCell profile:YES]];
    [a addObject:[self button:@"New profile" action:@selector(newProfile)]];
    [a addObject:[self button:@"Duplicate profile" action:@selector(duplicateProfile)]];
    [a addObject:[self button:@"Delete profile" action:@selector(deleteProfile)]];
    [a addObject:[self button:@"Choose wallpaper" action:@selector(chooseWallpaper)]];
    [a addObject:[self button:@"Choose photo widget image" action:@selector(choosePhoto)]];

    group(@"Clock and appearance (colors are hex, like #7FD4FF)");
    [a addObject:[self row:@"24-hour" key:@"use24" cell:PSSwitchCell profile:YES]];
    [a addObject:[self row:@"Gradient" key:@"gradient" cell:PSSwitchCell profile:YES]];
    for (NSArray *t in @[@[@"Color", @"color"], @[@"Second color", @"color2"], @[@"Glass tint", @"tint"], @[@"Note", @"note"]])
        [a addObject:[self row:t[0] key:t[1] cell:PSEditTextCell profile:YES]];
    group(@"Glass opacity");
    PSSpecifier *opacity = [self row:@"Opacity" key:@"tintOpacity" cell:PSSliderCell profile:YES];
    [opacity setProperty:@0 forKey:@"min"];
    [opacity setProperty:@0.6 forKey:@"max"];
    [a addObject:opacity];

    group(@"Weather (sent to open-meteo.com)");
    [a addObject:[self row:@"Latitude" key:@"latitude" cell:PSEditTextCell profile:NO]];
    [a addObject:[self row:@"Longitude" key:@"longitude" cell:PSEditTextCell profile:NO]];
    [a addObject:[self row:@"Fahrenheit" key:@"fahrenheit" cell:PSSwitchCell profile:NO]];

    group(@"Recovery. Respring after turning Helix on or off.");
    [a addObject:[self button:@"Reset crash guard" action:@selector(resetGuard)]];
    _specifiers = a;
    return _specifiers;
}

- (void)newProfile { [[HLXPreferences sharedInstance] newProfile]; [self reloadSpecifiers]; }
- (void)duplicateProfile { [[HLXPreferences sharedInstance] duplicateProfile]; [self reloadSpecifiers]; }
- (void)deleteProfile { [[HLXPreferences sharedInstance] deleteProfile]; [self reloadSpecifiers]; }
- (void)resetGuard {
    [[NSFileManager defaultManager] removeItemAtPath:[HLXDirectory stringByAppendingPathComponent:@"launches"] error:nil];
}
- (void)chooseWallpaper { [self pick:@"wallpaper"]; }
- (void)choosePhoto { [self pick:@"photo"]; }

- (void)pick:(NSString *)key {
    _imageKey = key;
    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary *)info {
    UIImage *image = info[UIImagePickerControllerOriginalImage];
    [[NSFileManager defaultManager] createDirectoryAtPath:HLXDirectory withIntermediateDirectories:YES attributes:nil error:nil];
    NSString *path = [HLXDirectory stringByAppendingFormat:@"/%@.jpg", NSUUID.UUID.UUIDString];
    if ([UIImageJPEGRepresentation(image, 0.85) writeToFile:path atomically:YES])
        [[HLXPreferences sharedInstance] setProfileValue:path forKey:_imageKey];
    [picker dismissViewControllerAnimated:YES completion:nil];
}
@end
