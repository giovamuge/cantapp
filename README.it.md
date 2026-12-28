<picture>
  <source media="(prefers-color-scheme: dark)" srcset="site/img/cover-it-dark.png">
  <img alt="Cantapp: i tuoi libretti, pronti da suonare" src="site/img/cover-it-light.png">
</picture>

[English](README.md) · **Italiano** · [Sito](https://giovamuge.github.io/cantapp/it/)

**I tuoi libretti, pronti da suonare.** Cantapp trasforma PDF e foto di canzonieri in canzoni: titolo, testo, accordi e ritornelli, sul telefono.

> Non è ancora negli store. È in rifinitura per iPhone e Android; intanto puoi [compilarla](#sviluppo).

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="site/img/index-it-dark.webp">
    <img alt="Un libretto aperto sul suo indice" src="site/img/index-it-light.webp" width="260">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="site/img/song-it-dark.webp">
    <img alt="Un brano con accordi e diagrammi" src="site/img/song-it-light.webp" width="260">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="site/img/setlist-it-dark.webp">
    <img alt="Una scaletta di sei brani" src="site/img/setlist-it-light.webp" width="260">
  </picture>
</p>

## Come funziona

1. Dai a Cantapp un PDF, una foto, un file di testo o ChordPro.
2. Trova i brani: titolo, numero, autore, strofe, ritornelli e accordi, in notazione italiana (Do Re Mi) o inglese (C D E). I pentagrammi restano come immagini.
3. Controlli il risultato e il libretto va sullo scaffale.

## Cosa fa

- **Suonare**: tonalità, capotasto, accordi mostrati o nascosti, diagrammi per chitarra, testo che scorre da solo o segue la voce, pedale Bluetooth, schermo sempre acceso.
- **Cercare**: per titolo, autore, numero o mezzo verso, anche con errori di battitura.
- **Ordinare**: scalette, preferiti, categorie, versioni dello stesso brano raccolte insieme.
- **Correggere**: modifichi un brano con la pagina originale accanto e metti gli accordi toccando le parole.
- **Condividere**: un brano o un libretto come file `.cantapp`, che si apre in Cantapp. Contiene il testo riconosciuto, mai i file originali.

L'app è in italiano, inglese, spagnolo, francese e tedesco.

## Privacy

Pagine, foto e voce vengono lette sul telefono, non su un server. Non ci sono account, pubblicità o statistiche.

Su Android il testo nelle foto lo legge ML Kit di Google: lavora sul telefono, ma [può mandare a Google](https://developers.google.com/ml-kit/terms) dati tecnici di utilizzo, non le tue pagine.

I file `.cantapp` sono cifrati e l'app si accorge se sono stati modificati. La chiave però è dentro l'app: li tiene lontani dalle altre app, non è una protezione anticopia.

## Sviluppo

Serve [Flutter](https://docs.flutter.dev/get-started/install) 3.50.1 o successivo.

```sh
git clone https://github.com/giovamuge/cantapp.git && cd cantapp
(cd packages/song_package && dart run tool/new_key.dart)
flutter pub get
flutter run
```

`new_key.dart` crea la chiave dei file `.cantapp`, che non sta in git: senza, l'app non si compila; con una chiave diversa non si aprono i file già condivisi.

```sh
tool/check.sh      # formato, analisi e tutti i test: gli stessi controlli di ogni pull request
(cd packages/library_database && dart run build_runner build)   # dopo ogni modifica alle tabelle
flutter build apk --release -P dev=true --target-platform android-arm64   # "Cantapp Dev", senza le chiavi di firma
```

Quattro strati, secondo le convenzioni di [Very Good Ventures](https://engineering.verygood.ventures); le dipendenze vanno in una sola direzione: schermate → bloc → repository → dati.

```
lib/                      una cartella per funzione, ognuna con bloc o cubit, view e widgets
  app/ home/              avvio, router, schede
  songs/ songbooks/ songbook/ song/ song_editor/ source/
  search/                 ricerca a tutta pagina
  setlists/ setlist/      scalette ed esecuzione
  import/ share/ received/ settings/
  l10n/arb/               testi dell'app: italiano, inglese, spagnolo, francese, tedesco
packages/
  library_repository/     brani, libretti, scalette
  import_repository/      dalla scelta del file ai brani riconosciuti
  settings_repository/  voice_repository/
  library_database/       drift (SQLite + FTS5)
  library_storage/        archivio privato dei file originali
  songbook_reader/        testo da PDF e immagini
  song_format/            accordi, ChordPro, diagrammi (Dart puro)
  song_package/           formato .cantapp
  app_ui/                 tema, transizioni, componenti
  page_scanner/ voice_input/ opened_files/   plugin nativi
```

- Stato: Bloc e Cubit. Solo `main.dart` conosce i pacchetti di dati; i repository non dipendono tra loro.
- Ogni schermata ha una `Page`, che crea il bloc, e una `View`, che lo usa.
- Prestazioni: le liste caricano solo le colonne di riepilogo, mai il testo completo; il testo del brano è un `SliverList` costruito solo per le righe visibili e riletto solo quando cambia; il database lavora in un isolate in background.

Il sito è in `site/`: HTML e CSS, senza niente da compilare. Per contribuire leggi [CONTRIBUTING.md](CONTRIBUTING.md); per una vulnerabilità, [SECURITY.md](SECURITY.md).

## Licenza

Codice visibile con la [Functional Source License](LICENSE.md): puoi usarlo, modificarlo e distribuirlo per qualsiasi scopo tranne farne un prodotto concorrente. Ogni versione passa ad Apache 2.0 dopo due anni.
