// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get tabSongs => 'Brani';

  @override
  String get tabSongbooks => 'Libretti';

  @override
  String get tabSetlists => 'Scalette';

  @override
  String get tabSettings => 'Impostazioni';

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count brani',
      one: '1 brano',
    );
    return '$_temp0';
  }

  @override
  String get genericErrorTitle => 'Qualcosa è andato storto';

  @override
  String get genericErrorMessage => 'Riprova tra poco.';

  @override
  String get cancel => 'Annulla';

  @override
  String get save => 'Salva';

  @override
  String get delete => 'Elimina';

  @override
  String get rename => 'Rinomina';

  @override
  String get share => 'Condividi';

  @override
  String get close => 'Chiudi';

  @override
  String get back => 'Indietro';

  @override
  String get play => 'Suona';

  @override
  String get noResultsTitle => 'Nessun risultato';

  @override
  String get noResultsMessage => 'Prova con altre parole.';

  @override
  String get songsSearchHint => 'Titolo, verso o numero';

  @override
  String get searchFavoritesHint => 'Cerca nei preferiti';

  @override
  String get searchStartTitle => 'Cosa ti ricordi?';

  @override
  String get searchStartMessage =>
      'Un titolo, un verso o il numero sul libretto. Va bene anche con qualche errore.';

  @override
  String get songsSearchClear => 'Cancella';

  @override
  String get songsFavorites => 'Preferiti';

  @override
  String get songsNoFavoritesTitle => 'Nessun preferito';

  @override
  String get songsNoFavoritesMessage =>
      'Tieni premuto un brano per aggiungerlo ai preferiti.';

  @override
  String get songsEmptyTitle => 'La libreria è vuota';

  @override
  String get songsEmptyMessage =>
      'Importa un libretto: Cantapp riconosce titoli, testi e accordi.';

  @override
  String songNumberInline(String number) {
    return 'n. $number';
  }

  @override
  String get songWithoutSongbook => 'Senza libretto';

  @override
  String get songHasChords => 'Con accordi';

  @override
  String get songFavorite => 'Preferito';

  @override
  String get songAddFavorite => 'Aggiungi ai preferiti';

  @override
  String get songRemoveFavorite => 'Rimuovi dai preferiti';

  @override
  String get songAddToSetlist => 'Aggiungi a una scaletta';

  @override
  String get songAddedToSetlist => 'Aggiunto alla scaletta';

  @override
  String get songEdit => 'Modifica testo e accordi';

  @override
  String get songOriginalPage => 'Pagina originale';

  @override
  String get songOriginalImage => 'Immagine originale';

  @override
  String get songShowWords => 'Mostra le parole';

  @override
  String get songShowScore => 'Mostra lo spartito';

  @override
  String get songScore => 'Spartito';

  @override
  String get songDelete => 'Elimina brano';

  @override
  String get songDeleteMessage =>
      'Il brano verrà rimosso dalla libreria e dalle scalette.';

  @override
  String get songNotFound => 'Brano non trovato';

  @override
  String deleteQuestion(String name) {
    return 'Eliminare \"$name\"?';
  }

  @override
  String get sheetKey => 'Tonalità';

  @override
  String sheetKeyValue(String key) {
    return 'Tonalità $key';
  }

  @override
  String sheetCapoValue(int fret) {
    return 'Capotasto $fret';
  }

  @override
  String get sheetKeyAndText => 'Tonalità e testo';

  @override
  String get sheetText => 'Testo';

  @override
  String get sheetTextSize => 'Dimensione del testo';

  @override
  String get sheetScrollStart => 'Scorrimento automatico';

  @override
  String get sheetScrollStop => 'Ferma scorrimento';

  @override
  String get sheetSlower => 'Più lento';

  @override
  String get sheetFaster => 'Più veloce';

  @override
  String sheetSpeed(int level) {
    return 'Velocità $level';
  }

  @override
  String get sheetFollowStart => 'Segui la voce';

  @override
  String get sheetFollowStop => 'Smetti di seguire la voce';

  @override
  String get sheetFollowDenied =>
      'Per seguire la voce consenti l\'uso del microfono nelle Impostazioni.';

  @override
  String get sheetFollowNoLyrics => 'Questo brano non ha un testo da seguire.';

  @override
  String get sheetFollowUnavailable => 'Microfono non disponibile.';

  @override
  String get sheetChorus => 'Ritornello';

  @override
  String get optionsOriginalKey => 'Torna alla tonalità originale';

  @override
  String get optionsKeyDown => 'Abbassa di un semitono';

  @override
  String get optionsKeyUp => 'Alza di un semitono';

  @override
  String get optionsCapo => 'Capotasto';

  @override
  String get optionsNoCapo => 'No';

  @override
  String get optionsCapoDown => 'Capotasto più in basso';

  @override
  String get optionsCapoUp => 'Capotasto più in alto';

  @override
  String get optionsShowChords => 'Mostra accordi';

  @override
  String get optionsItalianNames => 'Nomi italiani';

  @override
  String chordMajor(String note) {
    return '$note maggiore';
  }

  @override
  String chordMinor(String note) {
    return '$note minore';
  }

  @override
  String get chordSimplified => 'Posizione semplificata.';

  @override
  String chordFrets(String frets) {
    return 'tasti $frets';
  }

  @override
  String get chordMutedString => 'muta';

  @override
  String chordLabel(String name, String frets) {
    return 'Accordo $name, $frets';
  }

  @override
  String get editorTitle => 'Modifica brano';

  @override
  String get editorTitleMissing => 'Il titolo è obbligatorio';

  @override
  String get editorLeaveTitle => 'Uscire senza salvare?';

  @override
  String get editorLeaveMessage => 'Le modifiche andranno perse.';

  @override
  String get editorLeaveConfirm => 'Esci';

  @override
  String get editorTitleField => 'Titolo';

  @override
  String get editorArtistField => 'Autore (facoltativo)';

  @override
  String get editorBodyField => 'Testo e accordi';

  @override
  String get editorHelp =>
      'Puoi incollare un testo con gli accordi scritti sopra le parole: Cantapp li mette al loro posto, tra parentesi quadre. Lascia una riga vuota tra le strofe e scrivi Ritornello o Bridge sopra quelle parti.';

  @override
  String get songbooksImport => 'Importa';

  @override
  String get songbooksEmptyTitle => 'Nessun libretto';

  @override
  String get songbooksEmptyMessage =>
      'Scansiona le pagine di un libretto di carta, oppure importa un PDF, delle foto o un testo.';

  @override
  String get songbooksAdd => 'Aggiungi un libretto';

  @override
  String get songbookIndex => 'Indice';

  @override
  String get songbookOriginal => 'Originale';

  @override
  String get songbookRename => 'Rinomina libretto';

  @override
  String get songbookDeleteMessage =>
      'Verranno eliminati il libretto, il file originale e tutti i suoi brani.';

  @override
  String get songbookEmptyTitle => 'Nessun brano';

  @override
  String get songbookEmptyMessage => 'Questo libretto è vuoto.';

  @override
  String get songbookGoToNumber => 'Vai al numero';

  @override
  String get songbookSearch => 'Cerca nel libretto';

  @override
  String get songbookSearchClose => 'Chiudi ricerca';

  @override
  String get songbookNumberHint => 'Numero';

  @override
  String get songbookSearchHint => 'Titolo o primo verso';

  @override
  String get sourceMissingTitle => 'File non disponibile';

  @override
  String get sourceMissingMessage => 'Il file originale non è più presente.';

  @override
  String get setlistsNewTitle => 'Nuova scaletta';

  @override
  String get setlistsNewHint => 'Es. Messa di domenica';

  @override
  String get setlistsCreate => 'Crea';

  @override
  String get setlistsEmptyTitle => 'Nessuna scaletta';

  @override
  String get setlistsEmptyMessage =>
      'Prepara l\'ordine dei brani per una celebrazione, una prova o un concerto e scorrili in sequenza, anche con la pedaliera.';

  @override
  String get setlistRename => 'Rinomina scaletta';

  @override
  String get setlistDeleteMessage => 'I brani restano nella libreria.';

  @override
  String get setlistEdit => 'Modifica';

  @override
  String get setlistEditDone => 'Fine';

  @override
  String setlistContinue(int number) {
    return 'Continua dal $number';
  }

  @override
  String get setlistRestart => 'Ricomincia da capo';

  @override
  String get setlistPlayed => 'Già suonato';

  @override
  String setlistRemoveSong(String title) {
    return 'Togli $title';
  }

  @override
  String setlistMoveSong(String title) {
    return 'Sposta $title';
  }

  @override
  String get setlistAddSongs => 'Aggiungi brani';

  @override
  String get setlistEmptyTitle => 'Scaletta vuota';

  @override
  String get setlistEmptyMessage =>
      'Aggiungi i brani nell\'ordine in cui li suonerai.';

  @override
  String get setlistSearchSong => 'Cerca un brano';

  @override
  String setlistPosition(int index, int count) {
    return '$index di $count';
  }

  @override
  String setlistNext(String title) {
    return 'Poi: $title';
  }

  @override
  String get settingsLook => 'Aspetto';

  @override
  String get settingsThemeLight => 'Chiaro';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeDark => 'Palco';

  @override
  String get settingsChords => 'Accordi';

  @override
  String get settingsNotation => 'Nomi degli accordi';

  @override
  String get settingsShowChords => 'Mostra gli accordi';

  @override
  String get settingsPlaying => 'Durante l\'esecuzione';

  @override
  String get settingsStageTitle => 'Tocca lo spartito per la modalità palco';

  @override
  String get settingsStageMessage =>
      'Nasconde barre e comandi; avvicina due dita per ingrandire.';

  @override
  String get settingsPedalTitle => 'Pedaliera e tastiera';

  @override
  String get settingsPedalMessage =>
      'Pagina giù / freccia giù: avanti (a fine brano passa al successivo della scaletta). Pagina su / freccia su: indietro. Invio: scorrimento automatico.';

  @override
  String get settingsLegal => 'Note legali';

  @override
  String get settingsLegalText =>
      'Cantapp non fornisce né distribuisce brani: è un contenitore per i libretti che importi tu. I file originali restano nella memoria privata dell\'app e non vengono mai condivisi. Le condivisioni contengono solo il testo estratto, cifrato e leggibile esclusivamente da Cantapp. Testi e musiche appartengono ai rispettivi autori: condividi solo contenuti che hai il diritto di usare.';

  @override
  String shareMessage(String name) {
    return 'Apri con Cantapp: $name';
  }

  @override
  String get shareFailed =>
      'Non è stato possibile preparare la condivisione. Riprova.';

  @override
  String get sharedSongbookTitle => 'Condivisione';

  @override
  String get importTitle => 'Nuovo libretto';

  @override
  String get importMessage =>
      'Cantapp legge le pagine e trova titoli, testi e accordi.';

  @override
  String get importScan => 'Scansiona le pagine';

  @override
  String get importScanMessage => 'Con la fotocamera, un foglio dopo l\'altro';

  @override
  String get importScanUnavailable => 'Non disponibile su questo dispositivo';

  @override
  String get importFile => 'Scegli un file';

  @override
  String get importFileMessage => 'PDF, testo, ChordPro o condivisione Cantapp';

  @override
  String get importPhotos => 'Usa delle foto';

  @override
  String get importPhotosMessage => 'Diventano le pagine di un solo libretto';

  @override
  String importPhotosName(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Foto del $dateString';
  }

  @override
  String importScanName(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Scansione del $dateString';
  }

  @override
  String get importTipLight => 'Cerca una buona luce, senza ombre sul foglio.';

  @override
  String get importTipFlat => 'Tieni la pagina più piatta possibile.';

  @override
  String get importTipFrame =>
      'Inquadra una pagina alla volta: lo scatto è automatico. Quando hai finito tocca Salva.';

  @override
  String get importScanStart => 'Inizia la scansione';

  @override
  String get importCameraDenied =>
      'Per scansionare, consenti la fotocamera a Cantapp nelle Impostazioni del telefono.';

  @override
  String get importPagesFailed => 'Le pagine non sono state salvate. Riprova.';

  @override
  String get importPickerFailed =>
      'Non è stato possibile aprire la selezione. Riprova.';

  @override
  String get importPhaseQueued => 'In coda';

  @override
  String get importPhaseReading => 'Lettura…';

  @override
  String importPhasePages(int percent) {
    return 'Lettura pagine $percent%';
  }

  @override
  String get importPhaseAnalyzing => 'Riconoscimento titoli e accordi…';

  @override
  String get importPhaseSaving => 'Salvataggio…';

  @override
  String importPhaseDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count brani importati',
      one: '1 brano importato',
    );
    return '$_temp0';
  }

  @override
  String get importOpen => 'Apri';

  @override
  String get importCanClose => 'Puoi chiudere: la lettura continua da sola.';

  @override
  String get importReadingTitle => 'Leggo le pagine';

  @override
  String get importSearchingTitle => 'Cerco i brani';

  @override
  String get importPreparingTitle => 'Preparo il libretto';

  @override
  String importQueue(int index, int count) {
    return 'File $index di $count';
  }

  @override
  String get importStepPages => 'Lettura delle pagine';

  @override
  String get importStepSongs => 'Titoli, testi e accordi';

  @override
  String get importStepSongbook => 'Libretto';

  @override
  String importStepPage(int page, int count) {
    return '$page di $count';
  }

  @override
  String get importStepDone => 'Fatto';

  @override
  String get importNameTitle => 'Nome del libretto';

  @override
  String get importOpenSongbook => 'Apri il libretto';

  @override
  String get importChangeName => 'Cambia nome';

  @override
  String get importReadyTitle => 'Il libretto è pronto';

  @override
  String importReadyMany(int count) {
    return '$count libretti pronti';
  }

  @override
  String importOnlyLyrics(String songs) {
    return '$songs, solo testo.';
  }

  @override
  String importAllChords(String songs) {
    return '$songs con gli accordi.';
  }

  @override
  String importSomeChords(String songs, int count) {
    return '$songs, $count con gli accordi.';
  }

  @override
  String importAllScores(String songs) {
    return '$songs con lo spartito.';
  }

  @override
  String importSomeScores(String songs, int count) {
    return '$songs, $count con lo spartito.';
  }

  @override
  String importTotal(String songs) {
    return 'In tutto $songs.';
  }

  @override
  String importNotRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file non sono stati letti.',
      one: 'Un file non è stato letto.',
    );
    return '$_temp0';
  }

  @override
  String get importGoToSongbooks => 'Vai ai libretti';

  @override
  String get importRetry => 'Riprova';

  @override
  String get importFailedTitle => 'Non riesco a leggerlo';

  @override
  String get importErrorUnsupported => 'Questo tipo di file non è supportato.';

  @override
  String get importErrorNoText => 'Nessun testo riconosciuto nel file.';

  @override
  String get importErrorTooLarge =>
      'Il file è troppo grande per essere una condivisione.';

  @override
  String get importErrorUnknownPackage =>
      'Il file non è una condivisione di Cantapp.';

  @override
  String get importErrorNewerVersion =>
      'Condivisione creata con una versione più recente di Cantapp: aggiorna l\'app.';

  @override
  String get importErrorDamaged =>
      'Il file è danneggiato o è stato modificato.';

  @override
  String get importErrorEmptyPackage => 'La condivisione non contiene brani.';

  @override
  String get importErrorUnreadable =>
      'Il file potrebbe essere rovinato o protetto. Prova con un altro.';

  @override
  String get songsAdd => 'Aggiungi un brano';

  @override
  String get editorWords => 'Testo';

  @override
  String get editorChords => 'Accordi';

  @override
  String get editorChordsHelp => 'Tocca una parola per metterci un accordo.';

  @override
  String get editorNoWords => 'Scrivi prima il testo, poi metti gli accordi.';

  @override
  String get editorOriginalShow => 'Mostra l\'originale';

  @override
  String get editorOriginalHide => 'Nascondi l\'originale';

  @override
  String get editorSongbook => 'Libretto';

  @override
  String editorChordOn(String word) {
    return 'Accordo su \"$word\"';
  }

  @override
  String get editorChordAlone => 'Accordo';

  @override
  String get editorChordsUsed => 'In questo brano';

  @override
  String get editorChordsAll => 'Tutti';

  @override
  String get editorChordRemove => 'Togli accordo';

  @override
  String get importWrite => 'Scrivi o incolla un brano';

  @override
  String get importWriteMessage => 'Senza file: solo il testo e gli accordi';

  @override
  String get receivedTitle => 'Ricevuto';

  @override
  String get receivedAdd => 'Aggiungi alla libreria';

  @override
  String songVersions(int count) {
    return '$count versioni';
  }

  @override
  String get sheetHideChords => 'Nascondi accordi';

  @override
  String get editorCompleteChords => 'Completa gli accordi';

  @override
  String get editorCheckChords =>
      'Controlla gli accordi proposti: tocca quelli da cambiare, poi conferma.';

  @override
  String editorAcceptChords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Conferma $count accordi',
      one: 'Conferma 1 accordo',
    );
    return '$_temp0';
  }

  @override
  String get editorDiscardChords => 'Scarta gli accordi proposti';

  @override
  String get categories => 'Categorie';

  @override
  String get categoriesAll => 'Tutti i brani';

  @override
  String get categoriesEmptyTitle => 'Nessuna categoria';

  @override
  String get categoriesEmptyMessage =>
      'Le categorie arrivano dagli indici dei libretti. Puoi anche metterle tu, dal menu di un brano.';

  @override
  String get categoryNew => 'Nuova categoria';

  @override
  String get categoryNewHint => 'Ingresso, Natale, Matrimonio…';

  @override
  String get categoryRename => 'Rinomina categoria';

  @override
  String get categoryDeleteMessage => 'I brani restano nella libreria.';

  @override
  String get categoryEmptyTitle => 'Nessun brano';

  @override
  String get categoryEmptyMessage => 'In questa categoria non ci sono brani.';
}
