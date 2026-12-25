# Privacy

Ferro has no accounts and no servers of its own, and collects nothing about you. It has no analytics, telemetry or crash reports. It talks to the services below and to audio sources you add yourself, only for the features that need them. Each of them sees your IP address, or your proxy's if you use one.

Always:

- **YouTube Music and Google** (`music.youtube.com`, `youtube.com`, `youtubei.googleapis.com`, `googlevideo.com`, `googleusercontent.com`, `ytimg.com`, `ggpht.com`, `accounts.google.com`) for browsing, playback, pictures, likes, playlists, uploads and sign-in.
- **Lyrics**: Unison (`unison.betterlyrics.org`) receives the YouTube ID, title, artist, album and length of the songs you play. LRCLIB (`lrclib.net`) receives their title and artist. Lyrics are then kept on your phone.
- **GitHub** (`github.com`), once a day at most, to see whether a newer version of Ferro is out, and `api.github.com` for the notes on what changed when they are shown. It gets your IP address and Ferro's name and version. Settings › About › Automatic updates turns the daily check off.

Only when you turn it on, connect it or use it:

- **NetEase Cloud Music** (`music.163.com`), once you turn it on as a source of lyrics, receives the title and artist of the songs you play.
- **SponsorBlock** (`sponsor.ajay.app`), once you turn it on, receives the first four characters of a hash of the video's ID, to find the parts of music videos that aren't music. It never sees which video is playing.
- **Translation and romanization of lyrics**: Unison and Google Translate (`translate.googleapis.com`, `clients5.google.com`) receive the lines of the lyrics.
- **ListenBrainz** (`api.listenbrainz.org`, or the server you enter), once you connect your account, receives the songs you play (title, artist, album, length, YouTube Music link and when).
- **Spotify** (`spotify.com`), when you use **Transfer from Spotify**, to read the playlists you pick. The transfer also downloads a public file it needs from `code.thetadev.de`.
- **Music links you paste** from Spotify (`open.spotify.com`, `spotify.link`), Apple Music (`itunes.apple.com`), Shazam (`amp.shazam.com`) or TikTok (`www.tiktok.com`, `vm.tiktok.com`, `vt.tiktok.com`): that service is asked for the song, album or video in the link, by its ID. A Shazam or TikTok link's song can also be looked up on Apple Music, or a TikTok link's on Spotify. The title and artist are then searched for on YouTube Music.
- **Speakers on your network**, with **Find speakers on your network** on: the app looks for them, and the one you pick receives the music you play. Nothing of this leaves your network.
- **Audio sources you add**: Ferro comes with none. One you add is asked what it is and sent a fixed test search, none of your songs. While it's switched on, it receives the title and artist of the songs you play and the ones up next, and, with **Download from sources** on, of the songs you download.

## On your phone

These are in the app's own folder, which other apps can't read, and go when you uninstall Ferro:

- Your sign-ins to Google and Spotify, and the addresses of the audio sources you add.
- **Listening history**: which songs you play, when, and how much of each, for Song mix and your statistics. It is never sent anywhere. You can turn it off, export it or clear it under Settings › Storage. Each play carries a short code made from your account (a hash, not the ID itself), to tell accounts apart, and exports include it.
- Pictures, lyrics and songs kept so they aren't fetched again, your settings, and the log. The log leaves your phone only when you share it from Settings › About.

Songs kept for offline are in `Android/data/io.github.ydnerr.ferro`, and go with the app too. Before Android 11, other apps may be able to read them there.

What you export (a playlist, your settings, your listening history) goes to your phone's Download folder. It stays there when you uninstall Ferro, and other apps that may read your files can read it. Before Android 11 it goes to `Android/data/io.github.ydnerr.ferro` instead.

Ferro is a modified version of [Aeri](https://github.com/grapedjuice/ytm-rs). It doesn't use Aeri's servers for lyrics, Listen together or themes.
