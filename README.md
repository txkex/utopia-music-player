<div align="center">

<img src="docs/CydiaIcon.png" width="110" alt="Utopia icon">

# Utopia

**A music player for your iPod touch.**<br>
Your library, synced lyrics, an equalizer and 34 themes, with Jellyfin support built in.

[![Release](https://img.shields.io/github/v/release/txkex/utopia-music-player?style=for-the-badge&color=fa456b&label=release)](https://github.com/txkex/utopia-music-player/releases/latest)
[![iOS 12+](https://img.shields.io/badge/iOS-12%2B%20jailbroken-7c4dff?style=for-the-badge&logo=apple&logoColor=white)](#install)
[![Jellyfin](https://img.shields.io/badge/Jellyfin-supported-00a4dc?style=for-the-badge&logo=jellyfin&logoColor=white)](https://jellyfin.org)
[![License: MIT](https://img.shields.io/badge/license-MIT-2bbd6e?style=for-the-badge)](LICENSE)

### [🌐 Install page](https://txkex.github.io/utopia-music-player/) &nbsp;·&nbsp; [⬇️ Download the .deb](https://github.com/txkex/utopia-music-player/releases/latest) &nbsp;·&nbsp; [🐞 Report a problem](https://github.com/txkex/utopia-music-player/issues)

<br>

<img src="docs/img/showcase.gif" width="100%" alt="Utopia in six of its themes, recorded on an iPod touch">

</div>

<br>

## Install

**From the repo** (recommended: you get updates automatically). Add this source in **Sileo**, **Zebra** or **Cydia**, then install **Utopia**:

```
https://txkex.github.io/utopia-music-player/
```

Or open the [install page](https://txkex.github.io/utopia-music-player/) on your iPod and tap *Add to Sileo*, *Zebra* or *Cydia*.

**From the file:** download the `.deb` from [the latest release](https://github.com/txkex/utopia-music-player/releases/latest), open it in Filza (or run `dpkg -i` over SSH), then run `uicache -a`.

> **Your package manager says the source isn't signed or has no public key (`NO_PUBKEY`)?** Install the `.deb` from the file once, as above. It adds the repo's key, and updates work from then on. The key is also at [`docs/utopia.asc`](docs/utopia.asc) (fingerprint `DABD 3E85 88F5 5F42 8A5B  1D30 BCD8 D3FC 54EE F2D4`).

## Features

<table>
<tr>
<td width="50%" valign="top">

### 🎵 Your iPod library
Plays the music already on your iPod, no setup needed. Fast with a large library, even on an old iPod touch.

</td>
<td width="50%" valign="top">

### ☁️ Jellyfin support
Stream from your server or download songs for offline, merged with your iPod library.

</td>
</tr>
<tr>
<td valign="top">

### 🎚️ 10-band equalizer
13 presets and a preamp.

</td>
<td valign="top">

### 🎤 Synced lyrics
From `.lrc` files, tags or LRCLIB. Tap a line to jump to it.

</td>
</tr>
<tr>
<td valign="top">

### 📝 Playlists
Your own, smart ones, or imported M3U, PLS and iTunes playlists.

</td>
<td valign="top">

### ⏭️ Gapless & crossfade
Plus a sleep timer, and it resumes where you left off.

</td>
</tr>
<tr>
<td valign="top">

### 📊 Listening stats
Your top artists, albums and songs.

</td>
<td valign="top">

### 🛠️ Open source
MIT licensed. Add your own theme (see [Contributing](#contributing)).

</td>
</tr>
</table>

## Themes

Six of the 32, recorded on an iPod touch:

<div align="center">
<table>
<tr>
<td align="center"><img src="docs/img/theme-utopia.gif" width="160" alt="Utopia theme"><br><b>Utopia</b></td>
<td align="center"><img src="docs/img/theme-vaporwave.gif" width="160" alt="Vaporwave theme"><br><b>Vaporwave</b></td>
<td align="center"><img src="docs/img/theme-cosmic.gif" width="160" alt="Cosmic theme"><br><b>Cosmic</b></td>
</tr>
<tr>
<td align="center"><img src="docs/img/theme-blood-moon.gif" width="160" alt="Blood Moon theme"><br><b>Blood Moon</b></td>
<td align="center"><img src="docs/img/theme-itunes.gif" width="160" alt="iTunes theme"><br><b>iTunes</b></td>
<td align="center"><img src="docs/img/theme-game-boy.gif" width="160" alt="Game Boy theme"><br><b>Game Boy</b></td>
</tr>
</table>
</div>

**Plus 28 more:** Christmas, Halloween, Ember, Snowfall, Fireflies, Vinyl, Lo-Fi Rain, Sakura, Terminal, Aurora, Deep Sea, Frutiger Aero, Spotify, Apple Music, Amazon Music, Windows 95, SoundCloud, Pandora, Winamp, Windows XP, Zune, Commodore 64, Hi-Fi Receiver, Emo, Shoegaze, Sludge, Y2K Chrome and Cassette. Themes named after a product are inspired by its style and not affiliated with it.

Animation turns off with **Settings > Theme > Animated backgrounds**, and on its own with Reduce Motion or Low Power Mode.

<details>
<summary><b>Every theme's icon set</b></summary>
<br>
<img src="dev/theme_icons_preview.png" width="520" alt="Every theme's icon set">
</details>

## Build from source

You need [Theos](https://theos.dev/docs/installation) (Linux, WSL or macOS) with an iOS SDK.

```bash
git clone https://github.com/txkex/utopia-music-player.git
cd utopia-music-player/src/UtopiaMusicPlayer
make package FINALPACKAGE=1                       # the .deb lands in packages/
make install THEOS_DEVICE_IP=<your device's IP>   # optional: install over SSH
```

<details>
<summary><b>Publishing a new version</b> (maintainers)</summary>

1. Raise `Version:` in `src/UtopiaMusicPlayer/control` and add a section to `CHANGELOG.md`.
2. Commit, then tag and push: `git tag v0.3.1 && git push origin main v0.3.1`
3. GitHub Actions ([release.yml](.github/workflows/release.yml)) builds the `.deb`, creates the release with the file attached, and adds it to the APT repo in `docs/`, signed with the repo key from the `REPO_GPG_KEY` secret.

To build and index the repo yourself instead, import the repo key into gpg and run `bash scripts/update-repo.sh` in WSL.
</details>

<details>
<summary><b>Project layout</b></summary>

| Path | What it is |
| --- | --- |
| `src/UtopiaMusicPlayer/` | The app (Objective-C, ARC). `UI.m` screens, `Player.m` playback, `Library.m` + `Jellyfin.m` sources, `ThemeFX.m` themes and animation |
| `docs/` | The APT repo and its install page (GitHub Pages) |
| `.github/workflows/release.yml` | Builds and publishes a release when a version tag is pushed |
| `scripts/` | `update-repo.sh` (local build + repo), `index-repo.sh` (repo index), `make_promo.py` (page images) |
| `dev/` | Icon generator, icon previews and the development log |
</details>

## Contributing

Issues and pull requests are welcome. To add a theme, append an entry to `ThemeSpecAt` (Settings.m), `FXSpecAt` and `IconSpec` (ThemeFX.m), a motion style in `LiveFX`, and a name in `+[Theme names]`. Always add themes at the end, because the saved setting is the theme's position.

## License

[MIT](LICENSE) © 2026 txkex. Not affiliated with Jellyfin, Apple, or any brand a theme is inspired by.
