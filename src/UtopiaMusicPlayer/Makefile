TARGET := iphone:clang:latest:12.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = UtopiaMusicPlayer

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = UtopiaMusicPlayer
UtopiaMusicPlayer_FILES = main.m Player.m Jellyfin.m Library.m UI.m Settings.m Stats.m Equalizer.m Lyrics.m Playlists.m Downloads.m ThemeFX.m PlaylistFiles.m OnlineInfo.m LastFM.m
UtopiaMusicPlayer_FRAMEWORKS = UIKit Foundation CoreFoundation CoreGraphics QuartzCore ImageIO AVFoundation MediaPlayer CoreMedia AudioToolbox MediaToolbox
UtopiaMusicPlayer_CFLAGS = -fobjc-arc -fno-autolink -Wno-error   # newer Xcode compilers turn some warnings into errors; keep them as warnings
# Last.fm API key and secret, from the environment (GitHub secrets in release builds). Empty = no Last.fm option.
UtopiaMusicPlayer_CFLAGS += -DLASTFM_KEY='"$(LASTFM_KEY)"' -DLASTFM_SECRET='"$(LASTFM_SECRET)"'
UtopiaMusicPlayer_CODESIGN_FLAGS = -Sentitlements.plist

include $(THEOS_MAKE_PATH)/application.mk

# dpkg refuses maintainer scripts whose permissions are not 0555-0775 (files copied from Windows are often 0777).
before-package::
	chmod 0755 $(THEOS_STAGING_DIR)/DEBIAN/postinst
