THEOS_PACKAGE_SCHEME = rootless
TARGET := iphone:clang:14.5:15.0
ARCHS = arm64 arm64e

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = WPPPref
WPPPref_FILES = WPPRootListController.m
WPPPref_FRAMEWORKS = UIKit
WPPPref_PRIVATE_FRAMEWORKS = Preferences
WPPPref_INSTALL_PATH = /Library/PreferenceBundles
WPPPref_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/bundle.mk

# LỆNH ÉP SAO CHÉP BIỂN HIỆU (ENTRY.PLIST)
internal-stage::
	$(ECHO_NOTHING)mkdir -p $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences$(ECHO_END)
	$(ECHO_NOTHING)cp entry.plist $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences/WPPPref.plist$(ECHO_END)