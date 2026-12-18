# Changelog

## 0.4.9

- Delete songs, albums and artists from the iPod: swipe left > Delete, or hold an album > Delete from iPod. Jellyfin songs only lose their download; the server is never touched.

## 0.4.8

- Your own EQ presets: Save as Preset, pick them from the Preset list, delete them there too.
- Music keeps playing on lock with the EQ on: Utopia asks iOS to keep it running while a song plays.

## 0.4.7

- New Metal EQ preset.

## 0.4.6

- Fixed music stopping when the screen locks on some iPods. The equalizer is now only in the sound path while it's on.

## 0.4.5

- Renamed the background lyrics setting to "Auto get local lyrics & cover" (Settings > Library).

## 0.4.4

- Songs synced from iTunes without their track or disc numbers now get them from the song file's own tags, so albums play in the right order.
- Songs with no disc number sort as disc 1 instead of jumping ahead of the rest of the album.

## 0.4.3

- **Get lyrics & covers ahead** (Settings > Library, on by default): Utopia looks up every on-device song's lyrics, and its album's missing cover and year, in the background, so they're ready before you play it. Each song is done once.

## 0.4.2

- **2 new themes (34 in all):** Christmas (a moonlit night over snowy pines, a tree wrapped in colored lights, snow falling, and Santa's sleigh crossing the moon every half minute) and Halloween (a harvest moon behind a dead tree, a graveyard on the hill, glowing jack-o'-lanterns, bats flapping past and drifting fog).
- Opening Utopia now clears only Utopia's own saved screen pictures, not other apps'.

## 0.4.1

- **4 new themes (32 in all):** Ember (a fire below the screen, sparks rising), Snowfall (snow drifting past the moon onto the hills), Fireflies (pine trees at night, fireflies blinking) and Vinyl (a record spinning under a warm lamp).
- Fixed the old picture of the Home tab flashing when the app opens: installing the update clears the pictures iOS saved of Utopia, and the app clears its own each time it opens.

## 0.4.0

- Opening the app no longer flashes an old picture of the Home tab. Utopia now covers its screen whenever it leaves the front (app switcher, Home, lock), so iOS's saved picture is the loading screen.

## 0.3.9

- **AirPlay:** the iPod plays the song and sends the sound to the speaker, so AirPlay works (with the EQ too). Playback carries on when you switch speakers, and after a call or alarm.
- **Long titles scroll** on Now Playing and the now-playing bar.
- No more short gap in the sound when the screen turns off.
- Opening the app no longer flashes the old screen before the loading screen.
- Removed the shine that swept across the now-playing bar.

## 0.3.8

- **Loading screen:** the U in the icon fills up while your library loads, then pops and zooms into the app. No more blank screen at launch.

## 0.3.7

- **Sort albums by** Album Artist, Title or Artist (Settings). Artist sorts by the song's own artist, so compilations don't all land under Various Artists.
- Songs on album pages show the artist under the title.
- My Playlists comes before Smart Playlists.
- Fixed the Downloads tab losing its name.

## 0.3.6

- New package description in Sileo, Zebra and Cydia.

## 0.3.5

- **Downloads:** downloaded albums and artists open the same pages as the rest of your library, with the cover, Play and Shuffle. Albums in Downloads follow your album view setting (Grid, List or Cover Flow).
- **Removed Last.fm** support.

## 0.3.4

- **Downloads tab:** Downloads is in the tab bar now, with Songs, Albums and Artists views. Songs still downloading or failed are at the bottom. Listening Stats and Settings open from the buttons at the top of Home.
- **Tidier Settings:** grouped into Playback, Appearance, Library, Jellyfin, Storage, Listening and About.
- **Search:** recent searches are now the songs, albums and artists you opened, with their pictures.
- **Listening Stats:** pictures for every artist, album and song; tap an artist or album to open it.
- **Pixel icons:** Windows 95, Winamp, Game Boy, Commodore 64 and Terminal get hand-drawn pixel-art icons.
- **Now Playing background:** choose the blurred album art or the theme's background (Settings > Appearance).
- **Fixes:** seeking lands exactly where you drag, and a song whose clock runs past its length moves on. Section headers are see-through. Lo-Fi Rain is blue, without the drops.

## 0.3.3

- **Smoother animated backgrounds:** everything that looks like it should move now moves. Reworked motion for Frutiger Aero (soap bubbles rising), SoundCloud (a waveform that bounces to a beat), Terminal (code streaming down the whole screen), Y2K Chrome (flowing metal, running light, glints), Lo-Fi Rain (two layers of slanted rain, drops running down the glass), Cassette (turning tape reels), Sakura (petals blowing across and tumbling) and Deep Sea (swaying rays, rippling surface light, rising bubbles).
- **Equalizer:** cleaner sound when boosting, no glitch when a band crosses 0 dB, and moving a slider turns the EQ on.

## 0.3.2

- **Signed repo:** the Utopia repo is now signed, and Utopia installs the repo's key. Package managers on newer apt that refused the repo as unsigned now accept it once Utopia is installed, so updates come through Sileo, Zebra or Cydia.

## 0.3.1

- **Bolder animated themes:** brighter, bigger and busier motion in every theme: more rain, petals, bubbles, stars and embers, stronger glows, a faster neon grid, more visible light sweeps and CRT roll. Now Playing shows the theme motion at full strength.

## 0.3.0

The first open-source release.

- **Library:** Jellyfin, on-device music, or both combined, with duplicates hidden. Album grid, list and Cover Flow views.
- **Sound:** 10-band equalizer with a preamp and 13 presets, gapless playback, crossfade (0–12 s), playback speed and a sleep timer.
- **Lyrics:** synced lyrics from your own `.lrc` files, Jellyfin, the song's tag or LRCLIB. Tap a line to seek; adjust the timing per song.
- **Playlists:** create and edit them, smart playlists (including Favorites), and import M3U/M3U8, PLS, XSPF, WPL/ASX and iTunes playlists from Files, a folder or a link.
- **Home tab, favorites and listening stats.** It resumes the queue and position where you left off.
- **Downloads** from Jellyfin, with a quality setting for streaming and for saving.
- **Your metadata first:** missing covers and years are looked up online (iTunes, then Deezer) only when the file and Jellyfin have none.
- **28 themes** that change colors, fonts, icons and the mini player, with animated backgrounds. Animation turns off in Settings, or with Reduce Motion or Low Power Mode.
