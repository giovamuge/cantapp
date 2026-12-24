import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
  ];

  /// No description provided for @tabSongs.
  ///
  /// In it, this message translates to:
  /// **'Brani'**
  String get tabSongs;

  /// No description provided for @tabSongbooks.
  ///
  /// In it, this message translates to:
  /// **'Libretti'**
  String get tabSongbooks;

  /// No description provided for @tabSetlists.
  ///
  /// In it, this message translates to:
  /// **'Scalette'**
  String get tabSetlists;

  /// No description provided for @tabSettings.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get tabSettings;

  /// No description provided for @songCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 brano} other{{count} brani}}'**
  String songCount(int count);

  /// No description provided for @genericErrorTitle.
  ///
  /// In it, this message translates to:
  /// **'Qualcosa è andato storto'**
  String get genericErrorTitle;

  /// No description provided for @genericErrorMessage.
  ///
  /// In it, this message translates to:
  /// **'Riprova tra poco.'**
  String get genericErrorMessage;

  /// No description provided for @cancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get delete;

  /// No description provided for @rename.
  ///
  /// In it, this message translates to:
  /// **'Rinomina'**
  String get rename;

  /// No description provided for @share.
  ///
  /// In it, this message translates to:
  /// **'Condividi'**
  String get share;

  /// No description provided for @close.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get close;

  /// No description provided for @back.
  ///
  /// In it, this message translates to:
  /// **'Indietro'**
  String get back;

  /// No description provided for @play.
  ///
  /// In it, this message translates to:
  /// **'Suona'**
  String get play;

  /// No description provided for @noResultsTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun risultato'**
  String get noResultsTitle;

  /// No description provided for @noResultsMessage.
  ///
  /// In it, this message translates to:
  /// **'Prova con altre parole.'**
  String get noResultsMessage;

  /// No description provided for @songsSearchHint.
  ///
  /// In it, this message translates to:
  /// **'Titolo, verso o numero'**
  String get songsSearchHint;

  /// No description provided for @searchFavoritesHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca nei preferiti'**
  String get searchFavoritesHint;

  /// No description provided for @searchStartTitle.
  ///
  /// In it, this message translates to:
  /// **'Cosa ti ricordi?'**
  String get searchStartTitle;

  /// No description provided for @searchStartMessage.
  ///
  /// In it, this message translates to:
  /// **'Un titolo, un verso o il numero sul libretto. Va bene anche con qualche errore.'**
  String get searchStartMessage;

  /// No description provided for @songsSearchClear.
  ///
  /// In it, this message translates to:
  /// **'Cancella'**
  String get songsSearchClear;

  /// No description provided for @songsFavorites.
  ///
  /// In it, this message translates to:
  /// **'Preferiti'**
  String get songsFavorites;

  /// No description provided for @songsNoFavoritesTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun preferito'**
  String get songsNoFavoritesTitle;

  /// No description provided for @songsNoFavoritesMessage.
  ///
  /// In it, this message translates to:
  /// **'Tieni premuto un brano per aggiungerlo ai preferiti.'**
  String get songsNoFavoritesMessage;

  /// No description provided for @songsEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'La libreria è vuota'**
  String get songsEmptyTitle;

  /// No description provided for @songsEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Importa un libretto: Cantapp riconosce titoli, testi e accordi.'**
  String get songsEmptyMessage;

  /// No description provided for @songNumberInline.
  ///
  /// In it, this message translates to:
  /// **'n. {number}'**
  String songNumberInline(String number);

  /// No description provided for @songWithoutSongbook.
  ///
  /// In it, this message translates to:
  /// **'Senza libretto'**
  String get songWithoutSongbook;

  /// No description provided for @songHasChords.
  ///
  /// In it, this message translates to:
  /// **'Con accordi'**
  String get songHasChords;

  /// No description provided for @songFavorite.
  ///
  /// In it, this message translates to:
  /// **'Preferito'**
  String get songFavorite;

  /// No description provided for @songAddFavorite.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi ai preferiti'**
  String get songAddFavorite;

  /// No description provided for @songRemoveFavorite.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi dai preferiti'**
  String get songRemoveFavorite;

  /// No description provided for @songAddToSetlist.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi a una scaletta'**
  String get songAddToSetlist;

  /// No description provided for @songAddedToSetlist.
  ///
  /// In it, this message translates to:
  /// **'Aggiunto alla scaletta'**
  String get songAddedToSetlist;

  /// No description provided for @songEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica testo e accordi'**
  String get songEdit;

  /// No description provided for @songOriginalPage.
  ///
  /// In it, this message translates to:
  /// **'Pagina originale'**
  String get songOriginalPage;

  /// No description provided for @songOriginalImage.
  ///
  /// In it, this message translates to:
  /// **'Immagine originale'**
  String get songOriginalImage;

  /// No description provided for @songShowWords.
  ///
  /// In it, this message translates to:
  /// **'Mostra le parole'**
  String get songShowWords;

  /// No description provided for @songShowScore.
  ///
  /// In it, this message translates to:
  /// **'Mostra lo spartito'**
  String get songShowScore;

  /// No description provided for @songScore.
  ///
  /// In it, this message translates to:
  /// **'Spartito'**
  String get songScore;

  /// No description provided for @songDelete.
  ///
  /// In it, this message translates to:
  /// **'Elimina brano'**
  String get songDelete;

  /// No description provided for @songDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'Il brano verrà rimosso dalla libreria e dalle scalette.'**
  String get songDeleteMessage;

  /// No description provided for @songNotFound.
  ///
  /// In it, this message translates to:
  /// **'Brano non trovato'**
  String get songNotFound;

  /// No description provided for @deleteQuestion.
  ///
  /// In it, this message translates to:
  /// **'Eliminare \"{name}\"?'**
  String deleteQuestion(String name);

  /// No description provided for @sheetKey.
  ///
  /// In it, this message translates to:
  /// **'Tonalità'**
  String get sheetKey;

  /// No description provided for @sheetKeyValue.
  ///
  /// In it, this message translates to:
  /// **'Tonalità {key}'**
  String sheetKeyValue(String key);

  /// No description provided for @sheetCapoValue.
  ///
  /// In it, this message translates to:
  /// **'Capotasto {fret}'**
  String sheetCapoValue(int fret);

  /// No description provided for @sheetKeyAndText.
  ///
  /// In it, this message translates to:
  /// **'Tonalità e testo'**
  String get sheetKeyAndText;

  /// No description provided for @sheetText.
  ///
  /// In it, this message translates to:
  /// **'Testo'**
  String get sheetText;

  /// No description provided for @sheetTextSize.
  ///
  /// In it, this message translates to:
  /// **'Dimensione del testo'**
  String get sheetTextSize;

  /// No description provided for @sheetScrollStart.
  ///
  /// In it, this message translates to:
  /// **'Scorrimento automatico'**
  String get sheetScrollStart;

  /// No description provided for @sheetScrollStop.
  ///
  /// In it, this message translates to:
  /// **'Ferma scorrimento'**
  String get sheetScrollStop;

  /// No description provided for @sheetSlower.
  ///
  /// In it, this message translates to:
  /// **'Più lento'**
  String get sheetSlower;

  /// No description provided for @sheetFaster.
  ///
  /// In it, this message translates to:
  /// **'Più veloce'**
  String get sheetFaster;

  /// No description provided for @sheetSpeed.
  ///
  /// In it, this message translates to:
  /// **'Velocità {level}'**
  String sheetSpeed(int level);

  /// No description provided for @sheetFollowStart.
  ///
  /// In it, this message translates to:
  /// **'Segui la voce'**
  String get sheetFollowStart;

  /// No description provided for @sheetFollowStop.
  ///
  /// In it, this message translates to:
  /// **'Smetti di seguire la voce'**
  String get sheetFollowStop;

  /// No description provided for @sheetFollowDenied.
  ///
  /// In it, this message translates to:
  /// **'Per seguire la voce consenti l\'\'uso del microfono nelle Impostazioni.'**
  String get sheetFollowDenied;

  /// No description provided for @sheetFollowNoLyrics.
  ///
  /// In it, this message translates to:
  /// **'Questo brano non ha un testo da seguire.'**
  String get sheetFollowNoLyrics;

  /// No description provided for @sheetFollowUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Microfono non disponibile.'**
  String get sheetFollowUnavailable;

  /// No description provided for @sheetChorus.
  ///
  /// In it, this message translates to:
  /// **'Ritornello'**
  String get sheetChorus;

  /// No description provided for @optionsOriginalKey.
  ///
  /// In it, this message translates to:
  /// **'Torna alla tonalità originale'**
  String get optionsOriginalKey;

  /// No description provided for @optionsKeyDown.
  ///
  /// In it, this message translates to:
  /// **'Abbassa di un semitono'**
  String get optionsKeyDown;

  /// No description provided for @optionsKeyUp.
  ///
  /// In it, this message translates to:
  /// **'Alza di un semitono'**
  String get optionsKeyUp;

  /// No description provided for @optionsCapo.
  ///
  /// In it, this message translates to:
  /// **'Capotasto'**
  String get optionsCapo;

  /// No description provided for @optionsNoCapo.
  ///
  /// In it, this message translates to:
  /// **'No'**
  String get optionsNoCapo;

  /// No description provided for @optionsCapoDown.
  ///
  /// In it, this message translates to:
  /// **'Capotasto più in basso'**
  String get optionsCapoDown;

  /// No description provided for @optionsCapoUp.
  ///
  /// In it, this message translates to:
  /// **'Capotasto più in alto'**
  String get optionsCapoUp;

  /// No description provided for @optionsShowChords.
  ///
  /// In it, this message translates to:
  /// **'Mostra accordi'**
  String get optionsShowChords;

  /// No description provided for @optionsItalianNames.
  ///
  /// In it, this message translates to:
  /// **'Nomi italiani'**
  String get optionsItalianNames;

  /// No description provided for @chordMajor.
  ///
  /// In it, this message translates to:
  /// **'{note} maggiore'**
  String chordMajor(String note);

  /// No description provided for @chordMinor.
  ///
  /// In it, this message translates to:
  /// **'{note} minore'**
  String chordMinor(String note);

  /// No description provided for @chordSimplified.
  ///
  /// In it, this message translates to:
  /// **'Posizione semplificata.'**
  String get chordSimplified;

  /// No description provided for @chordFrets.
  ///
  /// In it, this message translates to:
  /// **'tasti {frets}'**
  String chordFrets(String frets);

  /// No description provided for @chordMutedString.
  ///
  /// In it, this message translates to:
  /// **'muta'**
  String get chordMutedString;

  /// No description provided for @chordLabel.
  ///
  /// In it, this message translates to:
  /// **'Accordo {name}, {frets}'**
  String chordLabel(String name, String frets);

  /// No description provided for @editorTitle.
  ///
  /// In it, this message translates to:
  /// **'Modifica brano'**
  String get editorTitle;

  /// No description provided for @editorTitleMissing.
  ///
  /// In it, this message translates to:
  /// **'Il titolo è obbligatorio'**
  String get editorTitleMissing;

  /// No description provided for @editorLeaveTitle.
  ///
  /// In it, this message translates to:
  /// **'Uscire senza salvare?'**
  String get editorLeaveTitle;

  /// No description provided for @editorLeaveMessage.
  ///
  /// In it, this message translates to:
  /// **'Le modifiche andranno perse.'**
  String get editorLeaveMessage;

  /// No description provided for @editorLeaveConfirm.
  ///
  /// In it, this message translates to:
  /// **'Esci'**
  String get editorLeaveConfirm;

  /// No description provided for @editorTitleField.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get editorTitleField;

  /// No description provided for @editorArtistField.
  ///
  /// In it, this message translates to:
  /// **'Autore (facoltativo)'**
  String get editorArtistField;

  /// No description provided for @editorBodyField.
  ///
  /// In it, this message translates to:
  /// **'Testo e accordi'**
  String get editorBodyField;

  /// No description provided for @editorHelp.
  ///
  /// In it, this message translates to:
  /// **'Puoi incollare un testo con gli accordi scritti sopra le parole: Cantapp li mette al loro posto, tra parentesi quadre. Lascia una riga vuota tra le strofe e scrivi Ritornello o Bridge sopra quelle parti.'**
  String get editorHelp;

  /// No description provided for @songbooksImport.
  ///
  /// In it, this message translates to:
  /// **'Importa'**
  String get songbooksImport;

  /// No description provided for @songbooksEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun libretto'**
  String get songbooksEmptyTitle;

  /// No description provided for @songbooksEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Scansiona le pagine di un libretto di carta, oppure importa un PDF, delle foto o un testo.'**
  String get songbooksEmptyMessage;

  /// No description provided for @songbooksAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un libretto'**
  String get songbooksAdd;

  /// No description provided for @songbookIndex.
  ///
  /// In it, this message translates to:
  /// **'Indice'**
  String get songbookIndex;

  /// No description provided for @songbookOriginal.
  ///
  /// In it, this message translates to:
  /// **'Originale'**
  String get songbookOriginal;

  /// No description provided for @songbookRename.
  ///
  /// In it, this message translates to:
  /// **'Rinomina libretto'**
  String get songbookRename;

  /// No description provided for @songbookDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'Verranno eliminati il libretto, il file originale e tutti i suoi brani.'**
  String get songbookDeleteMessage;

  /// No description provided for @songbookEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun brano'**
  String get songbookEmptyTitle;

  /// No description provided for @songbookEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Questo libretto è vuoto.'**
  String get songbookEmptyMessage;

  /// No description provided for @songbookGoToNumber.
  ///
  /// In it, this message translates to:
  /// **'Vai al numero'**
  String get songbookGoToNumber;

  /// No description provided for @songbookSearch.
  ///
  /// In it, this message translates to:
  /// **'Cerca nel libretto'**
  String get songbookSearch;

  /// No description provided for @songbookSearchClose.
  ///
  /// In it, this message translates to:
  /// **'Chiudi ricerca'**
  String get songbookSearchClose;

  /// No description provided for @songbookNumberHint.
  ///
  /// In it, this message translates to:
  /// **'Numero'**
  String get songbookNumberHint;

  /// No description provided for @songbookSearchHint.
  ///
  /// In it, this message translates to:
  /// **'Titolo o primo verso'**
  String get songbookSearchHint;

  /// No description provided for @sourceMissingTitle.
  ///
  /// In it, this message translates to:
  /// **'File non disponibile'**
  String get sourceMissingTitle;

  /// No description provided for @sourceMissingMessage.
  ///
  /// In it, this message translates to:
  /// **'Il file originale non è più presente.'**
  String get sourceMissingMessage;

  /// No description provided for @setlistsNewTitle.
  ///
  /// In it, this message translates to:
  /// **'Nuova scaletta'**
  String get setlistsNewTitle;

  /// No description provided for @setlistsNewHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Messa di domenica'**
  String get setlistsNewHint;

  /// No description provided for @setlistsCreate.
  ///
  /// In it, this message translates to:
  /// **'Crea'**
  String get setlistsCreate;

  /// No description provided for @setlistsEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessuna scaletta'**
  String get setlistsEmptyTitle;

  /// No description provided for @setlistsEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Prepara l\'\'ordine dei brani per una celebrazione, una prova o un concerto e scorrili in sequenza, anche con la pedaliera.'**
  String get setlistsEmptyMessage;

  /// No description provided for @setlistRename.
  ///
  /// In it, this message translates to:
  /// **'Rinomina scaletta'**
  String get setlistRename;

  /// No description provided for @setlistDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'I brani restano nella libreria.'**
  String get setlistDeleteMessage;

  /// No description provided for @setlistEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get setlistEdit;

  /// No description provided for @setlistEditDone.
  ///
  /// In it, this message translates to:
  /// **'Fine'**
  String get setlistEditDone;

  /// No description provided for @setlistContinue.
  ///
  /// In it, this message translates to:
  /// **'Continua dal {number}'**
  String setlistContinue(int number);

  /// No description provided for @setlistRestart.
  ///
  /// In it, this message translates to:
  /// **'Ricomincia da capo'**
  String get setlistRestart;

  /// No description provided for @setlistPlayed.
  ///
  /// In it, this message translates to:
  /// **'Già suonato'**
  String get setlistPlayed;

  /// No description provided for @setlistRemoveSong.
  ///
  /// In it, this message translates to:
  /// **'Togli {title}'**
  String setlistRemoveSong(String title);

  /// No description provided for @setlistMoveSong.
  ///
  /// In it, this message translates to:
  /// **'Sposta {title}'**
  String setlistMoveSong(String title);

  /// No description provided for @setlistAddSongs.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi brani'**
  String get setlistAddSongs;

  /// No description provided for @setlistEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Scaletta vuota'**
  String get setlistEmptyTitle;

  /// No description provided for @setlistEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi i brani nell\'\'ordine in cui li suonerai.'**
  String get setlistEmptyMessage;

  /// No description provided for @setlistSearchSong.
  ///
  /// In it, this message translates to:
  /// **'Cerca un brano'**
  String get setlistSearchSong;

  /// No description provided for @setlistPosition.
  ///
  /// In it, this message translates to:
  /// **'{index} di {count}'**
  String setlistPosition(int index, int count);

  /// No description provided for @setlistNext.
  ///
  /// In it, this message translates to:
  /// **'Poi: {title}'**
  String setlistNext(String title);

  /// No description provided for @settingsLook.
  ///
  /// In it, this message translates to:
  /// **'Aspetto'**
  String get settingsLook;

  /// No description provided for @settingsThemeLight.
  ///
  /// In it, this message translates to:
  /// **'Chiaro'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In it, this message translates to:
  /// **'Sistema'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeDark.
  ///
  /// In it, this message translates to:
  /// **'Palco'**
  String get settingsThemeDark;

  /// No description provided for @settingsChords.
  ///
  /// In it, this message translates to:
  /// **'Accordi'**
  String get settingsChords;

  /// No description provided for @settingsNotation.
  ///
  /// In it, this message translates to:
  /// **'Nomi degli accordi'**
  String get settingsNotation;

  /// No description provided for @settingsShowChords.
  ///
  /// In it, this message translates to:
  /// **'Mostra gli accordi'**
  String get settingsShowChords;

  /// No description provided for @settingsPlaying.
  ///
  /// In it, this message translates to:
  /// **'Durante l\'\'esecuzione'**
  String get settingsPlaying;

  /// No description provided for @settingsStageTitle.
  ///
  /// In it, this message translates to:
  /// **'Tocca lo spartito per la modalità palco'**
  String get settingsStageTitle;

  /// No description provided for @settingsStageMessage.
  ///
  /// In it, this message translates to:
  /// **'Nasconde barre e comandi; avvicina due dita per ingrandire.'**
  String get settingsStageMessage;

  /// No description provided for @settingsPedalTitle.
  ///
  /// In it, this message translates to:
  /// **'Pedaliera e tastiera'**
  String get settingsPedalTitle;

  /// No description provided for @settingsPedalMessage.
  ///
  /// In it, this message translates to:
  /// **'Pagina giù / freccia giù: avanti (a fine brano passa al successivo della scaletta). Pagina su / freccia su: indietro. Invio: scorrimento automatico.'**
  String get settingsPedalMessage;

  /// No description provided for @settingsLegal.
  ///
  /// In it, this message translates to:
  /// **'Note legali'**
  String get settingsLegal;

  /// No description provided for @settingsLegalText.
  ///
  /// In it, this message translates to:
  /// **'Cantapp non fornisce né distribuisce brani: è un contenitore per i libretti che importi tu. I file originali restano nella memoria privata dell\'\'app e non vengono mai condivisi. Le condivisioni contengono solo il testo estratto, cifrato e leggibile esclusivamente da Cantapp. Testi e musiche appartengono ai rispettivi autori: condividi solo contenuti che hai il diritto di usare.'**
  String get settingsLegalText;

  /// No description provided for @shareMessage.
  ///
  /// In it, this message translates to:
  /// **'Apri con Cantapp: {name}'**
  String shareMessage(String name);

  /// No description provided for @shareFailed.
  ///
  /// In it, this message translates to:
  /// **'Non è stato possibile preparare la condivisione. Riprova.'**
  String get shareFailed;

  /// No description provided for @sharedSongbookTitle.
  ///
  /// In it, this message translates to:
  /// **'Condivisione'**
  String get sharedSongbookTitle;

  /// No description provided for @importTitle.
  ///
  /// In it, this message translates to:
  /// **'Nuovo libretto'**
  String get importTitle;

  /// No description provided for @importMessage.
  ///
  /// In it, this message translates to:
  /// **'Cantapp legge le pagine e trova titoli, testi e accordi.'**
  String get importMessage;

  /// No description provided for @importScan.
  ///
  /// In it, this message translates to:
  /// **'Scansiona le pagine'**
  String get importScan;

  /// No description provided for @importScanMessage.
  ///
  /// In it, this message translates to:
  /// **'Con la fotocamera, un foglio dopo l\'\'altro'**
  String get importScanMessage;

  /// No description provided for @importScanUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Non disponibile su questo dispositivo'**
  String get importScanUnavailable;

  /// No description provided for @importFile.
  ///
  /// In it, this message translates to:
  /// **'Scegli un file'**
  String get importFile;

  /// No description provided for @importFileMessage.
  ///
  /// In it, this message translates to:
  /// **'PDF, testo, ChordPro o condivisione Cantapp'**
  String get importFileMessage;

  /// No description provided for @importPhotos.
  ///
  /// In it, this message translates to:
  /// **'Usa delle foto'**
  String get importPhotos;

  /// No description provided for @importPhotosMessage.
  ///
  /// In it, this message translates to:
  /// **'Diventano le pagine di un solo libretto'**
  String get importPhotosMessage;

  /// No description provided for @importPhotosName.
  ///
  /// In it, this message translates to:
  /// **'Foto del {date}'**
  String importPhotosName(DateTime date);

  /// No description provided for @importScanName.
  ///
  /// In it, this message translates to:
  /// **'Scansione del {date}'**
  String importScanName(DateTime date);

  /// No description provided for @importTipLight.
  ///
  /// In it, this message translates to:
  /// **'Cerca una buona luce, senza ombre sul foglio.'**
  String get importTipLight;

  /// No description provided for @importTipFlat.
  ///
  /// In it, this message translates to:
  /// **'Tieni la pagina più piatta possibile.'**
  String get importTipFlat;

  /// No description provided for @importTipFrame.
  ///
  /// In it, this message translates to:
  /// **'Inquadra una pagina alla volta: lo scatto è automatico. Quando hai finito tocca Salva.'**
  String get importTipFrame;

  /// No description provided for @importScanStart.
  ///
  /// In it, this message translates to:
  /// **'Inizia la scansione'**
  String get importScanStart;

  /// No description provided for @importCameraDenied.
  ///
  /// In it, this message translates to:
  /// **'Per scansionare, consenti la fotocamera a Cantapp nelle Impostazioni del telefono.'**
  String get importCameraDenied;

  /// No description provided for @importPagesFailed.
  ///
  /// In it, this message translates to:
  /// **'Le pagine non sono state salvate. Riprova.'**
  String get importPagesFailed;

  /// No description provided for @importPickerFailed.
  ///
  /// In it, this message translates to:
  /// **'Non è stato possibile aprire la selezione. Riprova.'**
  String get importPickerFailed;

  /// No description provided for @importPhaseQueued.
  ///
  /// In it, this message translates to:
  /// **'In coda'**
  String get importPhaseQueued;

  /// No description provided for @importPhaseReading.
  ///
  /// In it, this message translates to:
  /// **'Lettura…'**
  String get importPhaseReading;

  /// No description provided for @importPhasePages.
  ///
  /// In it, this message translates to:
  /// **'Lettura pagine {percent}%'**
  String importPhasePages(int percent);

  /// No description provided for @importPhaseAnalyzing.
  ///
  /// In it, this message translates to:
  /// **'Riconoscimento titoli e accordi…'**
  String get importPhaseAnalyzing;

  /// No description provided for @importPhaseSaving.
  ///
  /// In it, this message translates to:
  /// **'Salvataggio…'**
  String get importPhaseSaving;

  /// No description provided for @importPhaseDone.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 brano importato} other{{count} brani importati}}'**
  String importPhaseDone(int count);

  /// No description provided for @importOpen.
  ///
  /// In it, this message translates to:
  /// **'Apri'**
  String get importOpen;

  /// No description provided for @importCanClose.
  ///
  /// In it, this message translates to:
  /// **'Puoi chiudere: la lettura continua da sola.'**
  String get importCanClose;

  /// No description provided for @importReadingTitle.
  ///
  /// In it, this message translates to:
  /// **'Leggo le pagine'**
  String get importReadingTitle;

  /// No description provided for @importSearchingTitle.
  ///
  /// In it, this message translates to:
  /// **'Cerco i brani'**
  String get importSearchingTitle;

  /// No description provided for @importPreparingTitle.
  ///
  /// In it, this message translates to:
  /// **'Preparo il libretto'**
  String get importPreparingTitle;

  /// No description provided for @importQueue.
  ///
  /// In it, this message translates to:
  /// **'File {index} di {count}'**
  String importQueue(int index, int count);

  /// No description provided for @importStepPages.
  ///
  /// In it, this message translates to:
  /// **'Lettura delle pagine'**
  String get importStepPages;

  /// No description provided for @importStepSongs.
  ///
  /// In it, this message translates to:
  /// **'Titoli, testi e accordi'**
  String get importStepSongs;

  /// No description provided for @importStepSongbook.
  ///
  /// In it, this message translates to:
  /// **'Libretto'**
  String get importStepSongbook;

  /// No description provided for @importStepPage.
  ///
  /// In it, this message translates to:
  /// **'{page} di {count}'**
  String importStepPage(int page, int count);

  /// No description provided for @importStepDone.
  ///
  /// In it, this message translates to:
  /// **'Fatto'**
  String get importStepDone;

  /// No description provided for @importNameTitle.
  ///
  /// In it, this message translates to:
  /// **'Nome del libretto'**
  String get importNameTitle;

  /// No description provided for @importOpenSongbook.
  ///
  /// In it, this message translates to:
  /// **'Apri il libretto'**
  String get importOpenSongbook;

  /// No description provided for @importChangeName.
  ///
  /// In it, this message translates to:
  /// **'Cambia nome'**
  String get importChangeName;

  /// No description provided for @importReadyTitle.
  ///
  /// In it, this message translates to:
  /// **'Il libretto è pronto'**
  String get importReadyTitle;

  /// No description provided for @importReadyMany.
  ///
  /// In it, this message translates to:
  /// **'{count} libretti pronti'**
  String importReadyMany(int count);

  /// No description provided for @importOnlyLyrics.
  ///
  /// In it, this message translates to:
  /// **'{songs}, solo testo.'**
  String importOnlyLyrics(String songs);

  /// No description provided for @importAllChords.
  ///
  /// In it, this message translates to:
  /// **'{songs} con gli accordi.'**
  String importAllChords(String songs);

  /// No description provided for @importSomeChords.
  ///
  /// In it, this message translates to:
  /// **'{songs}, {count} con gli accordi.'**
  String importSomeChords(String songs, int count);

  /// No description provided for @importAllScores.
  ///
  /// In it, this message translates to:
  /// **'{songs} con lo spartito.'**
  String importAllScores(String songs);

  /// No description provided for @importSomeScores.
  ///
  /// In it, this message translates to:
  /// **'{songs}, {count} con lo spartito.'**
  String importSomeScores(String songs, int count);

  /// No description provided for @importTotal.
  ///
  /// In it, this message translates to:
  /// **'In tutto {songs}.'**
  String importTotal(String songs);

  /// No description provided for @importNotRead.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Un file non è stato letto.} other{{count} file non sono stati letti.}}'**
  String importNotRead(int count);

  /// No description provided for @importGoToSongbooks.
  ///
  /// In it, this message translates to:
  /// **'Vai ai libretti'**
  String get importGoToSongbooks;

  /// No description provided for @importRetry.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get importRetry;

  /// No description provided for @importFailedTitle.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a leggerlo'**
  String get importFailedTitle;

  /// No description provided for @importErrorUnsupported.
  ///
  /// In it, this message translates to:
  /// **'Questo tipo di file non è supportato.'**
  String get importErrorUnsupported;

  /// No description provided for @importErrorNoText.
  ///
  /// In it, this message translates to:
  /// **'Nessun testo riconosciuto nel file.'**
  String get importErrorNoText;

  /// No description provided for @importErrorTooLarge.
  ///
  /// In it, this message translates to:
  /// **'Il file è troppo grande per essere una condivisione.'**
  String get importErrorTooLarge;

  /// No description provided for @importErrorUnknownPackage.
  ///
  /// In it, this message translates to:
  /// **'Il file non è una condivisione di Cantapp.'**
  String get importErrorUnknownPackage;

  /// No description provided for @importErrorNewerVersion.
  ///
  /// In it, this message translates to:
  /// **'Condivisione creata con una versione più recente di Cantapp: aggiorna l\'\'app.'**
  String get importErrorNewerVersion;

  /// No description provided for @importErrorDamaged.
  ///
  /// In it, this message translates to:
  /// **'Il file è danneggiato o è stato modificato.'**
  String get importErrorDamaged;

  /// No description provided for @importErrorEmptyPackage.
  ///
  /// In it, this message translates to:
  /// **'La condivisione non contiene brani.'**
  String get importErrorEmptyPackage;

  /// No description provided for @importErrorUnreadable.
  ///
  /// In it, this message translates to:
  /// **'Il file potrebbe essere rovinato o protetto. Prova con un altro.'**
  String get importErrorUnreadable;

  /// No description provided for @songsAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un brano'**
  String get songsAdd;

  /// No description provided for @editorWords.
  ///
  /// In it, this message translates to:
  /// **'Testo'**
  String get editorWords;

  /// No description provided for @editorChords.
  ///
  /// In it, this message translates to:
  /// **'Accordi'**
  String get editorChords;

  /// No description provided for @editorChordsHelp.
  ///
  /// In it, this message translates to:
  /// **'Tocca una parola per metterci un accordo.'**
  String get editorChordsHelp;

  /// No description provided for @editorNoWords.
  ///
  /// In it, this message translates to:
  /// **'Scrivi prima il testo, poi metti gli accordi.'**
  String get editorNoWords;

  /// No description provided for @editorOriginalShow.
  ///
  /// In it, this message translates to:
  /// **'Mostra l\'\'originale'**
  String get editorOriginalShow;

  /// No description provided for @editorOriginalHide.
  ///
  /// In it, this message translates to:
  /// **'Nascondi l\'\'originale'**
  String get editorOriginalHide;

  /// No description provided for @editorSongbook.
  ///
  /// In it, this message translates to:
  /// **'Libretto'**
  String get editorSongbook;

  /// No description provided for @editorChordOn.
  ///
  /// In it, this message translates to:
  /// **'Accordo su \"{word}\"'**
  String editorChordOn(String word);

  /// No description provided for @editorChordAlone.
  ///
  /// In it, this message translates to:
  /// **'Accordo'**
  String get editorChordAlone;

  /// No description provided for @editorChordsUsed.
  ///
  /// In it, this message translates to:
  /// **'In questo brano'**
  String get editorChordsUsed;

  /// No description provided for @editorChordsAll.
  ///
  /// In it, this message translates to:
  /// **'Tutti'**
  String get editorChordsAll;

  /// No description provided for @editorChordRemove.
  ///
  /// In it, this message translates to:
  /// **'Togli accordo'**
  String get editorChordRemove;

  /// No description provided for @importWrite.
  ///
  /// In it, this message translates to:
  /// **'Scrivi o incolla un brano'**
  String get importWrite;

  /// No description provided for @importWriteMessage.
  ///
  /// In it, this message translates to:
  /// **'Senza file: solo il testo e gli accordi'**
  String get importWriteMessage;

  /// No description provided for @receivedTitle.
  ///
  /// In it, this message translates to:
  /// **'Ricevuto'**
  String get receivedTitle;

  /// No description provided for @receivedAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi alla libreria'**
  String get receivedAdd;

  /// No description provided for @songVersions.
  ///
  /// In it, this message translates to:
  /// **'{count} versioni'**
  String songVersions(int count);

  /// No description provided for @sheetHideChords.
  ///
  /// In it, this message translates to:
  /// **'Nascondi accordi'**
  String get sheetHideChords;

  /// No description provided for @editorCompleteChords.
  ///
  /// In it, this message translates to:
  /// **'Completa gli accordi'**
  String get editorCompleteChords;

  /// No description provided for @editorCheckChords.
  ///
  /// In it, this message translates to:
  /// **'Controlla gli accordi proposti: tocca quelli da cambiare, poi conferma.'**
  String get editorCheckChords;

  /// No description provided for @editorAcceptChords.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{Conferma 1 accordo} other{Conferma {count} accordi}}'**
  String editorAcceptChords(int count);

  /// No description provided for @editorDiscardChords.
  ///
  /// In it, this message translates to:
  /// **'Scarta gli accordi proposti'**
  String get editorDiscardChords;

  /// No description provided for @categories.
  ///
  /// In it, this message translates to:
  /// **'Categorie'**
  String get categories;

  /// No description provided for @categoriesAll.
  ///
  /// In it, this message translates to:
  /// **'Tutti i brani'**
  String get categoriesAll;

  /// No description provided for @categoriesEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessuna categoria'**
  String get categoriesEmptyTitle;

  /// No description provided for @categoriesEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Le categorie arrivano dagli indici dei libretti. Puoi anche metterle tu, dal menu di un brano.'**
  String get categoriesEmptyMessage;

  /// No description provided for @categoryNew.
  ///
  /// In it, this message translates to:
  /// **'Nuova categoria'**
  String get categoryNew;

  /// No description provided for @categoryNewHint.
  ///
  /// In it, this message translates to:
  /// **'Ingresso, Natale, Matrimonio…'**
  String get categoryNewHint;

  /// No description provided for @categoryRename.
  ///
  /// In it, this message translates to:
  /// **'Rinomina categoria'**
  String get categoryRename;

  /// No description provided for @categoryDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'I brani restano nella libreria.'**
  String get categoryDeleteMessage;

  /// No description provided for @categoryEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun brano'**
  String get categoryEmptyTitle;

  /// No description provided for @categoryEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'In questa categoria non ci sono brani.'**
  String get categoryEmptyMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'fr', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
