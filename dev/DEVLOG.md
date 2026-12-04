# Utopia Music Player - v0.3 live update log

Newest entries are added at the bottom as work happens. Source files land in `src\` as each one is finished.

## 1. Read the project (done)
- Source from UtopiaMusicPlayer.zip: Objective-C, built with Theos, iOS 12+, files: Common.h, main.m, Player.m, Library.m, Jellyfin.m, UI.m, Makefile.
- Found: no Settings screen, Albums tab is Cover Flow only, source switch is a bare action sheet (On this iPod / Jellyfin), no lyrics, no playlists, no stats.
- NOTE: the txt file from the last model was not in the CLAUDE folder (only the zip was). Drop it in and I will check my plan against it.

## 2. Plan
1. Settings tab: source (Local / Jellyfin / Both + hide duplicates), album view (Grid / List / Cover Flow), 10-band equalizer with presets and preamp, lyrics options, Jellyfin account, data tools.
2. Albums: normal grid with A-Z jump bar and a normal indexed list; Cover Flow kept as an option only.
3. Library: three sources, merged and de-duplicated when Both is on.
4. Lyrics: Jellyfin lyrics first, then LRCLIB online (synced), then on-device lyrics tag. Synced highlight + tap a line to seek.
5. Playlists: create, rename, delete, add songs/albums/now playing, swipe actions.
6. Listening stats: play counts + time, top artists/albums/songs, week/month/year/all time.

## 3. Shared header + equalizer engine (done)
- `Common.h`: new shared interfaces (Settings, Eq, Lyrics, Playlists, Stats, SettingsVC, StatsVC), Track gets `uid` and `persistentID`.
- `Equalizer.m` (new): real 10-band EQ (32 Hz - 16 kHz, +/-12 dB) plus preamp, 13 presets. Runs as an audio tap on every song, local or Jellyfin, so it can be toggled live without restarting playback. Needs `MediaToolbox` linked (Makefile update coming).

## 4. Library + Jellyfin (done)
- `Library.m`: three sources (on this device / Jellyfin / both). In Both mode, the same album from each source shows once, and songs that exist in both are listed once, preferring the on-device copy (toggle in Settings). Album sort (artist or title) is a setting. If Jellyfin is not signed in or fails while Both is on, local music still shows with a note.
- `Jellyfin.m`: remembers username, sign out, lyrics endpoint (`/Audio/{id}/Lyrics`), stable song ids for playlists and stats.

## 5. Lyrics (done)
- `Lyrics.m`: Jellyfin lyrics first, then the song's own lyrics tag, then LRCLIB online (synced when available). Saved to disk so they work offline next time.

## 6. Playlists (done)
- `Playlists.m`: stored in playlists.json; a song is only added once. Songs missing from the current source show dimmed.

## 7. Remaining pieces, finished in this pass
- `Settings.m`: Settings store + Settings screen (source Local / Jellyfin / Both, hide duplicates, album view Grid / List / Cover Flow, album sort, 10-band EQ screen with presets and preamp, online lyrics switch, clear lyrics cache, Jellyfin sign in/out, stats, reset stats).
- `Stats.m`: listening stats (per day, per song) + Listening Stats screen (week / month / year / all time, top artists, albums, songs). A play counts after 30 s (or half of a short song).
- `Player.m`: attaches the EQ to every song, feeds stats once a second.
- `UI.m`: Albums tab now defaults to a normal grid with an A-Z jump bar; List view is an indexed list; Cover Flow is optional. New Playlists tab (with Listening Stats row), swipe a song / album / artist to add to a playlist, long-press an album in the grid, Add button on Now Playing and album pages. Now Playing has a Lyrics button (synced lines highlight, tap a line to seek). Settings button replaces the old Source sheet.
- `Makefile`: new files + MediaToolbox, CoreMedia, AudioToolbox. `control`: version 0.3.0.
- Not touched: main.m, entitlements.plist, Resources/ (use your existing ones).
- NOT compiled yet (no Theos here). Build on your WSL and send any errors.

## 8. Project made complete (done)
- Read every file in `src\UtopiaMusicPlayer` and checked that each symbol declared in `Common.h` is implemented and that the Makefile file list matches the folder.
- Added the three files the build needs that were missing: `main.m`, `entitlements.plist` (both identical to the v0.2 ones) and `Resources\Info.plist` (v0.2's, version bumped to 0.3.0; keeps the audio background mode and music-library permission).
- Still to copy by hand: the two PNGs from the v0.2 zip's `Resources` folder (`AppIcon60x60@2x.png`, `Default-568h@2x.png`). I can't move binary files to your PC from here.
- Still NOT compiled: Theos isn't available here, so build in WSL (`make clean package`) and paste any errors.

<!-- next -->

## 9. Themes, icons and app name fixed
- Why themes looked flat: `ThemeFX.m` (fonts, artwork, mini player skins, screen frames) was never in the Makefile, had a placeholder constant that would not compile, and nothing called it. The nav/tab bar styling was never called either. All wired in now.
- Themes now restyle the whole app: artwork behind every list and the album grid, the theme's typeface everywhere, row fills, highlight and separator colors, nav and tab bars, the mini player surface (flat / gloss / bevel / sunken), and a screen border on some.
- Picking a theme rebuilds the app at once (no restart) and returns you to the theme list.
- New Theme screen (Settings > Theme): every theme with a small preview picture and a one-line description, in place of the old pop-up list.
- 12 new themes (28 total): Terminal, Emo, Shoegaze, Sludge, Y2K Chrome, Aurora, Lo-Fi Rain, Cosmic, Cassette, Blood Moon, Sakura, Deep Sea, each with its own artwork and font.
- More tab: the GitHub and Website rows now show the real GitHub and Tyke logos (from `LogoData.h`, which was never imported before).
- App icon: `Resources/AppIcon60x60@2x.png` and `@3x.png` were missing; generated them with `make_icon.py`. Restored `Default-568h@2x.png` from the v0.2 zip (without it iOS runs the app letterboxed).
- App name: the plist already said "Utopia", but the installed build was older. iOS also caches app names and icons, so the package now runs `uicache` after install (`layout/DEBIAN/postinst`). Package name in `control` is now "Utopia".
- Still NOT compiled here. Build with `make clean package` (the `clean` matters: `.theos` holds a stale plist with the old name).

## 10. New look and playback features
- **Home tab** (new, first tab): shelves of Recently Played, Recently Added and Your Top Albums (swipe sideways, tap to open, hold for options), plus Shuffle All Songs and the smart playlists. The app reopens on the tab you used last.
- **Now Playing**: bigger cover with a shadow; swipe the cover to skip; tap the artist or album to open its page; round play button; shuffle and repeat icons; bottom bar with speed, sleep timer and Up Next.
- **Up Next**: see, reorder, remove or clear what plays next. Swipe right on any song for Play Next / Play Later; album menus have them too.
- **Sleep timer**: 5–90 minutes or "End of This Song". **Speed**: 0.5x–2x without changing pitch.
- **Crossfade** (Settings > Sound, off / 2–12 s) and **gapless playback** (on by default).
- **Smart playlists** that update themselves: Recently Added, Recently Played, Most Played, Never Played, Forgotten Favorites.
- **Album pages**: large cover over a blurred backdrop, year, length and quality, Play / Shuffle buttons, disc sections, "More by" the artist. **Artist pages**: Top Songs from your play counts, albums by year.
- **Mini player**: progress line, swipe left/right to skip, swipe up to open Now Playing, shows artist and album.
- Jellyfin now also fetches each song's date added and year (the saved song list is upgraded on the next sync).
- Still NOT compiled here. Build with the usual script and paste any errors.

## 11. Smoother feel, resume, favorites, song length fix
- **Song length fixed**: Jellyfin songs are converted to MP3 while streaming, and those files carry no length, so iOS guessed (often wrongly). The length from your library (Jellyfin / iPod Music) now wins; the guess is only used when the library has none.
- **Picks up where you left off**: the queue, the song and the spot in it are remembered. Relaunch the app and it's loaded and paused right there (shuffle and repeat too); press play to carry on.
- **Favorites**: heart button next to the song title on Now Playing. Hearted songs go into a new Favorites smart playlist (top of Playlists and Home).
- **Pull Now Playing down to close it**: the library shows behind it as you drag; let go early and it springs back.
- **Buttons spring** when pressed (Now Playing and the mini player), and album covers dip when tapped.
- Not done: haptics (the iPod touch has no vibration motor for taps).
- Still NOT compiled here.

## 12. Cleaner top bars
- Removed the Settings button from the top of Home, Albums, Artists, Songs and Downloads. Settings is in the More tab.
- Album, artist and playlist pages: Add and Download are now icons (the same ones as on Now Playing) instead of words.
- Home's top bar shows the Utopia logo (the app icon) and name instead of "Home".

## 13. Modern icons
- Every icon redrawn in one modern line style (even stroke weight, rounded ends and corners): rounded play / pause / skip, a real gear, cleaner heart, shuffle and repeat with arrowheads, a person for Artists, a circled download arrow, and more.
- The Home and Library tabs switch to filled icons when selected.
- Colored row tiles (Downloads, Stats, Settings, smart playlists) are now iOS-style rounded squares with a soft gradient. Fixed a bug where two tiles using the same icon in different colors showed the same color.
- `make_icons.py` (next to this file) holds the shapes and writes both the code and `icons_preview.png`, a picture of the whole set.

## 14. Playlist files and synced lyrics
- **Import playlist files**: Playlists > Import now has Playlist File… (pick from Files), From the Playlists Folder, and From a Link…. You can also "Open in Utopia" from Files, Safari, Mail or a file manager.
  - Reads M3U / M3U8 (including #EXTINF), PLS, XSPF, WPL, ASX, plain text lists, and iTunes / Music XML exports (a whole Library.xml lists every playlist to pick from).
  - Songs are found in your library by Jellyfin id, then title + artist, then the file name and its folders (Artist/Album/01 Title.flac). The toast says how many were found and how many aren't in your library.
  - Folder: `Documents/Utopia/Playlists` (on a jailbroken iPod usually `/var/mobile/Documents/Utopia/Playlists`); the exact path is shown in the app.
  - New file: `PlaylistFiles.m` (added to the Makefile). Info.plist registers the playlist and .lrc file types.
- **Synced lyrics**:
  - Your own `.lrc` files are used first: open one in Utopia, or put it in `Documents/Utopia/Lyrics` named "Artist - Title.lrc" (or the title).
  - The LRC `[offset:]` tag is honored.
  - Hold the lyrics on Now Playing for: Show Lines Earlier / Later (0.5 s steps, remembered per song), Reset Timing, Search Again (looks up fresh, preferring synced), and help adding your own file. The menu also says where the lyrics came from and whether they're synced.
  - Already there: synced lyrics from Jellyfin, the song's own tag and LRCLIB, with the current line lit and tap-a-line to jump.
- Still NOT compiled here.

## 15. Themes change the icons and shapes too
- Every theme now has its own icon look, applied to every icon in the app (tab bar, Now Playing, mini player, top-bar buttons, row tiles):
  - **Line weight**: bold for Spotify, SoundCloud, Sludge; thin for Apple Music, Zune, Cosmic, Shoegaze.
  - **Corners**: sharp, squared-off lines for Emo, Sludge, Cassette.
  - **Pixel art**: Windows 95, Winamp, Game Boy, Commodore 64 and Terminal draw their icons as chunky pixels.
  - **Glow**: Vaporwave, Hi-Fi, Shoegaze, Aurora, Cosmic, Blood Moon and Deep Sea icons glow in their color.
- Row tiles (Downloads, Stats, Settings, smart playlists, GitHub, website): flat for Windows 95 / Zune / retro themes, glossy for Aero, XP, iTunes, Y2K, Pandora and Sakura, soft gradient otherwise; corners follow the theme (square in Windows 95, Zune, Game Boy...).
- Shapes follow the theme's corner style: Now Playing play button (circle or square), the scrubber knob (dot or block), toasts (also tinted with the theme's colors), album covers in rows and the grid, the mini player thumbnail, the quality badge and album-page buttons.
- `theme_icons_preview.png` shows every theme's icons and tiles; `make_icons.py` holds the per-theme table.

## 16. Your metadata first, the internet only for what's missing
- Rule everywhere: the song file on the iPod and Jellyfin always win. Something is looked up online only when neither has it.
- **Album covers**: when a song has no cover in the file or on Jellyfin, it is looked up on iTunes Search (600 px), then Deezer. Found covers are saved, so they show instantly and offline after that.
- **Release years**: an album or song with no year gets one from iTunes Search; it shows on album pages, album rows, artist pages (sorting by year) and Now Playing.
- **Lyrics** already worked this way (your files, Jellyfin, the song's tag, then LRCLIB). **Song length** uses the library's length (since section 11).
- Lookups go one at a time, each album once; "not found" is remembered for two weeks; with no network it pauses for a minute instead of retrying.
- Settings > Albums > **Find missing covers online** turns it off (it sends the artist and album names to Apple and Deezer). Settings > Library cache > Clear cache also forgets what was found online.
- New file: `OnlineInfo.m` (in the Makefile).

## 17. Animated themes
- Every theme moves now, on top of its artwork (all Core Animation, so the GPU does the work and hidden screens cost nothing):
  - Utopia: the two glows drift and breathe, specks of light rise. Spotify / Amazon / Pandora: the color wash breathes. Apple Music: one faint drifting light.
  - Frutiger Aero: the sun glare pulses, bubbles float up. Windows XP: clouds drift across the sky. Zune: the corner glow swells.
  - Vaporwave: the neon grid rolls toward you, the sun shimmers, stars blink. SoundCloud: the waveform scrolls and pulses.
  - Winamp / iTunes / Cassette / Y2K Chrome: light glances across the metal or plastic (Cassette also has floating dust).
  - Game Boy: a slow LCD refresh band and flicker. Commodore 64: the picture rolls and flickers. Hi-Fi: the amber dial lamp flickers.
  - Terminal: glyph columns rain down. Emo: the red glow beats like a heart, embers rise. Shoegaze: the haze swirls, the grain dances. Sludge: churning grain.
  - Aurora: the curtains sway and brighten. Lo-Fi Rain: rain falls, drops slide down the glass, the lamp flickers. Cosmic: twinkling stars, breathing nebulae, a shooting star.
  - Blood Moon: the halo pulses, fog rolls along the bottom. Sakura: petals fall and spin. Deep Sea: the light rays sway, bubbles rise.
  - Windows 95 stays still on purpose.
- Now Playing: the blurred cover slowly drifts and zooms, with the theme's stars, rain, petals and so on playing over it.
- The mini player gets a glint across it now and then; the tab icon you pick gives a little bounce.
- Lists keep their running background when they reload (typing a search no longer restarts it).
- Settings > Theme > **Animated backgrounds** turns it all off. It's also off with Reduce Motion or Low Power Mode.
