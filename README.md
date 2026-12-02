<p align="center"><img src="logo.png" alt="Navidrome Wrapped logo" width="128"></p>

# Navidrome Wrapped

Your year in music, straight from your own [Navidrome](https://www.navidrome.org/) server. Inspired by Spotify Wrapped.

*Privacy-focussed opensource slopware made in the Netherlands*

Log in with your Navidrome account, pick the libraries you want, and tap through your year as a story:

- Minutes listened, plays, songs, artists and albums
- Your top 20 genres
- Your listening age, based on the release years of your music
- Songs you added this year that you played the most
- Your top artist and top 5 artists
- Your top song and top 5 songs
- Your top 5 albums
- Your year as a book
- A summary you can save as an image

With album covers and artist photos from your own server, in English or Dutch.

<p>
  <img src="docs/screenshots/01-setup.jpg" alt="Choose your libraries" width="200">
  <img src="docs/screenshots/02-intro.jpg" alt="Intro" width="200">
  <img src="docs/screenshots/03-minutes.jpg" alt="Minutes listened" width="200">
  <img src="docs/screenshots/04-genres.jpg" alt="Top genres" width="200">
  <img src="docs/screenshots/05-listening-age.jpg" alt="Listening age" width="200">
  <img src="docs/screenshots/06-top-artist.jpg" alt="Top artist" width="200">
  <img src="docs/screenshots/07-top-artists.jpg" alt="Top 5 artists" width="200">
  <img src="docs/screenshots/08-top-songs.jpg" alt="Top 5 songs" width="200">
  <img src="docs/screenshots/09-top-albums.jpg" alt="Top 5 albums" width="200">
  <img src="docs/screenshots/10-summary.jpg" alt="Summary" width="200">
</p>

*Screenshots made with test data: the artists, songs and covers are made up.*

**Exact or estimated.** Navidrome only remembers how often a song was played, not when. So without extra help, this year's Wrapped counts every play of the songs you played this year. Each time you make a Wrapped, a snapshot is saved on your device, so next year's Wrapped is exact. If you send your plays to [ListenBrainz](https://listenbrainz.org/) (Navidrome can do this for you), you can use that instead: it is exact right away and adds your first song of the year, your year month by month, and your listening habits.

**Privacy.** Your password is only used to talk to your own server. It is never stored or sent anywhere else. Nothing is tracked.

## Use it

- **Android:** download `NavidromeWrapped.apk` from Releases (Android 8.0+), or install it from [Fabians App Store](https://fabian42069.codeberg.page/fabians-app-store/), which also works as an F-Droid repository. The app also works with a server at home on `http://`.
- **Web:** open https://fabian42069.codeberg.page/navidrome-wrapped/ in your browser. The web version only works with a server that uses `https://`.
- **Offline:** download `navidrome-wrapped.html` and open it in your browser.

**Build the APK:** `cd android && ./gradlew assembleDebug`

> ℹ️ The programs I publish are always free and open source. I generate them with AI for no other reason than that I need and use the app myself. I publish them so anyone who wants to can use them too. Because I don't know anything about programming, I probably won't accept merge requests, but feel free to fork the project and make something beautiful out of it.

Not affiliated with Navidrome or Spotify.

License: [GPL-3.0](LICENSE)
