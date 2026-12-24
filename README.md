<div align="center">
  <img src="assets/icon/icon.png" alt="Aeri app icon" width="96">
  <h1>Aeri for phones</h1>
  <p><strong>YouTube Music on a Linux phone, without a browser.</strong></p>
</div>

> **This is a changed version.** [Aeri](https://github.com/grapedjuice/ytm-rs) is made by grapedjuice and its contributors, for Windows, macOS and Linux desktops. This branch gives it a layout for phones and makes it run on musl (Alpine, postmarketOS). It is not an official release: please report problems with the phone version [here](https://github.com/Ydnerr/Rolex_cheip_build/issues), not to the original. First changed on December 22, 2026, on top of commit [`6401346`](https://github.com/grapedjuice/ytm-rs/commit/64013465633b47a5571377937e301a7be4128304); every change is a commit of its own in this branch.

**[Download](https://github.com/Ydnerr/ytm-rs/releases/latest)** · [Install](#install) · [On Cheip OS](#on-cheip-os) · [Update and remove](#update-and-remove) · [If something is wrong](#if-something-is-wrong) · [What is different](#what-is-different) · [The patches](#the-patches) · [Build it yourself](#build-it-yourself)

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

Screenshots from a Redmi 4A. The player card on the lock screen and in the shade is the phone's, not Aeri's: Aeri says what plays through MPRIS, and any shell that listens can show it. In Cheip OS that is [a patch](https://github.com/Ydnerr/Rolex_cheip_build/blob/main/patches/shell/app-music.patch) for now.

## Install

It needs a 64-bit phone (`uname -m` says `aarch64`) with postmarketOS edge or Alpine edge. This is an Alpine package: its `.apk` is not an Android app and does not install on Android.

Type these on the phone, in a terminal or over SSH.

**1. Download the package**

```sh
wget https://github.com/Ydnerr/ytm-rs/releases/download/phone-0.5.0-beta1/ytm-rs-0.5.0_git20261222-r0.apk
```

**2. Check that it is the right file**

```sh
sha256sum ytm-rs-0.5.0_git20261222-r0.apk
```

It has to say `927509fcfc06de5804ea08c308321dbe284f31cf6184f6413a3527224714b647`.

**3. See what would change.** Nothing is installed yet:

```sh
sudo apk update
```

```sh
sudo apk add --simulate --allow-untrusted ./ytm-rs-0.5.0_git20261222-r0.apk
```

`Installing` is what Aeri needs: WebKitGTK to sign in, GStreamer, Node.js, yt-dlp. On a bare Alpine that is about 500 MB, and less where part of it is there already. `Upgrading` a library or two is normal on edge. Stop if a line says `Purging` or `Downgrading`, or names your kernel (`linux-...`).

**4. Install it**

```sh
sudo apk add --allow-untrusted ./ytm-rs-0.5.0_git20261222-r0.apk
```

`--allow-untrusted` is there because the package is signed with a key made for one build and thrown away after it. What tells that the file is the right one is step 2.

**5. Open it**

- **Cheip OS:** its shell has to be patched before the icon shows up, see [below](#on-cheip-os).
- **Phosh, Plasma Mobile and others:** nobody has tried them yet. There the phone layout has to be asked for, in a terminal on the phone:

  ```sh
  YTM_PHONE=1 ytm-rs
  ```

  To have the icon do that too:

  ```sh
  mkdir -p ~/.local/share/applications
  ```

  ```sh
  sed 's/^Exec=/Exec=env YTM_PHONE=1 /' /usr/share/applications/ytm-rs.desktop > ~/.local/share/applications/ytm-rs.desktop
  ```

It plays without an account. Signing in is under Settings, Account, and has not been tried on a phone yet.

## On Cheip OS

The package alone is not enough there. Cheip OS shows only the Linux apps it has a list of, and stops them when they are out of sight. These patches to its shell change that. They are not part of Cheip OS, and live in [`patches/shell`](https://github.com/Ydnerr/Rolex_cheip_build/tree/main/patches/shell) of the repository that builds the image for the Redmi 4A.

| Patch | What it does |
| --- | --- |
| `aeri` | Aeri's icon on the home screen, its window drawn by the GPU, the Google sign-in window on top of the app, music that goes on out of sight, and Back that goes home from the first page |
| `app-music` | The player card on the lock screen and in the shade, for any app that says what it plays (MPRIS) |
| `kept-awake` | An app under *Keep running* also goes on when you leave it, not only with the screen off |
| `linux-sandbox` | Linux apps open on phones where `/dev/media` is a folder, such as the Redmi 4A |
| `android-windows` | Several windows of one app are drawn together. `aeri` is built on it |
| `dead-app-picture`, `ended-apps` | Two small repairs in the same places |

### Redmi 4A

GitHub builds the image with all of this for you, for free:

1. [Fork Rolex_cheip_build](https://github.com/Ydnerr/Rolex_cheip_build/fork).
2. In your fork, open **Actions** and turn the workflows on.
3. Pick **Build rolex (pure)**, then **Run workflow**. Set `aeri` and `wifi_fix` to `true` and leave the rest of the form as it is. The first build takes about an hour and a half, the next ones less.
4. At the bottom of the finished run is `xiaomi-rolex-image`, with Aeri in it. How to unpack and flash it, and what never to flash, is in [that repository's README](https://github.com/Ydnerr/Rolex_cheip_build#unpack). **Flashing erases everything on the phone.**

`wifi_fix` builds the kernel with a patch for the phone's Wi-Fi. Without it most packets are lost, and you hear that as gaps in the music. postmarketOS' own kernel [does not have it yet](https://gitlab.nura.eco/nura/pmaports/-/work_items/5127).

A phone that already runs that image does not have to be flashed again: [install the package](#install) and change the shell, and your files stay. The shell is in the same run, as `port-shell-aarch64`, for three days. Copy `cheip-shell-aarch64` from it to the phone, then:

```sh
sudo cp -n /usr/bin/cheip-shell /usr/bin/cheip-shell.before
```

```sh
sudo install -m 755 cheip-shell-aarch64 /usr/bin/cheip-shell
```

```sh
sudo reboot
```

If the screen stays dark, go back to the old one over SSH:

```sh
sudo install -m 755 /usr/bin/cheip-shell.before /usr/bin/cheip-shell
```

```sh
sudo reboot
```

### Another 64-bit phone

Nobody has tried this yet. The patches go on Cheip OS' own source, and `apply.sh` knows their order:

```sh
git clone https://github.com/cheipstudio-cmyk/cheip-os.git
git clone https://github.com/Ydnerr/Rolex_cheip_build.git
cd cheip-os
git checkout 41e5227
sh ../Rolex_cheip_build/patches/shell/apply.sh
```

`41e5227` is the commit they were made on. From there it builds [like any Cheip OS](https://github.com/cheipstudio-cmyk/cheip-os/blob/main/docs/DEVELOPMENT.md).

## Update and remove

**Aeri for phones does not update itself, and does not say when a new version is out.** Each new version of [the original](https://github.com/grapedjuice/ytm-rs/releases) needs the changes of this branch put on it again and a package built from that, so new packages come later than the original, and not for every version. With **Watch > Custom > Releases** at the top of this page, GitHub tells you when there is one.

To update, do steps 1 to 4 with the new package. It goes over the old one. Settings, sign-in and downloads stay.

Alpine edge moves on as well. If `apk upgrade` stops and names `ytm-rs`, a library that Aeri needs has changed. Remove Aeri, upgrade, and wait for a newer package or [ask for one](https://github.com/Ydnerr/Rolex_cheip_build/issues).

To remove it:

```sh
sudo apk del ytm-rs
```

That leaves your own files: downloaded songs in `~/Music/Aeri`, and settings and sign-in in `~/.local/share/ytm-rs` (on Cheip OS `~/.local/share/cheip-apps/linux.ytm-rs`). Delete those folders to be rid of them too.

## If something is wrong

**`apk` says `unable to select packages`.** The phone is not on edge, or edge has moved on since the package was built. Open an issue, or [build it yourself](#build-it-yourself).

**There is no icon on Cheip OS.** The shell is not patched, see [On Cheip OS](#on-cheip-os).

**It shows the desktop's layout, too wide for the screen.** Start it with `YTM_PHONE=1`, as in step 5.

**The music stops when you leave the app or the screen goes off (Cheip OS).** Settings, Battery, *Keep running*: tick Aeri. It is on by itself only until you choose something there.

**It plays, but there is no sound (Redmi 4A with Cheip OS).** The sound card takes 24-bit sound and stays silent. The image above already has the cure. Elsewhere, make this file and open Aeri again:

```sh
sudo mkdir -p /etc/alsa/conf.d
```

```sh
sudo tee /etc/alsa/conf.d/50-rolex.conf > /dev/null <<'EOF'
pcm.!default {
	type plug
	slave {
		pcm "hw:0,0"
		format S16_LE
	}
}
ctl.!default {
	type hw
	card 0
}
EOF
```

**It closes by itself, or a song does not play.** The log says why:

```sh
cat ~/.local/share/ytm-rs/aeri.log
```

On Cheip OS it is in the app's own folder:

```sh
cat ~/.local/share/cheip-apps/linux.ytm-rs/.local/share/ytm-rs/aeri.log
```

Report it [here](https://github.com/Ydnerr/Rolex_cheip_build/issues), with the phone, the system, and that log. Read the log through before you post it.

## What is different

- **Made for a thumb.** Home, Explore, Library and Settings are tabs along the bottom, under a row with the song playing. In Now playing, the same place holds the seek line, the buttons, and Cover, Lyrics, Up next and Related.
- **Fits a small screen.** The desktop layout needs 760 points, this one is made for 360. In Settings a control that has no room beside its text goes under it.
- **The phone's Back button** closes a menu, a category, a page, one step at a time, and goes to the home screen from the first page.
- **Home starts with your songs.** Song mix has the last 20 you played, in rows to swipe through, with one button to play them all. The other shelves stop at a card's edge.
- **Goes easy on the phone.** What only moves along with the music is drawn 10 to 20 times a second instead of 30 to 60, and the package starts it without the animated background. On a Redmi 4A a song takes about 5% of the CPU and 160 MB of memory.
- **The phone's volume buttons** alone say how loud it plays.
- **Gives the sound card back.** Half a second after a pause another app can play, on phones where only one can at a time.
- **Japanese, Chinese and Korean titles** are readable on Alpine, whose fonts are in another place than those of other systems. They need `font-noto-cjk`.
- **Runs on musl.** yt-dlp comes from the system. Sing (turning the singer down) is left out, because what it needs is built for glibc.

On a desktop nothing changes. Everything else is as in [the original](https://github.com/grapedjuice/ytm-rs#features).

## Tested on

| Phone | System | |
| --- | --- | --- |
| Xiaomi Redmi 4A (Snapdragon 425, Adreno 308, 2 GB) | [Cheip OS](https://github.com/cheipstudio-cmyk/cheip-os) on postmarketOS edge | search, playback, music with the screen off and behind other apps, media controls |

## The patches

The changes to Aeri itself are six commits on top of the original's [`6401346`](https://github.com/grapedjuice/ytm-rs/commit/64013465633b47a5571377937e301a7be4128304):

| Commit | What it changes |
| --- | --- |
| [A layout for phones](https://github.com/Ydnerr/ytm-rs/commit/fff6145cbadcd3bc3d61435a8d5b8fcd6ccd3005) | Everything under [What is different](#what-is-different) but the last point. Most of it is in `src/phone.rs` and `src/ui` |
| [musl: the system's yt-dlp, and no Sing](https://github.com/Ydnerr/ytm-rs/commit/5ddf528f64645faa28e3b42e27ef4b44f38538f1) | Two small edits, in `src/ytdlp.rs` and `src/sing/mod.rs` |
| [Titles in Japanese, Chinese and Korean](https://github.com/Ydnerr/ytm-rs/commit/4259f23886fc0fb67f33fb6d4c5441315e5985b5) | One line in `src/theme.rs` |
| [The sound card is free after a pause](https://github.com/Ydnerr/ytm-rs/commit/4cd683e36b35a2482624842d5f2b63317ddefdac) | `src/audio.rs` |
| [Home starts with the songs played last](https://github.com/Ydnerr/ytm-rs/commit/86131097fa3cae29b667837b3b3d53ac5577fcfc) | `src/history.rs`, `src/ui/pages.rs` and `src/ui/widgets.rs` |
| [More of a title fits in its rows](https://github.com/Ydnerr/ytm-rs/commit/21d05ff6d3f875f879990f1b21551d6c428785dc) | `src/ui/widgets.rs` |

To put them on a copy of the original, take them from this branch:

```sh
git clone https://github.com/grapedjuice/ytm-rs.git
cd ytm-rs
git checkout -b phone 6401346
git fetch https://github.com/Ydnerr/ytm-rs.git phone
git cherry-pick fff6145 5ddf528 4259f23 4cd683e 8613109 21d05ff
```

On a newer version of the original it stops where the original has changed the same lines, and those are yours to sort out.

The changes to Cheip OS' shell are listed under [On Cheip OS](#on-cheip-os).

## Build it yourself

- **On GitHub, without a computer:** [fork Rolex_cheip_build](https://github.com/Ydnerr/Rolex_cheip_build/fork), turn on its workflows under **Actions**, and run **Build Aeri (package)**. After half an hour the package is at the bottom of the finished run, as `aeri-apk`.
- **On your own machine:** the recipe is the `APKBUILD` in [`packages/ytm-rs`](https://github.com/Ydnerr/Rolex_cheip_build/tree/main/packages/ytm-rs). It wants Alpine edge on aarch64 (a container will do), and the steps are in [`build-aeri.yml`](https://github.com/Ydnerr/Rolex_cheip_build/blob/main/.github/workflows/build-aeri.yml), *Source of Aeri* and *Build the package*. Not on the phone: it takes half an hour on a server.
- **For a system with glibc**, it builds like [the original](https://github.com/grapedjuice/ytm-rs#building-from-source).

The phone layout is on by itself in Cheip OS. Anywhere else `YTM_PHONE=1` turns it on, and `YTM_PHONE=0` keeps the desktop's.

## License

[GPL-3.0](LICENSE), like the original. The authors of Aeri are in the commit history, and [its README](https://github.com/grapedjuice/ytm-rs#acknowledgements) credits what it is built on.

Aeri is an unofficial YouTube Music client, not made or endorsed by Google.
