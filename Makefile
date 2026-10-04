THEOS_PACKAGE_SCHEME = rootless
TARGET := iphone:clang:14.5:15.0
ARCHS = arm64 arm64e
INSTALL_TARGET_PROCESSES = Weather

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = WeatherPlus15
WeatherPlus15_FILES = $(shell find Sources/WeatherPlus15 -name '*.swift') $(shell find Sources/WeatherPlus15C -name '*.m' -o -name '*.c' -o -name '*.mm' -o -name '*.cpp')
WeatherPlus15_SWIFTFLAGS = -ISources/WeatherPlus15C/include
WeatherPlus15_CFLAGS = -fobjc-arc -ISources/WeatherPlus15C/include

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += WPPPref
include $(THEOS_MAKE_PATH)/aggregate.mk