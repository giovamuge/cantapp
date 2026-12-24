// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabSongs => 'Songs';

  @override
  String get tabSongbooks => 'Songbooks';

  @override
  String get tabSetlists => 'Setlists';

  @override
  String get tabSettings => 'Settings';

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String get genericErrorTitle => 'Something went wrong';

  @override
  String get genericErrorMessage => 'Try again in a moment.';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get rename => 'Rename';

  @override
  String get share => 'Share';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get play => 'Play';

  @override
  String get noResultsTitle => 'No results';

  @override
  String get noResultsMessage => 'Try other words.';

  @override
  String get songsSearchHint => 'Title, line or number';

  @override
  String get searchFavoritesHint => 'Search favorites';

  @override
  String get searchStartTitle => 'What do you remember?';

  @override
  String get searchStartMessage =>
      'A title, a line or the number in the songbook. A few mistakes are fine.';

  @override
  String get songsSearchClear => 'Clear';

  @override
  String get songsFavorites => 'Favorites';

  @override
  String get songsNoFavoritesTitle => 'No favorites';

  @override
  String get songsNoFavoritesMessage =>
      'Touch and hold a song to add it to your favorites.';

  @override
  String get songsEmptyTitle => 'Your library is empty';

  @override
  String get songsEmptyMessage =>
      'Import a songbook: Cantapp recognizes titles, lyrics and chords.';

  @override
  String songNumberInline(String number) {
    return 'no. $number';
  }

  @override
  String get songWithoutSongbook => 'No songbook';

  @override
  String get songHasChords => 'With chords';

  @override
  String get songFavorite => 'Favorite';

  @override
  String get songAddFavorite => 'Add to favorites';

  @override
  String get songRemoveFavorite => 'Remove from favorites';

  @override
  String get songAddToSetlist => 'Add to a setlist';

  @override
  String get songAddedToSetlist => 'Added to the setlist';

  @override
  String get songEdit => 'Edit lyrics and chords';

  @override
  String get songOriginalPage => 'Original page';

  @override
  String get songOriginalImage => 'Original image';

  @override
  String get songShowWords => 'Show the words';

  @override
  String get songShowScore => 'Show the score';

  @override
  String get songScore => 'Score';

  @override
  String get songDelete => 'Delete song';

  @override
  String get songDeleteMessage =>
      'The song will be removed from the library and from setlists.';

  @override
  String get songNotFound => 'Song not found';

  @override
  String deleteQuestion(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get sheetKey => 'Key';

  @override
  String sheetKeyValue(String key) {
    return 'Key of $key';
  }

  @override
  String sheetCapoValue(int fret) {
    return 'Capo $fret';
  }

  @override
  String get sheetKeyAndText => 'Key and text';

  @override
  String get sheetText => 'Text';

  @override
  String get sheetTextSize => 'Text size';

  @override
  String get sheetScrollStart => 'Auto-scroll';

  @override
  String get sheetScrollStop => 'Stop scrolling';

  @override
  String get sheetSlower => 'Slower';

  @override
  String get sheetFaster => 'Faster';

  @override
  String sheetSpeed(int level) {
    return 'Speed $level';
  }

  @override
  String get sheetFollowStart => 'Follow my voice';

  @override
  String get sheetFollowStop => 'Stop following my voice';

  @override
  String get sheetFollowDenied =>
      'To follow your voice, allow the microphone in Settings.';

  @override
  String get sheetFollowNoLyrics => 'This song has no lyrics to follow.';

  @override
  String get sheetFollowUnavailable => 'Microphone not available.';

  @override
  String get sheetChorus => 'Chorus';

  @override
  String get optionsOriginalKey => 'Back to the original key';

  @override
  String get optionsKeyDown => 'Down a semitone';

  @override
  String get optionsKeyUp => 'Up a semitone';

  @override
  String get optionsCapo => 'Capo';

  @override
  String get optionsNoCapo => 'None';

  @override
  String get optionsCapoDown => 'Capo down a fret';

  @override
  String get optionsCapoUp => 'Capo up a fret';

  @override
  String get optionsShowChords => 'Show chords';

  @override
  String get optionsItalianNames => 'Do Re Mi names';

  @override
  String chordMajor(String note) {
    return '$note major';
  }

  @override
  String chordMinor(String note) {
    return '$note minor';
  }

  @override
  String get chordSimplified => 'Simplified position.';

  @override
  String chordFrets(String frets) {
    return 'frets $frets';
  }

  @override
  String get chordMutedString => 'muted';

  @override
  String chordLabel(String name, String frets) {
    return '$name chord, $frets';
  }

  @override
  String get editorTitle => 'Edit song';

  @override
  String get editorTitleMissing => 'A title is required';

  @override
  String get editorLeaveTitle => 'Leave without saving?';

  @override
  String get editorLeaveMessage => 'Your changes will be lost.';

  @override
  String get editorLeaveConfirm => 'Leave';

  @override
  String get editorTitleField => 'Title';

  @override
  String get editorArtistField => 'Author (optional)';

  @override
  String get editorBodyField => 'Lyrics and chords';

  @override
  String get editorHelp =>
      'You can paste lyrics with the chords written above the words: Cantapp puts them in place, in square brackets. Leave an empty line between verses, and write Chorus or Bridge above those parts.';

  @override
  String get songbooksImport => 'Import';

  @override
  String get songbooksEmptyTitle => 'No songbooks';

  @override
  String get songbooksEmptyMessage =>
      'Scan the pages of a paper songbook, or import a PDF, photos or a text file.';

  @override
  String get songbooksAdd => 'Add a songbook';

  @override
  String get songbookIndex => 'Contents';

  @override
  String get songbookOriginal => 'Original';

  @override
  String get songbookRename => 'Rename songbook';

  @override
  String get songbookDeleteMessage =>
      'The songbook, its original file and all its songs will be deleted.';

  @override
  String get songbookEmptyTitle => 'No songs';

  @override
  String get songbookEmptyMessage => 'This songbook is empty.';

  @override
  String get songbookGoToNumber => 'Go to number';

  @override
  String get songbookSearch => 'Search the songbook';

  @override
  String get songbookSearchClose => 'Close search';

  @override
  String get songbookNumberHint => 'Number';

  @override
  String get songbookSearchHint => 'Title or first line';

  @override
  String get sourceMissingTitle => 'File not available';

  @override
  String get sourceMissingMessage => 'The original file is no longer there.';

  @override
  String get setlistsNewTitle => 'New setlist';

  @override
  String get setlistsNewHint => 'E.g. Saturday concert';

  @override
  String get setlistsCreate => 'Create';

  @override
  String get setlistsEmptyTitle => 'No setlists';

  @override
  String get setlistsEmptyMessage =>
      'Put songs in order for a service, a rehearsal or a concert and go through them one after the other, with a pedal too.';

  @override
  String get setlistRename => 'Rename setlist';

  @override
  String get setlistDeleteMessage => 'The songs stay in the library.';

  @override
  String get setlistEdit => 'Edit';

  @override
  String get setlistEditDone => 'Done';

  @override
  String setlistContinue(int number) {
    return 'Continue from $number';
  }

  @override
  String get setlistRestart => 'Start over';

  @override
  String get setlistPlayed => 'Already played';

  @override
  String setlistRemoveSong(String title) {
    return 'Remove $title';
  }

  @override
  String setlistMoveSong(String title) {
    return 'Move $title';
  }

  @override
  String get setlistAddSongs => 'Add songs';

  @override
  String get setlistEmptyTitle => 'Empty setlist';

  @override
  String get setlistEmptyMessage =>
      'Add the songs in the order you will play them.';

  @override
  String get setlistSearchSong => 'Search for a song';

  @override
  String setlistPosition(int index, int count) {
    return '$index of $count';
  }

  @override
  String setlistNext(String title) {
    return 'Next: $title';
  }

  @override
  String get settingsLook => 'Appearance';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeDark => 'Stage';

  @override
  String get settingsChords => 'Chords';

  @override
  String get settingsNotation => 'Chord names';

  @override
  String get settingsShowChords => 'Show chords';

  @override
  String get settingsPlaying => 'While playing';

  @override
  String get settingsStageTitle => 'Tap the sheet for stage mode';

  @override
  String get settingsStageMessage => 'Hides bars and controls; pinch to zoom.';

  @override
  String get settingsPedalTitle => 'Pedal and keyboard';

  @override
  String get settingsPedalMessage =>
      'Page down / down arrow: forward (at the end of a song, on to the next in the setlist). Page up / up arrow: back. Enter: auto-scroll.';

  @override
  String get settingsLegal => 'Legal notes';

  @override
  String get settingsLegalText =>
      'Cantapp does not provide or distribute songs: it is a container for the songbooks you import. The original files stay in the app\'s private storage and are never shared. What you share contains only the extracted text, encrypted and readable only by Cantapp. Lyrics and music belong to their authors: share only content you have the right to use.';

  @override
  String shareMessage(String name) {
    return 'Open with Cantapp: $name';
  }

  @override
  String get shareFailed => 'Could not prepare the file to share. Try again.';

  @override
  String get sharedSongbookTitle => 'Shared songs';

  @override
  String get importTitle => 'New songbook';

  @override
  String get importMessage =>
      'Cantapp reads the pages and finds titles, lyrics and chords.';

  @override
  String get importScan => 'Scan the pages';

  @override
  String get importScanMessage => 'With the camera, one sheet after another';

  @override
  String get importScanUnavailable => 'Not available on this device';

  @override
  String get importFile => 'Choose a file';

  @override
  String get importFileMessage => 'PDF, text, ChordPro or a Cantapp share';

  @override
  String get importPhotos => 'Use photos';

  @override
  String get importPhotosMessage => 'They become the pages of one songbook';

  @override
  String importPhotosName(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Photos from $dateString';
  }

  @override
  String importScanName(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Scan from $dateString';
  }

  @override
  String get importTipLight => 'Find good light, with no shadows on the sheet.';

  @override
  String get importTipFlat => 'Keep the page as flat as you can.';

  @override
  String get importTipFrame =>
      'Frame one page at a time: the shot is automatic. When you are done, tap Save.';

  @override
  String get importScanStart => 'Start scanning';

  @override
  String get importCameraDenied =>
      'To scan, allow Cantapp to use the camera in your phone\'s Settings.';

  @override
  String get importPagesFailed => 'The pages were not saved. Try again.';

  @override
  String get importPickerFailed => 'Could not open the picker. Try again.';

  @override
  String get importPhaseQueued => 'Waiting';

  @override
  String get importPhaseReading => 'Reading…';

  @override
  String importPhasePages(int percent) {
    return 'Reading pages $percent%';
  }

  @override
  String get importPhaseAnalyzing => 'Recognizing titles and chords…';

  @override
  String get importPhaseSaving => 'Saving…';

  @override
  String importPhaseDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs imported',
      one: '1 song imported',
    );
    return '$_temp0';
  }

  @override
  String get importOpen => 'Open';

  @override
  String get importCanClose =>
      'You can close this: the reading goes on by itself.';

  @override
  String get importReadingTitle => 'Reading the pages';

  @override
  String get importSearchingTitle => 'Looking for songs';

  @override
  String get importPreparingTitle => 'Preparing the songbook';

  @override
  String importQueue(int index, int count) {
    return 'File $index of $count';
  }

  @override
  String get importStepPages => 'Reading the pages';

  @override
  String get importStepSongs => 'Titles, lyrics and chords';

  @override
  String get importStepSongbook => 'Songbook';

  @override
  String importStepPage(int page, int count) {
    return '$page of $count';
  }

  @override
  String get importStepDone => 'Done';

  @override
  String get importNameTitle => 'Songbook name';

  @override
  String get importOpenSongbook => 'Open the songbook';

  @override
  String get importChangeName => 'Change name';

  @override
  String get importReadyTitle => 'The songbook is ready';

  @override
  String importReadyMany(int count) {
    return '$count songbooks ready';
  }

  @override
  String importOnlyLyrics(String songs) {
    return '$songs, lyrics only.';
  }

  @override
  String importAllChords(String songs) {
    return '$songs with chords.';
  }

  @override
  String importSomeChords(String songs, int count) {
    return '$songs, $count with chords.';
  }

  @override
  String importAllScores(String songs) {
    return '$songs with sheet music.';
  }

  @override
  String importSomeScores(String songs, int count) {
    return '$songs, $count with sheet music.';
  }

  @override
  String importTotal(String songs) {
    return '$songs in all.';
  }

  @override
  String importNotRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files were not read.',
      one: 'One file was not read.',
    );
    return '$_temp0';
  }

  @override
  String get importGoToSongbooks => 'Go to songbooks';

  @override
  String get importRetry => 'Try again';

  @override
  String get importFailedTitle => 'I can\'t read it';

  @override
  String get importErrorUnsupported => 'This kind of file is not supported.';

  @override
  String get importErrorNoText => 'No text was recognized in the file.';

  @override
  String get importErrorTooLarge => 'The file is too large to be a share.';

  @override
  String get importErrorUnknownPackage => 'The file is not a Cantapp share.';

  @override
  String get importErrorNewerVersion =>
      'Shared from a newer version of Cantapp: update the app.';

  @override
  String get importErrorDamaged => 'The file is damaged or has been changed.';

  @override
  String get importErrorEmptyPackage => 'The share contains no songs.';

  @override
  String get importErrorUnreadable =>
      'The file may be damaged or protected. Try another one.';

  @override
  String get songsAdd => 'Add a song';

  @override
  String get editorWords => 'Text';

  @override
  String get editorChords => 'Chords';

  @override
  String get editorChordsHelp => 'Tap a word to put a chord on it.';

  @override
  String get editorNoWords => 'Write the lyrics first, then add the chords.';

  @override
  String get editorOriginalShow => 'Show the original';

  @override
  String get editorOriginalHide => 'Hide the original';

  @override
  String get editorSongbook => 'Songbook';

  @override
  String editorChordOn(String word) {
    return 'Chord on \"$word\"';
  }

  @override
  String get editorChordAlone => 'Chord';

  @override
  String get editorChordsUsed => 'In this song';

  @override
  String get editorChordsAll => 'All';

  @override
  String get editorChordRemove => 'Remove chord';

  @override
  String get importWrite => 'Write or paste a song';

  @override
  String get importWriteMessage => 'No file: just the lyrics and chords';

  @override
  String get receivedTitle => 'Received';

  @override
  String get receivedAdd => 'Add to library';

  @override
  String songVersions(int count) {
    return '$count versions';
  }

  @override
  String get sheetHideChords => 'Hide chords';

  @override
  String get editorCompleteChords => 'Fill in the chords';

  @override
  String get editorCheckChords =>
      'Check the suggested chords: tap those to change, then confirm.';

  @override
  String editorAcceptChords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Confirm $count chords',
      one: 'Confirm 1 chord',
    );
    return '$_temp0';
  }

  @override
  String get editorDiscardChords => 'Discard the suggested chords';

  @override
  String get categories => 'Categories';

  @override
  String get categoriesAll => 'All songs';

  @override
  String get categoriesEmptyTitle => 'No categories';

  @override
  String get categoriesEmptyMessage =>
      'Categories come from the indexes of your songbooks. You can also add them yourself, from the menu of a song.';

  @override
  String get categoryNew => 'New category';

  @override
  String get categoryNewHint => 'Entrance, Christmas, Wedding…';

  @override
  String get categoryRename => 'Rename category';

  @override
  String get categoryDeleteMessage => 'The songs stay in the library.';

  @override
  String get categoryEmptyTitle => 'No songs';

  @override
  String get categoryEmptyMessage => 'There are no songs in this category.';
}
