THEOS_PACKAGE_SCHEME = rootless
TARGET := iphone:clang:16.5:15.0
ARCHS := arm64 arm64e
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME := HelixCore
HelixCore_FILES := Sources/Tweak.xm $(wildcard Sources/*/*.m)
HelixCore_CFLAGS := -fobjc-arc -Wall -Wno-deprecated-declarations
HelixCore_FRAMEWORKS := Foundation UIKit QuartzCore CoreGraphics

BUNDLE_NAME := HelixPrefs
HelixPrefs_FILES := Prefs/HLXRootListController.m Sources/Storage/HLXPreferences.m
HelixPrefs_CFLAGS := -fobjc-arc -Wall -Wno-deprecated-declarations
HelixPrefs_FRAMEWORKS := Foundation UIKit
HelixPrefs_PRIVATE_FRAMEWORKS := Preferences
HelixPrefs_INSTALL_PATH := /Library/PreferenceBundles
HelixPrefs_RESOURCE_FILES := Prefs/Info.plist

include $(THEOS_MAKE_PATH)/tweak.mk
include $(THEOS_MAKE_PATH)/bundle.mk
