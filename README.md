<div align="center">

<img src="docs/CydiaIcon.png" width="110" alt="Utopia icon">

# Utopia

**A music player for your Jellyfin server and the music on your iPod or iPhone.**<br>
One library, a 10-band equalizer, synced lyrics, playlists, and 28 themes that move.

[![Release](https://img.shields.io/github/v/release/txkex/Utopia-Music-Player?style=for-the-badge&color=fa456b&label=release)](https://github.com/txkex/Utopia-Music-Player/releases/latest)
[![iOS 12+](https://img.shields.io/badge/iOS-12%2B%20jailbroken-7c4dff?style=for-the-badge&logo=apple&logoColor=white)](#install)
[![Jellyfin](https://img.shields.io/badge/Jellyfin-supported-00a4dc?style=for-the-badge&logo=jellyfin&logoColor=white)](https://jellyfin.org)
[![License: MIT](https://img.shields.io/badge/license-MIT-2bbd6e?style=for-the-badge)](LICENSE)

### [🌐 Install page](https://txkex.github.io/Utopia-Music-Player/) &nbsp;·&nbsp; [⬇️ Download the .deb](https://github.com/txkex/Utopia-Music-Player/releases/latest) &nbsp;·&nbsp; [🐞 Report a problem](https://github.com/txkex/Utopia-Music-Player/issues)

<br>

<img src="docs/img/showcase.gif" width="100%" alt="Utopia in five of its animated themes: Vaporwave, Cosmic, Utopia, Sakura and Lo-Fi Rain">

</div>

<br>

## Install

**From the repo** (recommended: you get updates automatically). Add this source in **Sileo**, **Zebra** or **Cydia**, then install **Utopia** (type it with the capitals, as shown):

```
https://txkex.github.io/Utopia-Music-Player/
```

Or open the [install page](https://txkex.github.io/Utopia-Music-Player/) on your device and tap *Add to Sileo*.

**From the file:** download the `.deb` from [the latest release](https://github.com/txkex/Utopia-Music-Player/releases/latest), open it in Filza (or run `dpkg -i` over SSH), then run `uicache -a`.

> **Sileo says the repo isn't signed, has no public key (`NO_PUBKEY`), or can't find the package?** Some setups only accept repos whose key is already on the device. Install the `.deb` from the file once, as above: it adds the repo's key, and after that the repo works and updates arrive in Sileo as usual. The key is also at [`docs/utopia.asc`](docs/utopia.asc) (fingerprint `DABD 3E85 88F5 5F42 8A5B  1D30 BCD8 D3FC 54EE F2D4`).

## Features

<table>
<tr>
<td width="50%" valign="top">

### 🎵 One library
Play your **Jellyfin** server, the **music on the device**, or both merged together, with duplicates hidden. Built for 20,000+ songs on an old iPod touch.

</td>
<td width="50%" valign="top">

### 🎚️ 10-band equalizer
A preamp and 13 presets. It works on everything you play, streamed or local, and you can change it while a song plays.

</td>
</tr>
<tr>
<td valign="top">

### 🎤 Synced lyrics
Your own `.lrc` files first, then Jellyfin, the song's tag, then LRCLIB. Tap a line to jump to it; nudge the timing per song.

</td>
<td valign="top">

### 📝 Playlists
Make your own, use smart playlists, or import **M3U/M3U8, PLS, XSPF, WPL/ASX** and **iTunes** playlists.

</td>
</tr>
<tr>
<td valign="top">

### ⏭️ Gapless & crossfade
Albums play without gaps, or blend songs together. Sleep timer, playback speed, and it resumes where you left off.

</td>
<td valign="top">

### 📊 Listening stats
Top artists, albums and songs by week, month, year or all time, plus favorites and a Home tab.

</td>
</tr>
<tr>
<td valign="top">

### ⬇️ Downloads
Save Jellyfin songs to the device for offline listening, in the quality you pick.

</td>
<td valign="top">

### 🖼️ Your metadata first
Covers and years come from your files and Jellyfin. Utopia only looks online (iTunes, Deezer) when both are missing, and you can turn that off.

</td>
</tr>
</table>

## Themes

A theme changes the colors, typeface, icons, the mini player, and an **animated background**. Here are 9 of the 28:

<div align="center">
<table>
<tr>
<td align="center"><img src="docs/img/theme-utopia.gif" width="160" alt="Utopia theme"><br><b>Utopia</b></td>
<td align="center"><img src="docs/img/theme-vaporwave.gif" width="160" alt="Vaporwave theme"><br><b>Vaporwave</b></td>
<td align="center"><img src="docs/img/theme-lofi-rain.gif" width="160" alt="Lo-Fi Rain theme"><br><b>Lo-Fi Rain</b></td>
</tr>
<tr>
<td align="center"><img src="docs/img/theme-cosmic.gif" width="160" alt="Cosmic theme"><br><b>Cosmic</b></td>
<td align="center"><img src="docs/img/theme-sakura.gif" width="160" alt="Sakura theme"><br><b>Sakura</b></td>
<td align="center"><img src="docs/img/theme-terminal.gif" width="160" alt="Terminal theme"><br><b>Terminal</b></td>
</tr>
<tr>
<td align="center"><img src="docs/img/theme-aurora.gif" width="160" alt="Aurora theme"><br><b>Aurora</b></td>
<td align="center"><img src="docs/img/theme-deep-sea.gif" width="160" alt="Deep Sea theme"><br><b>Deep Sea</b></td>
<td align="center"><img src="docs/img/theme-frutiger-aero.gif" width="160" alt="Frutiger Aero theme"><br><b>Frutiger Aero</b></td>
</tr>
</table>
</div>

**Also included:** Spotify, Apple Music, Amazon Music, Windows 95, SoundCloud, Pandora, Winamp, Windows XP, iTunes, Zune, Game Boy, Commodore 64, Hi-Fi Receiver, Emo, Shoegaze, Sludge, Y2K Chrome, Cassette and Blood Moon. These are inspired by those styles and not affiliated with them. The previews above are illustrations.

Animation turns off with **Settings > Theme > Animated backgrounds**, and on its own with Reduce Motion or Low Power Mode.

<details>
<summary><b>Every theme's icon set</b></summary>
<br>
<img src="dev/theme_icons_preview.png" width="520" alt="Every theme's icon set">
</details>

## Build from source

You need [Theos](https://theos.dev/docs/installation) (Linux, WSL or macOS) with an iOS SDK.

```bash
git clone https://github.com/txkex/Utopia-Music-Player.git
cd Utopia-Music-Player/src/UtopiaMusicPlayer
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
