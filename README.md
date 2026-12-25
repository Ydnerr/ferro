<div align="center">
  <img src="docs/icon.svg" alt="Ferro's icon" width="96">
  <h1>Ferro</h1>
  <p>
    <a href="https://github.com/Ydnerr/ferro/releases/latest"><img src="https://img.shields.io/github/v/release/Ydnerr/ferro?label=Download&color=4f7f78" alt="Download the latest release"></a>
    <img src="https://img.shields.io/badge/Android-8%2B-4f7f78" alt="Android 8 or newer">
    <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-4f7f78" alt="GPL-3.0"></a>
  </p>
  <p><b>English</b> · <a href="README.id.md">Bahasa Indonesia</a></p>
</div>

Ferro is an unofficial open-source music client for Android, written in Rust. It is a modified version of [Aeri](https://github.com/grapedjuice/ytm-rs) by grapedjuice and contributors, changed since December 2026. The Android part started from [jekooo2814's port](https://github.com/grapedjuice/ytm-rs/pull/1172). Ferro's own changes were made with Claude Opus 5.6.

It is not made or endorsed by the Aeri project, YouTube or Google.

<p align="center">
  <img src="docs/screenshots/home.webp" width="32%" alt="Home, with the songs played last on top">
  <img src="docs/screenshots/now-playing.webp" width="32%" alt="Now playing: cover, timeline and controls">
  <img src="docs/screenshots/lyrics.webp" width="32%" alt="Lyrics that follow the song">
</p>
<p align="center">
  <img src="docs/screenshots/up-next.webp" width="32%" alt="Up next, with a handle to move each song">
  <img src="docs/screenshots/related.webp" width="32%" alt="Related: more songs like this one">
</p>
<p align="center"><sub>Shown in Indonesian. The covers and lyrics were made for these pictures.</sub></p>

## Install

You need a 64-bit ARM phone with Android 8 or newer.

1. Download `ferro-android-arm64-….apk` from the [latest release](https://github.com/Ydnerr/ferro/releases/latest).
2. Open it. The first time, Android asks you to allow installs from your browser or file manager.
3. If Play Protect offers to scan it, let it. Ferro isn't on the Play Store, so Google may not know it yet.

Once a day, Ferro looks for a newer release and tells you when there is one. Its Download button gets the APK in your browser: open it over the Ferro you have, and your sign-in and settings stay. Settings › About turns the check off. [Obtainium](https://github.com/ImranR98/Obtainium) works too: add `https://github.com/Ydnerr/ferro` to it.

<details>
<summary>Check that an APK is really Ferro's</summary>

[GitHub Actions](.github/workflows/apk.yml) builds every release from this repository and signs it with the same key. `apksigner verify --print-certs` shows this SHA-256 for its certificate:

```
6c8c37f0cfdec87adc19c29b382004d9021831abcd53985fe93ebe999289a239
```

</details>

## What it does

- Search and play songs, with or without an account. Signing in brings your playlists, liked songs and history.
- Go on playing with the screen off or another app in front. The notification, the lock screen and headset buttons have the controls.
- Pause for a call or another app's video, and play on after it.
- Audio quality of its own for mobile data and for Wi-Fi.
- Home starts with **Song mix**, the 20 songs you played last.
- Lyrics, Up next, Related, songs kept for offline, an equalizer, themes, and the accent color of Android 12 and newer.
- 23 languages.
- On its side, the phone gets the desktop layout.

Android has nothing for these, so they are not in it: recognizing what plays, removing vocals (Sing), the mini player, Discord, and keyboard shortcuts. Music videos are left out on purpose: Ferro plays only their sound.

## Good to know

- When YouTube changes something, parts of Ferro can stop working until a new version.
- Songs kept for offline are in the app's own folder. Uninstalling Ferro deletes them.
- Signing in uses your Google account in an unofficial app. If you'd rather not, use it without one.

## Privacy

Ferro has no analytics and no servers of its own. [PRIVACY.md](PRIVACY.md) lists every service it talks to, and what each one gets.

## If something is wrong

- **The music stops with the screen off.** Some phones end apps they think are idle. Let Ferro run in the background in the phone's battery settings.
- **"YouTube is refusing this internet address."** YouTube wants some addresses to sign in, with a VPN or without: often ones that many people share, as on some Wi-Fi and providers. Sign in, or try another network.
- **Something else.** Settings › About › Log files › Open shares the app's log as text. It does not hold your password or your sign-in. Send it with [a bug report here](https://github.com/Ydnerr/ferro/issues/new/choose), not to Aeri.

## Building

See [android/README.md](android/README.md). Test builds are under [Actions](https://github.com/Ydnerr/ferro/actions/workflows/apk.yml), which asks for a GitHub login.

## Thanks

- [Aeri](https://github.com/grapedjuice/ytm-rs) by grapedjuice and contributors, which Ferro is made from.
- [jekooo2814](https://github.com/jekooo2814), for the first Android port.
- The theme makers of Better Lyrics. Each theme names its own in the app.
- [LRCLIB](https://lrclib.net) and Unison for lyrics.

## License

[GNU General Public License 3.0](LICENSE), like Aeri.
