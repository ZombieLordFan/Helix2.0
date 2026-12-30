TARGET := iphone:clang:latest:15.0
ARCHS := arm64 arm64e

include $(THEOS)/makefiles/common.mk

TWEAK_NAME := HelixCore

HelixCore_FILES := Sources/Tweak.xm \
                   Sources/Core/HLXBootstrap.m \
                   Sources/Storage/HLXPreferences.m

HelixCore_CFLAGS := -fobjc-arc -Wall
HelixCore_FRAMEWORKS := Foundation UIKit
HelixCore_PRIVATE_FRAMEWORKS :=

include $(THEOS_MAKE_PATH)/tweak.mk

after-install::
	@echo "Helix 2.0 installed. Phase 1 is a diagnostic skeleton only."
