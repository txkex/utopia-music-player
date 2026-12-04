# Utopia

A music player for jailbroken iOS 12+ that plays your **Jellyfin** server (built for libraries of 20,000+ songs) and the **music on the device**, separately or combined into one library.

<p align="center"><img src="docs/img/showcase.gif" alt="Utopia in five of its animated themes: Vaporwave, Cosmic, Utopia, Sakura and Lo-Fi Rain"></p>

<p align="center"><a href="https://txkex.github.io/Utopia-Music-Player/"><b>Install page</b></a> · <a href="#install">Add the source</a> · <a href="https://github.com/txkex/Utopia-Music-Player/releases">Releases</a></p>

## Features

- **Jellyfin, on-device, or both**: duplicates merged; keep the iPod copy or the Jellyfin copy.
- **Downloads** from Jellyfin, with a choice of quality for streaming and for saving.
- **10-band equalizer** with a preamp and 13 presets, working on everything you play.
- **Synced lyrics**: your own `.lrc` files first, then Jellyfin, the song's tag, then LRCLIB. You can adjust the timing per song.
- **Playlists**: create, edit, smart playlists, and import M3U/M3U8, PLS, XSPF, WPL/ASX and iTunes playlists.
- **Gapless playback and crossfade**, sleep timer, playback speed, and it resumes where you left off.
- **Favorites, listening stats** (top artists, albums, songs by week, month, year or all time) and a Home tab.
- **28 themes** that change colors, fonts, icons, the mini player and an animated background (rain, stars, petals, neon grids, aurora...).
- **Your metadata first**: covers and years come from the file or Jellyfin. Utopia only looks them up online (iTunes Search, then Deezer) when both are missing. You can turn that off.

## Install

Add this source in Sileo, Zebra or Cydia, then install **Utopia**:

```
https://txkex.github.io/Utopia-Music-Player/
```

Or download the `.deb` from [Releases](https://github.com/txkex/Utopia-Music-Player/releases) and install it with Filza or `dpkg -i`.

## Build from source

You need [Theos](https://theos.dev/docs/installation) (Linux, WSL or macOS) with an iOS SDK.

```bash
cd src/UtopiaMusicPlayer
make package FINALPACKAGE=1        # the .deb lands in packages/
make install THEOS_DEVICE_IP=<your device's IP>   # optional: install over SSH
```

## Publishing a new version (maintainers)

1. Raise `Version:` in `src/UtopiaMusicPlayer/control`.
2. In WSL: `bash scripts/update-repo.sh`. It builds the release `.deb`, copies it to `docs/debs/` and regenerates `Packages` and `Release`.
3. Commit and push. GitHub Pages serves `docs/` as the APT repo.

## Project layout

| Path | What it is |
| --- | --- |
| `src/UtopiaMusicPlayer/` | The app (Objective-C, ARC). `UI.m` screens, `Player.m` playback, `Library.m` + `Jellyfin.m` sources, `ThemeFX.m` themes and animation |
| `docs/` | The APT repo and its landing page (GitHub Pages) |
| `scripts/update-repo.sh` | Builds a release and refreshes the repo |
| `make_icons.py` | Generates the per-theme icon table and the preview image |
| `scripts/make_promo.py` | Draws the animated theme previews and social card in `docs/img/` |
| `CHANGELOG.md` | Development log |

## Theme icons

<p align="center"><img src="theme_icons_preview.png" width="520" alt="Every theme's icon set"></p>

## Contributing

Issues and pull requests are welcome. To add a theme, append an entry to `ThemeSpecAt` (Settings.m), `FXSpecAt` and `IconSpec` (ThemeFX.m), and `+[Theme names]`. Always add themes at the end, because the saved setting is the theme's position.

## License

[MIT](LICENSE) © 2026 txkex. Utopia is not affiliated with Jellyfin, Apple or any brand its themes are inspired by.
