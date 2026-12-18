#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import <MediaPlayer/MediaPlayer.h>

#define ACCENT [Theme accent]
#define BG [Theme bg]
#define DIM [Theme dim]
#define RAD(x) ((x) * [Theme radius])   // corner radius, scaled by the theme (Windows 95 has none)

// Colors and shapes of the app. The choice is saved in Settings (key "theme"); changing it rebuilds the interface.
@interface Theme : NSObject
+ (NSArray<NSString *> *)names;
+ (NSInteger)index;
+ (UIColor *)bg;
+ (UIColor *)accent;
+ (UIColor *)dim;
+ (UIColor *)navTint;
+ (UIColor *)tabTint;
+ (CGFloat)radius;
+ (void)styleNavBar:(UINavigationBar *)b;
+ (void)styleTabBar:(UITabBar *)t;
@end

// The per-theme extras (ThemeFX.m): artwork backgrounds, typeface, row look, mini player surface, screen frame.
@interface Theme (FX)
+ (CGFloat)iconWeight;                 // icon line weight (1 = regular)
+ (BOOL)iconSharp;                      // square line ends and corners instead of round
+ (NSString *)iconEffect;               // @"" , @"glow" or @"pixel"
+ (NSString *)tileStyle;                // colored row tiles: @"grad", @"flat" or @"gloss"
+ (UIColor *)backgroundColor;          // BG, or the theme's artwork as a pattern (for views that do not scroll)
+ (BOOL)animates;                     // moving backgrounds on (Settings), and Reduce Motion / Low Power Mode off
+ (void)backdrop:(UITableView *)tv message:(UIView *)msg; // the theme background behind a table, kept across reloads
+ (UIView *)liveOverlay;              // just the theme's motion, see-through (Now Playing)
+ (UIView *)backgroundView;            // the artwork as a view that stays put behind a table's rows
+ (UIColor *)cellFill;                 // fill behind each row
+ (UIColor *)selection;                // row highlight
+ (UIColor *)separator;                // row separators
+ (UIFont *)fontSize:(CGFloat)size weight:(UIFontWeight)w;   // nil = system font
+ (void)dressNav:(UINavigationBar *)b;
+ (void)dressTabs:(UITabBar *)t;
+ (void)dressMini:(UIVisualEffectView *)m;
+ (void)dressWindow:(UIWindow *)w;
+ (UIImage *)previewForTheme:(NSInteger)i size:(CGSize)sz;   // a tiny picture of the app in theme i (safe off the main thread)
@end
NSDictionary *ThemeSpec(void);         // Settings.m: colors of the current theme
NSDictionary *ThemeSpecAt(NSInteger i); // ... or of theme i
#define ART [Theme backgroundColor]
void ThemeFontsEnable(void);          // ThemeFX.m: turn on themed fonts (called once Settings are loaded)

extern NSString *const PlayerChangedNotification;
extern NSString *const LibraryChangedNotification;
extern NSString *const PlaylistsChangedNotification;
extern NSString *const SettingsChangedNotification;
extern NSString *const LibrarySyncNotification;        // sync started / finished / failed (Settings shows the state)
extern NSString *const DownloadsChangedNotification;   // a download was queued, finished, failed or removed
extern NSString *const DownloadProgressNotification;   // about twice a second while something is downloading

NSString *FormatCount(NSInteger n); // 20000 -> "20,000"
NSString *FormatDuration(double secs); // 3725 -> "1h 2m"
NSString *FormatBytes(unsigned long long b); // 5242880 -> "5 MB"

// Quality choices used for both streaming and downloads. Index 0 is Original; the others are MP3-class bitrates the server converts to.
NSInteger QualityKbps(NSInteger index);         // 0 -> 0 (original), 1 -> 320, 2 -> 256, 3 -> 128
NSArray<NSString *> *QualityNames(void);        // @"Original", @"320 kbps", @"256 kbps", @"128 kbps"

#pragma mark - Model

@interface Track : NSObject
@property (nonatomic, copy) NSString *title, *artist, *album, *albumArtist, *key; // key identifies the album
@property (nonatomic, copy) NSString *itemId;   // Jellyfin item id (nil for on-device tracks)
@property (nonatomic, copy) NSString *artId;    // Jellyfin item whose Primary image is this track's cover (used for the offline artwork cache)
@property (nonatomic, copy) NSString *uid;      // "jf:<itemId>" or "lo:<persistentID>": stable id used by playlists and stats
@property (nonatomic) uint64_t persistentID;    // on-device tracks only (used to look up embedded lyrics)
@property (nonatomic, copy) NSString *quality;  // "FLAC 24/96", "MP3 320 kbps", or just the container ("M4A") until details load
@property (nonatomic) BOOL qualityFinal;        // quality came from the file's real codec info
@property (nonatomic, copy) NSString *hay;      // folded title+artist+album, built once so search over 20k songs stays instant
@property (nonatomic) NSInteger disc, number;
@property (nonatomic) NSInteger year;           // release year, 0 when unknown
@property (nonatomic) NSTimeInterval added;     // when it joined the library (seconds since 1970), 0 when unknown
@property (nonatomic) double duration;
@property (nonatomic, strong) NSURL *url, *artURL;
@property (nonatomic, strong) MPMediaItemArtwork *artwork;
@end

@interface Album : NSObject
@property (nonatomic, copy) NSString *title, *artist;
@property (nonatomic, strong) NSArray<Track *> *tracks;
@end

@interface Artist : NSObject
@property (nonatomic, copy) NSString *name;
@property (nonatomic, strong) NSArray<Album *> *albums;
@end

// Album covers and release years from the internet (iTunes Search, then Deezer), only for songs whose file and Jellyfin have none.
// Saved after the first lookup. Off when Settings > Albums > "Find missing covers online" is off.
@interface OnlineInfo : NSObject
+ (instancetype)shared;
+ (BOOL)enabled;
- (void)coverFor:(Track *)t px:(CGFloat)px done:(void (^)(UIImage *img))done;   // calls back on main, nil when none
- (NSInteger)cachedYearFor:(Track *)t;                                          // 0 when not looked up (yet)
- (void)yearFor:(Track *)t done:(void (^)(NSInteger year))done;                 // looks it up if needed; main
- (void)clear;
@end

@interface Art : NSObject
+ (void)image:(Track *)t size:(CGFloat)pt done:(void (^)(UIImage *))done; // cached, calls back on main
+ (UIImage *)placeholder;
+ (void)clearCache;   // memory + disk
@end

#pragma mark - Settings (NSUserDefaults wrapper)

// source: 0 on this device, 1 Jellyfin, 2 both combined
// albumView: 0 grid, 1 list, 2 cover flow
// albumSort: 0 by artist, 1 by title
@interface Settings : NSObject
+ (void)registerDefaults;
+ (NSInteger)intFor:(NSString *)key;
+ (void)setInt:(NSInteger)v for:(NSString *)key;   // posts SettingsChangedNotification (userInfo: key)
+ (BOOL)boolFor:(NSString *)key;
+ (void)setBool:(BOOL)v for:(NSString *)key;
@end

#pragma mark - Equalizer

#define EQ_BANDS 10
@interface Eq : NSObject
+ (instancetype)shared;
@property (nonatomic) BOOL enabled;
@property (nonatomic) float preamp;                 // dB, -12...+12
@property (nonatomic) NSInteger preset;             // index into +presetNames, or -1 for custom
@property (nonatomic, readonly) int version;        // bumps on every change so the audio thread rebuilds its filters
+ (NSArray<NSString *> *)presetNames;                // built-in presets, then your own
+ (NSInteger)builtInCount;                           // presets after this index are your own
- (void)savePresetNamed:(NSString *)name;            // saves the current bands + preamp (same name = replaced), and selects it
- (void)deletePreset:(NSInteger)i;                   // your own presets only
+ (float)frequency:(int)band;
- (float)gain:(int)band;
- (void)setGain:(float)db band:(int)band;           // marks the preset as custom
- (void)applyPreset:(NSInteger)i;
- (void)snapshotGains:(float *)gains preamp:(float *)preamp enabled:(BOOL *)enabled; // audio-thread safe copy
// Attaches the EQ tap to the item once its audio track has loaded. Safe to call for every item.
+ (void)attachToItem:(AVPlayerItem *)item asset:(AVURLAsset *)asset;   // does nothing while the EQ is off
@end

#pragma mark - Library

@interface Library : NSObject
+ (instancetype)shared;
@property (nonatomic, readonly) NSArray<Track *> *songs;
@property (nonatomic, readonly) NSArray<Album *> *albums;
@property (nonatomic, readonly) NSArray<Artist *> *artists;
@property (nonatomic, readonly) NSString *status;
@property (nonatomic, readonly) BOOL loaded;       // the first load since launch has finished (with songs or not)
@property (nonatomic, readonly) NSString *note;     // small hint shown in Settings (e.g. "Jellyfin isn't signed in")
@property (nonatomic, readonly) BOOL syncing;       // refreshing the Jellyfin list from the server right now
@property (nonatomic, readonly) NSTimeInterval lastSync; // seconds since 1970 of the last successful sync (0 = never)
- (void)reload;                                     // re-reads sources; uses the saved Jellyfin list (and syncs on launch when enabled)
- (void)syncNow;                                    // forces a fresh Jellyfin download + on-device re-scan
- (void)clearCache;                                 // forgets the saved Jellyfin list and artwork, then reloads (downloads are kept)
- (Track *)trackForUID:(NSString *)uid;
- (void)signInFrom:(UIViewController *)vc done:(void (^)(BOOL ok))done;
// Deletes songs from this iPod: synced songs are removed from the iPod's music library, Jellyfin songs only lose their download
// (nothing on the server is touched). done runs on main with how many were deleted and how many iOS refused.
- (void)deleteTracks:(NSArray<Track *> *)tracks done:(void (^)(NSInteger deleted, NSInteger failed))done;
@end

#pragma mark - Playback

@interface Player : NSObject
+ (instancetype)shared;
@property (nonatomic, readonly) Track *current;
@property (nonatomic, readonly) BOOL playing;
@property (nonatomic, readonly) double time, duration;
@property (nonatomic) BOOL shuffle, repeat;              // shuffle reorders Up Next (the playing song stays put); off puts the original order back
@property (nonatomic, readonly) NSArray<Track *> *upNext; // the songs after the current one, in the order they will play
@property (nonatomic) float speed;                        // 0.5 ... 2.0 (pitch is kept), remembered between launches
@property (nonatomic, readonly) NSTimeInterval sleepAt;   // when the sleep timer stops playback (seconds since 1970), 0 = off
@property (nonatomic) BOOL sleepAfterSong;                // stop when the current song ends
- (void)playQueue:(NSArray<Track *> *)q index:(NSInteger)i; // with Shuffle on, song i plays first and the rest are shuffled
- (void)shuffleQueue:(NSArray<Track *> *)q;              // turns Shuffle on and starts at a random song
- (void)toggle;
- (void)next;
- (void)previous;
- (void)seek:(double)t;
- (void)playNext:(NSArray<Track *> *)tracks;             // right after the current song
- (void)playLater:(NSArray<Track *> *)tracks;            // at the end of the queue
- (void)removeUpNextAt:(NSInteger)i;                     // i indexes upNext
- (void)moveUpNextFrom:(NSInteger)from to:(NSInteger)to;
- (void)jumpToUpNext:(NSInteger)i;
- (void)clearUpNext;
- (void)sleepIn:(NSTimeInterval)secs;                    // 0 turns the timer off
- (void)saveState;                                       // remembers the queue and position (also done by itself as you play)
- (BOOL)isFavorite:(Track *)t;
- (void)toggleFavorite:(Track *)t;
- (NSArray<NSString *> *)favoriteUIDs;                   // newest first
- (void)equalizerToggled;                                          // Eq calls this when it is turned on or off
@end

#pragma mark - Playlist files (M3U / M3U8, PLS, XSPF, WPL, ASX, iTunes / Music XML)

@interface PlaylistFiles : NSObject
// Reads a playlist file; the format comes from its contents. Returns lists of: name, entries (title, artist, album, path, dur).
// iTunes "Library.xml" can hold many lists. nil (and a message in err) when nothing could be read.
+ (NSArray<NSDictionary *> *)listsInData:(NSData *)data name:(NSString *)fileName error:(NSString **)err;
// Finds each entry in the library. Returns playlist items (uid, title, artist, album, dur) for the songs that were found.
+ (NSArray<NSDictionary *> *)match:(NSArray<NSDictionary *> *)entries songs:(NSArray<Track *> *)songs;
+ (NSString *)folder;   // Documents/Utopia/Playlists: playlist files put here can be imported from the Import menu
@end

#pragma mark - Jellyfin

@interface Jellyfin : NSObject
+ (instancetype)shared;
@property (nonatomic, readonly) BOOL loggedIn;
@property (nonatomic, readonly) NSString *server, *userName;
- (void)loginServer:(NSString *)server user:(NSString *)u pass:(NSString *)p done:(void (^)(NSString *err))done;
- (void)signOut;
// Pages through the whole library (any size). progress runs on main after each page; return NO to abandon the load
// (done is then never called). done runs on main.
- (void)fetchProgress:(BOOL (^)(NSInteger loaded, NSInteger total))progress done:(void (^)(NSArray<Track *> *tracks, NSString *err))done;
// Looks up the real codec / bit depth / sample rate of one track and fills in t.quality. Calls back on main.
- (void)describe:(Track *)t done:(void (^)(void))done;
// Playlists stored on the server, for importing. Lists are dictionaries with id, name, sub; items match what Playlists stores (uid, title, artist, album, dur).
- (void)fetchPlaylists:(void (^)(NSArray<NSDictionary *> *lists, NSString *err))done;
- (void)fetchPlaylistItems:(NSString *)playlistId done:(void (^)(NSArray<NSDictionary *> *items, NSString *err))done;
// URL to play a Jellyfin track right now, honoring the Streaming quality setting.
- (NSURL *)streamURLFor:(Track *)t;
// Stream/download URL at a given quality: kbps 0 = original file, otherwise the server converts down to that bitrate.
- (NSURL *)streamURLForItem:(NSString *)iid kbps:(NSInteger)kbps;
- (NSURL *)artURLForId:(NSString *)artId;
- (BOOL)isNative:(Track *)t;                         // true when iOS can play the file's format as-is
// The saved copy of the library list (so the app opens instantly and works offline).
- (void)loadCachedTracks:(void (^)(NSArray<Track *> *tracks))done;   // parses off the main thread, calls back on main
- (void)saveCachedTracks:(NSArray<Track *> *)tracks;
- (void)clearCachedTracks;
// Asks the server for a track's lyrics (Jellyfin 10.9+). Items are dictionaries with Text and (when synced) Start in 100ns ticks.
// Calls back on main with nil when the server has none.
- (void)lyricsFor:(Track *)t done:(void (^)(NSArray<NSDictionary *> *items))done;
@end

#pragma mark - Lyrics

@interface LyricLine : NSObject
@property (nonatomic) double t;                     // seconds (0 for unsynced lyrics)
@property (nonatomic, copy) NSString *text;
@end

@interface Lyrics : NSObject
@property (nonatomic, strong) NSArray<LyricLine *> *lines;
@property (nonatomic) BOOL synced;
@property (nonatomic, copy) NSString *source;       // "Jellyfin", "LRCLIB", "Song file"
// Order: disk cache, Jellyfin, on-device tag, LRCLIB (when enabled in Settings). Calls back on main; nil when nothing was found.
+ (void)fetchFor:(Track *)t done:(void (^)(Lyrics *l))done;
+ (void)clearCache;
// Downloads: looks the song's lyrics up right away and keeps them with the saved file (Application Support, so Clear Cache doesn't touch them).
// A downloaded song's lyrics are then found first, even offline.
+ (void)downloadFor:(Track *)t;
+ (void)removeOffline:(Track *)t;                  // the song's download was deleted
+ (void)removeAllOffline;                          // every download was deleted
+ (NSString *)folder;                              // Documents/Utopia/Lyrics: your own .lrc / .txt files, checked before anything else
+ (void)forget:(Track *)t;                         // drops what was found for the song, so the next fetch searches again
+ (double)offsetFor:(Track *)t;                    // timing nudge in seconds (positive = lyrics later), remembered per song
+ (void)setOffset:(double)secs for:(Track *)t;
@end

#pragma mark - Playlists

@interface Playlist : NSObject
@property (nonatomic, copy) NSString *pid, *name;
@property (nonatomic, strong) NSMutableArray<NSDictionary *> *items; // uid, title, artist, album, dur
@end

@interface Playlists : NSObject
+ (instancetype)shared;
@property (nonatomic, readonly) NSArray<Playlist *> *all;
- (Playlist *)create:(NSString *)name;
- (void)rename:(Playlist *)p to:(NSString *)name;
- (void)remove:(Playlist *)p;
- (NSInteger)add:(NSArray<Track *> *)tracks to:(Playlist *)p;   // returns how many were new (a song is only added once)
- (void)removeItemAt:(NSInteger)i from:(Playlist *)p;
- (Playlist *)create:(NSString *)name items:(NSArray<NSDictionary *> *)items;   // import: dictionaries with uid, title, artist, album, dur
- (UIImage *)photoFor:(Playlist *)p;                                           // the playlist's own cover photo, or nil
- (void)setPhoto:(UIImage *)img for:(Playlist *)p;                             // nil removes it
- (NSArray<Track *> *)tracksIn:(Playlist *)p;                    // only the songs that exist in the current source
@end

#pragma mark - Downloads

// Songs saved on this iPod so they play offline. Only Jellyfin songs can be downloaded (on-device songs already are).
@interface Downloads : NSObject
+ (instancetype)shared;
@property (nonatomic, readonly) NSArray<Track *> *tracks;    // finished downloads, newest first; url points at the saved file
@property (nonatomic, readonly) NSArray<Track *> *pending;   // downloading now, then waiting
@property (nonatomic, readonly) NSArray<Track *> *failed;
@property (nonatomic, readonly) unsigned long long totalBytes;
- (BOOL)isDownloaded:(Track *)t;
- (NSURL *)localURLFor:(Track *)t;                           // nil when not downloaded
- (Track *)trackForUID:(NSString *)uid;
- (double)progressFor:(Track *)t;                            // 0...1 while downloading, -1 if unknown or not active
- (unsigned long long)bytesFor:(Track *)t;                   // bytes received so far (active downloads)
- (NSString *)failureFor:(Track *)t;
- (NSInteger)download:(NSArray<Track *> *)tracks;            // returns how many were newly queued
- (void)cancel:(Track *)t;                                   // queued, active or failed
- (void)retry:(Track *)t;
- (void)remove:(Track *)t;                                   // finished download
- (void)removeAll;                                           // cancels everything and deletes every file
@end

#pragma mark - Listening stats

@interface Stats : NSObject
+ (instancetype)shared;
- (void)trackStarted:(Track *)t;                                  // Player calls this each time a song begins
- (void)tickTrack:(Track *)t playing:(BOOL)playing;               // Player calls this about once a second
- (void)flush;                                                    // writes to disk (called when the app goes to the background)
- (void)reset;
// since: seconds since 1970 (0 = all time). Keys: time, plays, songs, days (numbers) and artists/albums/tracks (arrays of
// dictionaries: name, sub, plays, secs, uid).
- (NSDictionary *)reportSince:(NSTimeInterval)since limit:(NSInteger)limit;
- (NSArray<NSString *> *)recentUIDs:(NSInteger)limit;               // songs by when they were last played, newest first
- (NSDictionary<NSString *, NSNumber *> *)playCounts;               // all-time plays per song uid (songs with at least one)
- (NSTimeInterval)lastPlayed:(NSString *)uid;                       // seconds since 1970, 0 = never
@end

#pragma mark - Screens implemented in Settings.m / Stats.m

@interface SettingsVC : UITableViewController @end
@interface ThemePickerVC : UITableViewController @end   // Settings > Theme: every theme with a preview
@interface StatsVC : UITableViewController @end

// Implemented in UI.m. root = YES when it is the Downloads tab (adds a Settings button), NO when pushed from Settings.
UIViewController *MakeDownloadsScreen(BOOL root);
UIImage *AboutLogo(NSInteger which);                  // Settings > About: 0 the GitHub logo, 1 the website's T (white, transparent)
UIViewController *MakeArtistScreen(NSString *name);  // nil when the artist isn't in the library
UIViewController *MakeAlbumScreen(NSString *uid);    // the album of the song with this uid; nil when it isn't in the library

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@end
