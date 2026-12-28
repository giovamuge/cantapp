<picture>
  <source media="(prefers-color-scheme: dark)" srcset="site/img/cover-en-dark.png">
  <img alt="Cantapp: your songbooks, ready to play" src="site/img/cover-en-light.png">
</picture>

**English** · [Italiano](README.it.md) · [Website](https://giovamuge.github.io/cantapp/)

**Your songbooks, ready to play.** Cantapp turns PDFs and photos of song sheets into songs: title, words, chords and choruses, on your phone.

> Not in the stores yet. It is being finished for iPhone and Android; until then you can [build it](#development).

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="site/img/index-en-dark.webp">
    <img alt="A songbook open on its contents" src="site/img/index-en-light.webp" width="260">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="site/img/song-en-dark.webp">
    <img alt="A song with chords and diagrams" src="site/img/song-en-light.webp" width="260">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="site/img/setlist-en-dark.webp">
    <img alt="A setlist of six songs" src="site/img/setlist-en-light.webp" width="260">
  </picture>
</p>

## How it works

1. Give Cantapp a PDF, a photo, a text file or ChordPro.
2. It finds the songs: title, number, author, verses, choruses and chords, in Italian (Do Re Mi) or English (C D E) notation. Staves stay as pictures.
3. You check the result and the songbook goes on the shelf.

## What it does

- **Play**: key, capo, chords shown or hidden, guitar diagrams, text that scrolls by itself or follows your voice, Bluetooth pedal, screen always on.
- **Find**: by title, author, number or half a line, typing mistakes included.
- **Organise**: setlists, favourites, categories, versions of the same song kept together.
- **Fix**: edit a song with the original page beside it, and place chords by tapping words.
- **Share**: a song or a songbook as a `.cantapp` file, which opens in Cantapp. It holds the recognised text, never the original files.

The app speaks English, Italian, Spanish, French and German.

## Privacy

Pages, photos and voice are read on the phone, not on a server. There are no accounts, ads or analytics.

On Android, text in photos is read by Google's ML Kit: it works on the phone, but [may send Google](https://developers.google.com/ml-kit/terms) technical usage data, not your pages.

`.cantapp` files are encrypted and the app notices if one was changed. The key is inside the app, though: it keeps them from other apps, it is not copy protection.

## Development

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50.1 or later.

```sh
git clone https://github.com/giovamuge/cantapp.git && cd cantapp
(cd packages/song_package && dart run tool/new_key.dart)
flutter pub get
flutter run
flutter build apk --release -P dev=true --target-platform android-arm64   # "Cantapp Dev": prova Android senza le chiavi
```

`new_key.dart` makes the key of the `.cantapp` files, which is not in git: without it the app does not build, and with a different key it cannot open files shared before.

```sh
tool/check.sh      # formatting, analysis and every test: the same checks as every pull request
(cd packages/library_database && dart run build_runner build)   # after every change to the tables
flutter build apk --release -P dev=true --target-platform android-arm64   # "Cantapp Dev", without the signing keys
```

Four layers, following [Very Good Ventures](https://engineering.verygood.ventures); dependencies go one way: screens → bloc → repository → data.

```
lib/                      one folder per feature, each with its bloc or cubit, view and widgets
  app/ home/              startup, router, tabs
  songs/ songbooks/ songbook/ song/ song_editor/ source/
  search/                 full-page search
  setlists/ setlist/      setlists and playing them
  import/ share/ received/ settings/
  l10n/arb/               the app's texts: Italian, English, Spanish, French, German
packages/
  library_repository/     songs, songbooks, setlists
  import_repository/      from the chosen file to the recognised songs
  settings_repository/  voice_repository/
  library_database/       drift (SQLite + FTS5)
  library_storage/        private store of the original files
  songbook_reader/        text from PDFs and images
  song_format/            chords, ChordPro, diagrams (pure Dart)
  song_package/           the .cantapp format
  app_ui/                 theme, transitions, components
  page_scanner/ voice_input/ opened_files/   native plugins
```

- State: Bloc and Cubit. Only `main.dart` knows the data packages; repositories do not depend on each other.
- Every screen has a `Page`, which creates the bloc, and a `View`, which uses it.
- Performance: lists load only summary columns, never the full text; a song's text is a `SliverList` built only for the visible lines; the database works in a background isolate.

The website is in `site/`: HTML and CSS, nothing to build. To contribute, read [CONTRIBUTING.md](CONTRIBUTING.md); for a vulnerability, [SECURITY.md](SECURITY.md).

## Licence

Source-available under the [Functional Source License](LICENSE.md): use, change and redistribute it for any purpose except making a competing product. Each version becomes Apache 2.0 after two years.
