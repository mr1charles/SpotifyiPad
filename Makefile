export THEOS ?= $(HOME)/theos
THEOS_PACKAGE_SCHEME = rootless
TARGET = iphone:clang:16.5:15.0
ARCHS = arm64 arm64e
export TARGET_CC = $(CURDIR)/tools/cc
export TARGET_CXX = $(CURDIR)/tools/cxx
export TARGET_LD = $(THEOS)/toolchain/linux/iphone/bin/clang
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = SpotifyiPad
SpotifyiPad_FILES = Sources/Tweak.x Sources/Inspector.m Sources/Sidebar.m Sources/Touch.m
SpotifyiPad_FRAMEWORKS = UIKit Foundation
SpotifyiPad_CFLAGS = -fobjc-arc -Wno-deprecated-declarations -Wno-unguarded-availability-new -Wno-arc-performSelector-leaks
include $(THEOS_MAKE_PATH)/tweak.mk
