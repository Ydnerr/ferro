<div align="center">
  <img src="android/ferro.svg" alt="Ferro's icon" width="96">
  <h1>Ferro</h1>
</div>

Ferro is a free music player for Android, without ads. It is a modified version of [Aeri](https://github.com/grapedjuice/ytm-rs) by grapedjuice and contributors, changed since December 2026. The Android part started from [jekooo2814's port](https://github.com/grapedjuice/ytm-rs/pull/1172). Ferro's own changes were made with Claude Opus 5.6.

Ferro is licensed under GPL-3.0, like Aeri. It is an unofficial client, not made or endorsed by the Aeri project, YouTube or Google.

The APK is under [Releases](https://github.com/Ydnerr/ferro/releases). Test builds are under [Actions](https://github.com/Ydnerr/ferro/actions/workflows/apk.yml), which asks for a GitHub login. Please report problems [here](https://github.com/Ydnerr/ferro/issues), not to Aeri.

## What it needs

A 64-bit ARM phone with Android 8 or newer.

## What it does

- Search and play songs, with or without an account. Signing in brings your playlists, liked songs and history.
- Go on playing with the screen off or another app in front. The notification, the lock screen and headset buttons have the controls.
- Pause for a call or another app's video, and play on after it.
- Audio quality of its own for mobile data and for Wi-Fi.
- Home starts with **Song mix**, the 20 songs you played last.
- Lyrics, Up next, Related, downloads, an equalizer, themes, and the accent color of Android 12 and newer.
- On its side, the phone gets the desktop layout.

Android has nothing for these, so they are not in it: recognizing what plays, removing vocals (Sing), the mini player, Discord, keyboard shortcuts, and updates from inside the app.

## If something is wrong

- **The music stops with the screen off.** Some phones end apps they think are idle. Let Ferro run in the background in the phone's battery settings.
- **Something else.** Settings › About › Log files › Open shares the app's log as text. It does not hold your password or your sign-in.

## Building

See [android/README.md](android/README.md).

## License

[GNU General Public License 3.0](LICENSE)
