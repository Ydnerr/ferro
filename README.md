<div align="center">
  <img src="assets/icon/icon.png" alt="Aeri app icon" width="96">
  <h1>Aeri for phones</h1>
  <p><strong>YouTube Music on a Linux phone, without a browser.</strong></p>
</div>

> **This is a changed version.** [Aeri](https://github.com/grapedjuice/ytm-rs) is made by grapedjuice and its contributors, for Windows, macOS and Linux desktops. This branch gives it a layout for phones and makes it run on musl (Alpine, postmarketOS). It is not an official release: please report problems with the phone version [here](https://github.com/Ydnerr/pmos-build/issues), not to the original. First changed on December 22, 2026, on top of commit [`6401346`](https://github.com/grapedjuice/ytm-rs/commit/64013465633b47a5571377937e301a7be4128304); every change is a commit of its own in this branch.

<table>
  <tr>
    <td align="center"><img src="docs/phone/now-playing.jpg" width="230" alt="Now playing: the album cover, the seek line, the buttons, and Cover, Lyrics, Up next and Related along the bottom"><br>Now playing</td>
    <td align="center"><img src="docs/phone/up-next.jpg" width="230" alt="Up next: the songs that follow, with autoplay on"><br>Up next</td>
    <td align="center"><img src="docs/phone/related.jpg" width="230" alt="Related: songs like the one playing"><br>Related</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/phone/lock-screen.jpg" width="230" alt="The lock screen with a player card: cover, title, artist, previous, pause, next and a line to seek on"><br>On the lock screen</td>
    <td align="center"><img src="docs/phone/shade.jpg" width="230" alt="The notification shade with the same player card"><br>In the notification shade</td>
    <td align="center"><img src="docs/phone/home-screen.jpg" width="230" alt="The home screen with Aeri's icon and a note in the status bar"><br>On the home screen</td>
  </tr>
</table>

Screenshots from a Redmi 4A. The player card on the lock screen and in the shade is the phone's, not Aeri's: Aeri says what plays through MPRIS, and any shell that listens can show it. In Cheip OS that is [a patch](https://github.com/Ydnerr/pmos-build/blob/main/patches/shell/app-music.patch) for now.

## What is different

- **Made for a thumb.** Home, Explore, Library and Settings are tabs along the bottom, under a row with the song playing. In Now playing, the same place holds the seek line, the buttons, and Cover, Lyrics, Up next and Related.
- **Fits a small screen.** The desktop layout needs 760 points, this one is made for 360. In Settings a control that has no room beside its text goes under it.
- **The phone's Back button** closes a menu, a category, a page, one step at a time, and goes to the home screen from the first page.
- **Goes easy on the phone.** What only moves along with the music is drawn 10 to 20 times a second instead of 30 to 60, and the package starts it without the animated background. On a Redmi 4A a song takes about 5% of the CPU and 160 MB of memory.
- **The phone's volume buttons** alone say how loud it plays.
- **Runs on musl.** yt-dlp comes from the system. Sing (turning the singer down) is left out, because what it needs is built for glibc.

On a desktop nothing changes. Everything else is as in [the original](https://github.com/grapedjuice/ytm-rs#features).

## Tested on

| Phone | System | |
| --- | --- | --- |
| Xiaomi Redmi 4A (Snapdragon 425, Adreno 308, 2 GB) | [Cheip OS](https://github.com/cheipstudio-cmyk/cheip-os) on postmarketOS edge | search, playback, music with the screen off and behind other apps, media controls |

## Building

The recipe for Alpine and postmarketOS is an `APKBUILD` in [`packages/ytm-rs`](https://github.com/Ydnerr/pmos-build/tree/aeri/packages/ytm-rs) of the repository that builds the phone's image. Elsewhere it builds like [the original](https://github.com/grapedjuice/ytm-rs#building-from-source).

The phone layout is on by itself in Cheip OS. On any other phone or desktop, start it with `YTM_PHONE=1` (and `YTM_PHONE=0` keeps the desktop's).

## License

[GPL-3.0](LICENSE), like the original. The authors of Aeri are in the commit history, and [its README](https://github.com/grapedjuice/ytm-rs#acknowledgements) credits what it is built on.

Aeri is an unofficial YouTube Music client, not made or endorsed by Google.
