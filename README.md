# Cantapp

Libreria e lettore di libretti musicali per musicisti. Importa PDF, foto di pagine, file di testo e ChordPro; riconosce titoli, testi e accordi; li mostra pronti da suonare.

## Funzionalità

- **Import**: PDF letti nativamente con PDFium (`pdfrx`), con OCR sul dispositivo (ML Kit) per le pagine scansionate e le foto; `.txt` e ChordPro (`.cho`, `.chopro`, `.chordpro`, `.crd`, `.pro`).
- **Riconoscimento**: titoli (dalla dimensione del font, dalla numerazione o dalle righe in maiuscolo), numero e autore, intestazioni e numeri di pagina ripetuti, righe di accordi sopra il testo convertite in ChordPro, ritornelli, tonalità stimata. Gli accordi possono essere in notazione italiana (Do Re Mi) o inglese (C D E).
- **Lettore**: trasposizione, capotasto, notazione italiana o inglese, accordi mostrabili o nascosti, pinch-to-zoom, scorrimento automatico a velocità regolabile, modalità palco (a schermo intero e senza standby), pedaliera Bluetooth e tastiera, diagrammi degli accordi per chitarra, pagina originale del PDF.
- **Libreria**: ricerca tutta sul dispositivo (SQLite FTS5) su titolo, autore, testo e numero: ignora gli accenti, perdona gli errori di battitura e mostra il verso trovato; preferiti; scalette riordinabili da suonare in sequenza.
- **Editor**: correzione di un brano con la pagina originale a fianco, accordi messi toccando le parole, brani scritti o incollati a mano.
- **Condivisione**: file `.cantapp` con il solo testo estratto (mai gli originali), compresso e cifrato con AES-GCM. Toccandolo si apre Cantapp, che ne mostra il contenuto prima di aggiungerlo. Solo Cantapp può aprirlo, e l'app si accorge se è stato modificato. La chiave è contenuta nell'app: il file resta illeggibile per le altre app, ma non è un DRM.

## Architettura

Quattro strati, secondo le convenzioni di [Very Good Ventures](https://engineering.verygood.ventures). Le dipendenze vanno in una sola direzione: schermate → bloc → repository → dati.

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

## Sviluppo

```sh
flutter pub get
(cd packages/song_package && dart run tool/new_key.dart)   # solo la prima volta
flutter test                                    # app
(cd packages/library_repository && dart test)   # un pacchetto; flutter test se usa Flutter
(cd packages/library_database && dart run build_runner build)   # dopo ogni modifica alle tabelle
flutter run
flutter build apk --release -P dev=true --target-platform android-arm64   # "Cantapp Dev": prova Android senza le chiavi
```

Due file restano fuori da git e servono a chi pubblica l'app:

- `packages/song_package/lib/src/package_key.dart`: la chiave dei file `.cantapp`. Senza, l'app non si compila; con una chiave diversa non si aprono i file già condivisi.
- `android/key.properties`: la firma Android, dal modello `android/key.properties.example`.
