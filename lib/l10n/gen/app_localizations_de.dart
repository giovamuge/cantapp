// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get tabSongs => 'Lieder';

  @override
  String get tabSongbooks => 'Hefte';

  @override
  String get tabSetlists => 'Setlists';

  @override
  String get tabSettings => 'Einstellungen';

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lieder',
      one: '1 Lied',
    );
    return '$_temp0';
  }

  @override
  String get genericErrorTitle => 'Etwas ist schiefgelaufen';

  @override
  String get genericErrorMessage => 'Versuche es gleich noch einmal.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Sichern';

  @override
  String get delete => 'Löschen';

  @override
  String get rename => 'Umbenennen';

  @override
  String get share => 'Teilen';

  @override
  String get close => 'Schließen';

  @override
  String get back => 'Zurück';

  @override
  String get play => 'Spielen';

  @override
  String get noResultsTitle => 'Keine Treffer';

  @override
  String get noResultsMessage => 'Versuche es mit anderen Wörtern.';

  @override
  String get songsSearchHint => 'Titel, Zeile oder Nummer';

  @override
  String get searchFavoritesHint => 'Favoriten durchsuchen';

  @override
  String get searchStartTitle => 'Woran erinnerst du dich?';

  @override
  String get searchStartMessage =>
      'Ein Titel, eine Zeile oder die Nummer im Heft. Kleine Fehler machen nichts.';

  @override
  String get songsSearchClear => 'Löschen';

  @override
  String get songsFavorites => 'Favoriten';

  @override
  String get songsNoFavoritesTitle => 'Keine Favoriten';

  @override
  String get songsNoFavoritesMessage =>
      'Halte ein Lied gedrückt, um es zu den Favoriten hinzuzufügen.';

  @override
  String get songsEmptyTitle => 'Die Bibliothek ist leer';

  @override
  String get songsEmptyMessage =>
      'Importiere ein Heft: Cantapp erkennt Titel, Texte und Akkorde.';

  @override
  String songNumberInline(String number) {
    return 'Nr. $number';
  }

  @override
  String get songWithoutSongbook => 'Ohne Heft';

  @override
  String get songHasChords => 'Mit Akkorden';

  @override
  String get songFavorite => 'Favorit';

  @override
  String get songAddFavorite => 'Zu Favoriten hinzufügen';

  @override
  String get songRemoveFavorite => 'Aus Favoriten entfernen';

  @override
  String get songAddToSetlist => 'Zu einer Setlist hinzufügen';

  @override
  String get songAddedToSetlist => 'Zur Setlist hinzugefügt';

  @override
  String get songEdit => 'Text und Akkorde bearbeiten';

  @override
  String get songOriginalPage => 'Originalseite';

  @override
  String get songOriginalImage => 'Originalbild';

  @override
  String get songShowWords => 'Text anzeigen';

  @override
  String get songShowScore => 'Noten anzeigen';

  @override
  String get songScore => 'Noten';

  @override
  String get songDelete => 'Lied löschen';

  @override
  String get songDeleteMessage =>
      'Das Lied wird aus der Bibliothek und aus den Setlists entfernt.';

  @override
  String get songNotFound => 'Lied nicht gefunden';

  @override
  String deleteQuestion(String name) {
    return '\"$name\" löschen?';
  }

  @override
  String get sheetKey => 'Tonart';

  @override
  String sheetKeyValue(String key) {
    return 'Tonart $key';
  }

  @override
  String sheetCapoValue(int fret) {
    return 'Kapo $fret';
  }

  @override
  String get sheetKeyAndText => 'Tonart und Text';

  @override
  String get sheetText => 'Text';

  @override
  String get sheetTextSize => 'Textgröße';

  @override
  String get sheetScrollStart => 'Automatisch scrollen';

  @override
  String get sheetScrollStop => 'Scrollen anhalten';

  @override
  String get sheetSlower => 'Langsamer';

  @override
  String get sheetFaster => 'Schneller';

  @override
  String sheetSpeed(int level) {
    return 'Tempo $level';
  }

  @override
  String get sheetFollowStart => 'Der Stimme folgen';

  @override
  String get sheetFollowStop => 'Der Stimme nicht mehr folgen';

  @override
  String get sheetFollowDenied =>
      'Um deiner Stimme zu folgen, erlaube das Mikrofon in den Einstellungen.';

  @override
  String get sheetFollowNoLyrics => 'Dieses Lied hat keinen Text zum Folgen.';

  @override
  String get sheetFollowUnavailable => 'Mikrofon nicht verfügbar.';

  @override
  String get sheetChorus => 'Refrain';

  @override
  String get optionsOriginalKey => 'Zurück zur Originaltonart';

  @override
  String get optionsKeyDown => 'Einen Halbton tiefer';

  @override
  String get optionsKeyUp => 'Einen Halbton höher';

  @override
  String get optionsCapo => 'Kapodaster';

  @override
  String get optionsNoCapo => 'Ohne';

  @override
  String get optionsCapoDown => 'Kapodaster tiefer';

  @override
  String get optionsCapoUp => 'Kapodaster höher';

  @override
  String get optionsShowChords => 'Akkorde zeigen';

  @override
  String get optionsItalianNames => 'Namen Do Re Mi';

  @override
  String chordMajor(String note) {
    return '$note-Dur';
  }

  @override
  String chordMinor(String note) {
    return '$note-Moll';
  }

  @override
  String get chordSimplified => 'Vereinfachter Griff.';

  @override
  String chordFrets(String frets) {
    return 'Bünde $frets';
  }

  @override
  String get chordMutedString => 'gedämpft';

  @override
  String chordLabel(String name, String frets) {
    return 'Akkord $name, $frets';
  }

  @override
  String get editorTitle => 'Lied bearbeiten';

  @override
  String get editorTitleMissing => 'Ein Titel ist erforderlich';

  @override
  String get editorLeaveTitle => 'Ohne Sichern verlassen?';

  @override
  String get editorLeaveMessage => 'Deine Änderungen gehen verloren.';

  @override
  String get editorLeaveConfirm => 'Verlassen';

  @override
  String get editorTitleField => 'Titel';

  @override
  String get editorArtistField => 'Autor (optional)';

  @override
  String get editorBodyField => 'Text und Akkorde';

  @override
  String get editorHelp =>
      'Du kannst einen Text mit Akkorden über den Wörtern einfügen: Cantapp setzt sie an ihren Platz, in eckigen Klammern. Lass zwischen den Strophen eine Zeile frei und schreib Refrain oder Bridge über diese Teile.';

  @override
  String get songbooksImport => 'Importieren';

  @override
  String get songbooksEmptyTitle => 'Keine Hefte';

  @override
  String get songbooksEmptyMessage =>
      'Scanne die Seiten eines Hefts aus Papier oder importiere ein PDF, Fotos oder einen Text.';

  @override
  String get songbooksAdd => 'Heft hinzufügen';

  @override
  String get songbookIndex => 'Inhalt';

  @override
  String get songbookOriginal => 'Original';

  @override
  String get songbookRename => 'Heft umbenennen';

  @override
  String get songbookDeleteMessage =>
      'Das Heft, die Originaldatei und alle Lieder darin werden gelöscht.';

  @override
  String get songbookEmptyTitle => 'Keine Lieder';

  @override
  String get songbookEmptyMessage => 'Dieses Heft ist leer.';

  @override
  String get songbookGoToNumber => 'Zur Nummer';

  @override
  String get songbookSearch => 'Im Heft suchen';

  @override
  String get songbookSearchClose => 'Suche schließen';

  @override
  String get songbookNumberHint => 'Nummer';

  @override
  String get songbookSearchHint => 'Titel oder erste Zeile';

  @override
  String get sourceMissingTitle => 'Datei nicht verfügbar';

  @override
  String get sourceMissingMessage =>
      'Die Originaldatei ist nicht mehr vorhanden.';

  @override
  String get setlistsNewTitle => 'Neue Setlist';

  @override
  String get setlistsNewHint => 'Z. B. Konzert am Samstag';

  @override
  String get setlistsCreate => 'Erstellen';

  @override
  String get setlistsEmptyTitle => 'Keine Setlists';

  @override
  String get setlistsEmptyMessage =>
      'Lege die Reihenfolge für einen Gottesdienst, eine Probe oder ein Konzert fest und geh die Lieder nacheinander durch, auch mit Pedal.';

  @override
  String get setlistRename => 'Setlist umbenennen';

  @override
  String get setlistDeleteMessage => 'Die Lieder bleiben in der Bibliothek.';

  @override
  String get setlistEdit => 'Bearbeiten';

  @override
  String get setlistEditDone => 'Fertig';

  @override
  String setlistContinue(int number) {
    return 'Weiter ab $number';
  }

  @override
  String get setlistRestart => 'Von vorn beginnen';

  @override
  String get setlistPlayed => 'Schon gespielt';

  @override
  String setlistRemoveSong(String title) {
    return '$title entfernen';
  }

  @override
  String setlistMoveSong(String title) {
    return '$title verschieben';
  }

  @override
  String get setlistAddSongs => 'Lieder hinzufügen';

  @override
  String get setlistEmptyTitle => 'Leere Setlist';

  @override
  String get setlistEmptyMessage =>
      'Füge die Lieder in der Reihenfolge hinzu, in der du sie spielst.';

  @override
  String get setlistSearchSong => 'Lied suchen';

  @override
  String setlistPosition(int index, int count) {
    return '$index von $count';
  }

  @override
  String setlistNext(String title) {
    return 'Danach: $title';
  }

  @override
  String get settingsLook => 'Darstellung';

  @override
  String get settingsThemeLight => 'Hell';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeDark => 'Bühne';

  @override
  String get settingsChords => 'Akkorde';

  @override
  String get settingsNotation => 'Akkordnamen';

  @override
  String get settingsShowChords => 'Akkorde zeigen';

  @override
  String get settingsPlaying => 'Beim Spielen';

  @override
  String get settingsStageTitle => 'Tippe auf das Blatt für den Bühnenmodus';

  @override
  String get settingsStageMessage =>
      'Blendet Leisten und Tasten aus; mit zwei Fingern vergrößern.';

  @override
  String get settingsPedalTitle => 'Pedal und Tastatur';

  @override
  String get settingsPedalMessage =>
      'Bild ab / Pfeil nach unten: vor (am Ende eines Lieds zum nächsten der Setlist). Bild auf / Pfeil nach oben: zurück. Eingabe: automatisch scrollen.';

  @override
  String get settingsLegal => 'Rechtliche Hinweise';

  @override
  String get settingsLegalText =>
      'Cantapp stellt keine Lieder bereit und verbreitet keine: Es ist ein Behälter für die Hefte, die du importierst. Die Originaldateien bleiben im privaten Speicher der App und werden nie geteilt. Geteilt wird nur der erkannte Text, verschlüsselt und nur mit Cantapp lesbar. Texte und Musik gehören ihren Urhebern: Teile nur Inhalte, die du verwenden darfst.';

  @override
  String shareMessage(String name) {
    return 'Mit Cantapp öffnen: $name';
  }

  @override
  String get shareFailed =>
      'Das Teilen konnte nicht vorbereitet werden. Versuche es noch einmal.';

  @override
  String get sharedSongbookTitle => 'Geteilte Lieder';

  @override
  String get importTitle => 'Neues Heft';

  @override
  String get importMessage =>
      'Cantapp liest die Seiten und findet Titel, Texte und Akkorde.';

  @override
  String get importScan => 'Seiten scannen';

  @override
  String get importScanMessage => 'Mit der Kamera, Blatt für Blatt';

  @override
  String get importScanUnavailable => 'Auf diesem Gerät nicht verfügbar';

  @override
  String get importFile => 'Datei auswählen';

  @override
  String get importFileMessage => 'PDF, Text, ChordPro oder Cantapp-Datei';

  @override
  String get importPhotos => 'Fotos verwenden';

  @override
  String get importPhotosMessage => 'Sie werden zu den Seiten eines Hefts';

  @override
  String importPhotosName(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Fotos vom $dateString';
  }

  @override
  String importScanName(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Scan vom $dateString';
  }

  @override
  String get importTipLight =>
      'Sorge für gutes Licht ohne Schatten auf dem Blatt.';

  @override
  String get importTipFlat => 'Halte die Seite so flach wie möglich.';

  @override
  String get importTipFrame =>
      'Nimm eine Seite nach der anderen auf: Ausgelöst wird automatisch. Tippe am Ende auf Sichern.';

  @override
  String get importScanStart => 'Scan starten';

  @override
  String get importCameraDenied =>
      'Erlaube Cantapp zum Scannen die Kamera in den Einstellungen des Telefons.';

  @override
  String get importPagesFailed =>
      'Die Seiten wurden nicht gesichert. Versuche es noch einmal.';

  @override
  String get importPickerFailed =>
      'Die Auswahl konnte nicht geöffnet werden. Versuche es noch einmal.';

  @override
  String get importPhaseQueued => 'Wartet';

  @override
  String get importPhaseReading => 'Lesen…';

  @override
  String importPhasePages(int percent) {
    return 'Seiten lesen $percent %';
  }

  @override
  String get importPhaseAnalyzing => 'Titel und Akkorde erkennen…';

  @override
  String get importPhaseSaving => 'Sichern…';

  @override
  String importPhaseDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lieder importiert',
      one: '1 Lied importiert',
    );
    return '$_temp0';
  }

  @override
  String get importOpen => 'Öffnen';

  @override
  String get importCanClose =>
      'Du kannst schließen: Das Lesen läuft von selbst weiter.';

  @override
  String get importReadingTitle => 'Seiten werden gelesen';

  @override
  String get importSearchingTitle => 'Lieder werden gesucht';

  @override
  String get importPreparingTitle => 'Heft wird vorbereitet';

  @override
  String importQueue(int index, int count) {
    return 'Datei $index von $count';
  }

  @override
  String get importStepPages => 'Seiten lesen';

  @override
  String get importStepSongs => 'Titel, Texte und Akkorde';

  @override
  String get importStepSongbook => 'Heft';

  @override
  String importStepPage(int page, int count) {
    return '$page von $count';
  }

  @override
  String get importStepDone => 'Fertig';

  @override
  String get importNameTitle => 'Name des Hefts';

  @override
  String get importOpenSongbook => 'Heft öffnen';

  @override
  String get importChangeName => 'Namen ändern';

  @override
  String get importReadyTitle => 'Das Heft ist fertig';

  @override
  String importReadyMany(int count) {
    return '$count Hefte fertig';
  }

  @override
  String importOnlyLyrics(String songs) {
    return '$songs, nur Text.';
  }

  @override
  String importAllChords(String songs) {
    return '$songs mit Akkorden.';
  }

  @override
  String importSomeChords(String songs, int count) {
    return '$songs, $count mit Akkorden.';
  }

  @override
  String importAllScores(String songs) {
    return '$songs mit Noten.';
  }

  @override
  String importSomeScores(String songs, int count) {
    return '$songs, $count mit Noten.';
  }

  @override
  String importTotal(String songs) {
    return 'Insgesamt $songs.';
  }

  @override
  String importNotRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien wurden nicht gelesen.',
      one: 'Eine Datei wurde nicht gelesen.',
    );
    return '$_temp0';
  }

  @override
  String get importGoToSongbooks => 'Zu den Heften';

  @override
  String get importRetry => 'Erneut versuchen';

  @override
  String get importFailedTitle => 'Das lässt sich nicht lesen';

  @override
  String get importErrorUnsupported =>
      'Diese Art von Datei wird nicht unterstützt.';

  @override
  String get importErrorNoText => 'In der Datei wurde kein Text erkannt.';

  @override
  String get importErrorTooLarge =>
      'Die Datei ist zu groß für eine geteilte Datei.';

  @override
  String get importErrorUnknownPackage => 'Die Datei stammt nicht von Cantapp.';

  @override
  String get importErrorNewerVersion =>
      'Mit einer neueren Version von Cantapp geteilt: Aktualisiere die App.';

  @override
  String get importErrorDamaged =>
      'Die Datei ist beschädigt oder wurde verändert.';

  @override
  String get importErrorEmptyPackage =>
      'Die geteilte Datei enthält keine Lieder.';

  @override
  String get importErrorUnreadable =>
      'Die Datei ist vielleicht beschädigt oder geschützt. Versuche es mit einer anderen.';

  @override
  String get songsAdd => 'Lied hinzufügen';

  @override
  String get editorWords => 'Text';

  @override
  String get editorChords => 'Akkorde';

  @override
  String get editorChordsHelp =>
      'Tippe auf ein Wort, um einen Akkord darauf zu setzen.';

  @override
  String get editorNoWords =>
      'Schreibe zuerst den Text und setze dann die Akkorde.';

  @override
  String get editorOriginalShow => 'Original zeigen';

  @override
  String get editorOriginalHide => 'Original ausblenden';

  @override
  String get editorSongbook => 'Heft';

  @override
  String editorChordOn(String word) {
    return 'Akkord auf \"$word\"';
  }

  @override
  String get editorChordAlone => 'Akkord';

  @override
  String get editorChordsUsed => 'In diesem Lied';

  @override
  String get editorChordsAll => 'Alle';

  @override
  String get editorChordRemove => 'Akkord entfernen';

  @override
  String get importWrite => 'Lied schreiben oder einfügen';

  @override
  String get importWriteMessage => 'Ohne Datei: nur Text und Akkorde';

  @override
  String get receivedTitle => 'Empfangen';

  @override
  String get receivedAdd => 'Zur Bibliothek hinzufügen';

  @override
  String songVersions(int count) {
    return '$count Versionen';
  }

  @override
  String get sheetHideChords => 'Akkorde ausblenden';

  @override
  String get editorCompleteChords => 'Akkorde ergänzen';

  @override
  String get editorCheckChords =>
      'Prüfe die vorgeschlagenen Akkorde: Tippe auf falsche, dann bestätige.';

  @override
  String editorAcceptChords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Akkorde bestätigen',
      one: '1 Akkord bestätigen',
    );
    return '$_temp0';
  }

  @override
  String get editorDiscardChords => 'Vorgeschlagene Akkorde verwerfen';

  @override
  String get categories => 'Kategorien';

  @override
  String get categoriesAll => 'Alle Lieder';

  @override
  String get categoriesEmptyTitle => 'Keine Kategorien';

  @override
  String get categoriesEmptyMessage =>
      'Kategorien stammen aus den Verzeichnissen der Liederbücher. Du kannst sie auch selbst im Menü eines Liedes anlegen.';

  @override
  String get categoryNew => 'Neue Kategorie';

  @override
  String get categoryNewHint => 'Einzug, Weihnachten, Hochzeit…';

  @override
  String get categoryRename => 'Kategorie umbenennen';

  @override
  String get categoryDeleteMessage => 'Die Lieder bleiben in der Bibliothek.';

  @override
  String get categoryEmptyTitle => 'Keine Lieder';

  @override
  String get categoryEmptyMessage => 'In dieser Kategorie sind keine Lieder.';
}
