// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get tabSongs => 'Chants';

  @override
  String get tabSongbooks => 'Recueils';

  @override
  String get tabSetlists => 'Setlists';

  @override
  String get tabSettings => 'Réglages';

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chants',
      one: '1 chant',
      zero: '0 chant',
    );
    return '$_temp0';
  }

  @override
  String get genericErrorTitle => 'Un problème est survenu';

  @override
  String get genericErrorMessage => 'Réessayez dans un instant.';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get rename => 'Renommer';

  @override
  String get share => 'Partager';

  @override
  String get close => 'Fermer';

  @override
  String get back => 'Retour';

  @override
  String get play => 'Jouer';

  @override
  String get noResultsTitle => 'Aucun résultat';

  @override
  String get noResultsMessage => 'Essayez avec d\'autres mots.';

  @override
  String get songsSearchHint => 'Titre, vers ou numéro';

  @override
  String get searchFavoritesHint => 'Chercher dans les favoris';

  @override
  String get searchStartTitle => 'De quoi vous souvenez-vous ?';

  @override
  String get searchStartMessage =>
      'Un titre, un vers ou le numéro dans le recueil. Quelques fautes ne gênent pas.';

  @override
  String get songsSearchClear => 'Effacer';

  @override
  String get songsFavorites => 'Favoris';

  @override
  String get songsNoFavoritesTitle => 'Aucun favori';

  @override
  String get songsNoFavoritesMessage =>
      'Touchez longuement un chant pour l\'ajouter aux favoris.';

  @override
  String get songsEmptyTitle => 'La bibliothèque est vide';

  @override
  String get songsEmptyMessage =>
      'Importez un recueil : Cantapp reconnaît les titres, les paroles et les accords.';

  @override
  String songNumberInline(String number) {
    return 'n° $number';
  }

  @override
  String get songWithoutSongbook => 'Sans recueil';

  @override
  String get songHasChords => 'Avec accords';

  @override
  String get songFavorite => 'Favori';

  @override
  String get songAddFavorite => 'Ajouter aux favoris';

  @override
  String get songRemoveFavorite => 'Retirer des favoris';

  @override
  String get songAddToSetlist => 'Ajouter à une setlist';

  @override
  String get songAddedToSetlist => 'Ajouté à la setlist';

  @override
  String get songEdit => 'Modifier paroles et accords';

  @override
  String get songOriginalPage => 'Page d\'origine';

  @override
  String get songOriginalImage => 'Image d\'origine';

  @override
  String get songShowWords => 'Afficher les paroles';

  @override
  String get songShowScore => 'Afficher la partition';

  @override
  String get songScore => 'Partition';

  @override
  String get songDelete => 'Supprimer le chant';

  @override
  String get songDeleteMessage =>
      'Le chant sera retiré de la bibliothèque et des setlists.';

  @override
  String get songNotFound => 'Chant introuvable';

  @override
  String deleteQuestion(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get sheetKey => 'Tonalité';

  @override
  String sheetKeyValue(String key) {
    return 'Tonalité $key';
  }

  @override
  String sheetCapoValue(int fret) {
    return 'Capo $fret';
  }

  @override
  String get sheetKeyAndText => 'Tonalité et texte';

  @override
  String get sheetText => 'Texte';

  @override
  String get sheetTextSize => 'Taille du texte';

  @override
  String get sheetScrollStart => 'Défilement automatique';

  @override
  String get sheetScrollStop => 'Arrêter le défilement';

  @override
  String get sheetSlower => 'Plus lent';

  @override
  String get sheetFaster => 'Plus rapide';

  @override
  String sheetSpeed(int level) {
    return 'Vitesse $level';
  }

  @override
  String get sheetFollowStart => 'Suivre la voix';

  @override
  String get sheetFollowStop => 'Ne plus suivre la voix';

  @override
  String get sheetFollowDenied =>
      'Pour suivre votre voix, autorisez le micro dans les Réglages.';

  @override
  String get sheetFollowNoLyrics => 'Ce chant n\'a pas de paroles à suivre.';

  @override
  String get sheetFollowUnavailable => 'Micro indisponible.';

  @override
  String get sheetChorus => 'Refrain';

  @override
  String get optionsOriginalKey => 'Revenir à la tonalité d\'origine';

  @override
  String get optionsKeyDown => 'Baisser d\'un demi-ton';

  @override
  String get optionsKeyUp => 'Monter d\'un demi-ton';

  @override
  String get optionsCapo => 'Capo';

  @override
  String get optionsNoCapo => 'Non';

  @override
  String get optionsCapoDown => 'Descendre le capo';

  @override
  String get optionsCapoUp => 'Monter le capo';

  @override
  String get optionsShowChords => 'Afficher les accords';

  @override
  String get optionsItalianNames => 'Noms Do Ré Mi';

  @override
  String chordMajor(String note) {
    return '$note majeur';
  }

  @override
  String chordMinor(String note) {
    return '$note mineur';
  }

  @override
  String get chordSimplified => 'Position simplifiée.';

  @override
  String chordFrets(String frets) {
    return 'cases $frets';
  }

  @override
  String get chordMutedString => 'étouffée';

  @override
  String chordLabel(String name, String frets) {
    return 'Accord $name, $frets';
  }

  @override
  String get editorTitle => 'Modifier le chant';

  @override
  String get editorTitleMissing => 'Le titre est obligatoire';

  @override
  String get editorLeaveTitle => 'Quitter sans enregistrer ?';

  @override
  String get editorLeaveMessage => 'Vos modifications seront perdues.';

  @override
  String get editorLeaveConfirm => 'Quitter';

  @override
  String get editorTitleField => 'Titre';

  @override
  String get editorArtistField => 'Auteur (facultatif)';

  @override
  String get editorBodyField => 'Paroles et accords';

  @override
  String get editorHelp =>
      'Vous pouvez coller des paroles avec les accords écrits au-dessus des mots : Cantapp les met à leur place, entre crochets. Laissez une ligne vide entre les couplets et écrivez Refrain ou Pont au-dessus de ces parties.';

  @override
  String get songbooksImport => 'Importer';

  @override
  String get songbooksEmptyTitle => 'Aucun recueil';

  @override
  String get songbooksEmptyMessage =>
      'Numérisez les pages d\'un recueil papier, ou importez un PDF, des photos ou un texte.';

  @override
  String get songbooksAdd => 'Ajouter un recueil';

  @override
  String get songbookIndex => 'Sommaire';

  @override
  String get songbookOriginal => 'Original';

  @override
  String get songbookRename => 'Renommer le recueil';

  @override
  String get songbookDeleteMessage =>
      'Le recueil, son fichier d\'origine et tous ses chants seront supprimés.';

  @override
  String get songbookEmptyTitle => 'Aucun chant';

  @override
  String get songbookEmptyMessage => 'Ce recueil est vide.';

  @override
  String get songbookGoToNumber => 'Aller au numéro';

  @override
  String get songbookSearch => 'Chercher dans le recueil';

  @override
  String get songbookSearchClose => 'Fermer la recherche';

  @override
  String get songbookNumberHint => 'Numéro';

  @override
  String get songbookSearchHint => 'Titre ou premier vers';

  @override
  String get sourceMissingTitle => 'Fichier indisponible';

  @override
  String get sourceMissingMessage => 'Le fichier d\'origine n\'est plus là.';

  @override
  String get setlistsNewTitle => 'Nouvelle setlist';

  @override
  String get setlistsNewHint => 'Ex. Concert de samedi';

  @override
  String get setlistsCreate => 'Créer';

  @override
  String get setlistsEmptyTitle => 'Aucune setlist';

  @override
  String get setlistsEmptyMessage =>
      'Préparez l\'ordre des chants pour une célébration, une répétition ou un concert et enchaînez-les, même avec une pédale.';

  @override
  String get setlistRename => 'Renommer la setlist';

  @override
  String get setlistDeleteMessage => 'Les chants restent dans la bibliothèque.';

  @override
  String get setlistEdit => 'Modifier';

  @override
  String get setlistEditDone => 'OK';

  @override
  String setlistContinue(int number) {
    return 'Reprendre au $number';
  }

  @override
  String get setlistRestart => 'Recommencer';

  @override
  String get setlistPlayed => 'Déjà joué';

  @override
  String setlistRemoveSong(String title) {
    return 'Retirer $title';
  }

  @override
  String setlistMoveSong(String title) {
    return 'Déplacer $title';
  }

  @override
  String get setlistAddSongs => 'Ajouter des chants';

  @override
  String get setlistEmptyTitle => 'Setlist vide';

  @override
  String get setlistEmptyMessage =>
      'Ajoutez les chants dans l\'ordre où vous les jouerez.';

  @override
  String get setlistSearchSong => 'Chercher un chant';

  @override
  String setlistPosition(int index, int count) {
    return '$index sur $count';
  }

  @override
  String setlistNext(String title) {
    return 'Ensuite : $title';
  }

  @override
  String get settingsLook => 'Apparence';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeSystem => 'Système';

  @override
  String get settingsThemeDark => 'Scène';

  @override
  String get settingsChords => 'Accords';

  @override
  String get settingsNotation => 'Noms des accords';

  @override
  String get settingsShowChords => 'Afficher les accords';

  @override
  String get settingsPlaying => 'Pendant que vous jouez';

  @override
  String get settingsStageTitle => 'Touchez la partition pour le mode scène';

  @override
  String get settingsStageMessage =>
      'Masque les barres et les commandes ; pincez pour agrandir.';

  @override
  String get settingsPedalTitle => 'Pédale et clavier';

  @override
  String get settingsPedalMessage =>
      'Page suivante / flèche bas : avancer (à la fin d\'un chant, passe au suivant de la setlist). Page précédente / flèche haut : reculer. Entrée : défilement automatique.';

  @override
  String get settingsLegal => 'Mentions légales';

  @override
  String get settingsLegalText =>
      'Cantapp ne fournit ni ne distribue de chants : c\'est un contenant pour les recueils que vous importez. Les fichiers d\'origine restent dans la mémoire privée de l\'app et ne sont jamais partagés. Les partages contiennent seulement le texte extrait, chiffré et lisible uniquement par Cantapp. Les paroles et la musique appartiennent à leurs auteurs : ne partagez que ce que vous avez le droit d\'utiliser.';

  @override
  String shareMessage(String name) {
    return 'Ouvrir avec Cantapp : $name';
  }

  @override
  String get shareFailed => 'Impossible de préparer le partage. Réessayez.';

  @override
  String get sharedSongbookTitle => 'Chants partagés';

  @override
  String get importTitle => 'Nouveau recueil';

  @override
  String get importMessage =>
      'Cantapp lit les pages et trouve les titres, les paroles et les accords.';

  @override
  String get importScan => 'Numériser les pages';

  @override
  String get importScanMessage =>
      'Avec l\'appareil photo, une feuille après l\'autre';

  @override
  String get importScanUnavailable => 'Indisponible sur cet appareil';

  @override
  String get importFile => 'Choisir un fichier';

  @override
  String get importFileMessage => 'PDF, texte, ChordPro ou partage Cantapp';

  @override
  String get importPhotos => 'Utiliser des photos';

  @override
  String get importPhotosMessage =>
      'Elles deviennent les pages d\'un seul recueil';

  @override
  String importPhotosName(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Photos du $dateString';
  }

  @override
  String importScanName(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Numérisation du $dateString';
  }

  @override
  String get importTipLight =>
      'Cherchez une bonne lumière, sans ombres sur la feuille.';

  @override
  String get importTipFlat => 'Gardez la page aussi plate que possible.';

  @override
  String get importTipFrame =>
      'Cadrez une page à la fois : la prise est automatique. Une fois terminé, touchez Enregistrer.';

  @override
  String get importScanStart => 'Commencer la numérisation';

  @override
  String get importCameraDenied =>
      'Pour numériser, autorisez l\'appareil photo pour Cantapp dans les Réglages du téléphone.';

  @override
  String get importPagesFailed =>
      'Les pages n\'ont pas été enregistrées. Réessayez.';

  @override
  String get importPickerFailed =>
      'Impossible d\'ouvrir la sélection. Réessayez.';

  @override
  String get importPhaseQueued => 'En attente';

  @override
  String get importPhaseReading => 'Lecture…';

  @override
  String importPhasePages(int percent) {
    return 'Lecture des pages $percent %';
  }

  @override
  String get importPhaseAnalyzing =>
      'Reconnaissance des titres et des accords…';

  @override
  String get importPhaseSaving => 'Enregistrement…';

  @override
  String importPhaseDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chants importés',
      one: '1 chant importé',
      zero: '0 chant importé',
    );
    return '$_temp0';
  }

  @override
  String get importOpen => 'Ouvrir';

  @override
  String get importCanClose =>
      'Vous pouvez fermer : la lecture continue toute seule.';

  @override
  String get importReadingTitle => 'Je lis les pages';

  @override
  String get importSearchingTitle => 'Je cherche les chants';

  @override
  String get importPreparingTitle => 'Je prépare le recueil';

  @override
  String importQueue(int index, int count) {
    return 'Fichier $index sur $count';
  }

  @override
  String get importStepPages => 'Lecture des pages';

  @override
  String get importStepSongs => 'Titres, paroles et accords';

  @override
  String get importStepSongbook => 'Recueil';

  @override
  String importStepPage(int page, int count) {
    return '$page sur $count';
  }

  @override
  String get importStepDone => 'Terminé';

  @override
  String get importNameTitle => 'Nom du recueil';

  @override
  String get importOpenSongbook => 'Ouvrir le recueil';

  @override
  String get importChangeName => 'Changer le nom';

  @override
  String get importReadyTitle => 'Le recueil est prêt';

  @override
  String importReadyMany(int count) {
    return '$count recueils prêts';
  }

  @override
  String importOnlyLyrics(String songs) {
    return '$songs, paroles seules.';
  }

  @override
  String importAllChords(String songs) {
    return '$songs avec accords.';
  }

  @override
  String importSomeChords(String songs, int count) {
    return '$songs, dont $count avec accords.';
  }

  @override
  String importAllScores(String songs) {
    return '$songs avec partition.';
  }

  @override
  String importSomeScores(String songs, int count) {
    return '$songs, dont $count avec partition.';
  }

  @override
  String importTotal(String songs) {
    return 'En tout, $songs.';
  }

  @override
  String importNotRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers n\'ont pas été lus.',
      one: 'Un fichier n\'a pas été lu.',
    );
    return '$_temp0';
  }

  @override
  String get importGoToSongbooks => 'Aller aux recueils';

  @override
  String get importRetry => 'Réessayer';

  @override
  String get importFailedTitle => 'Je n\'arrive pas à le lire';

  @override
  String get importErrorUnsupported =>
      'Ce type de fichier n\'est pas pris en charge.';

  @override
  String get importErrorNoText => 'Aucun texte reconnu dans le fichier.';

  @override
  String get importErrorTooLarge =>
      'Le fichier est trop volumineux pour être un partage.';

  @override
  String get importErrorUnknownPackage =>
      'Le fichier n\'est pas un partage Cantapp.';

  @override
  String get importErrorNewerVersion =>
      'Partage créé avec une version plus récente de Cantapp : mettez l\'app à jour.';

  @override
  String get importErrorDamaged => 'Le fichier est endommagé ou a été modifié.';

  @override
  String get importErrorEmptyPackage => 'Le partage ne contient aucun chant.';

  @override
  String get importErrorUnreadable =>
      'Le fichier est peut-être abîmé ou protégé. Essayez-en un autre.';

  @override
  String get songsAdd => 'Ajouter un chant';

  @override
  String get editorWords => 'Texte';

  @override
  String get editorChords => 'Accords';

  @override
  String get editorChordsHelp => 'Touchez un mot pour y mettre un accord.';

  @override
  String get editorNoWords =>
      'Écrivez d\'abord les paroles, puis ajoutez les accords.';

  @override
  String get editorOriginalShow => 'Afficher l\'original';

  @override
  String get editorOriginalHide => 'Masquer l\'original';

  @override
  String get editorSongbook => 'Recueil';

  @override
  String editorChordOn(String word) {
    return 'Accord sur « $word »';
  }

  @override
  String get editorChordAlone => 'Accord';

  @override
  String get editorChordsUsed => 'Dans ce chant';

  @override
  String get editorChordsAll => 'Tous';

  @override
  String get editorChordRemove => 'Retirer l\'accord';

  @override
  String get importWrite => 'Écrire ou coller un chant';

  @override
  String get importWriteMessage =>
      'Sans fichier : seulement paroles et accords';

  @override
  String get receivedTitle => 'Reçu';

  @override
  String get receivedAdd => 'Ajouter à la bibliothèque';

  @override
  String songVersions(int count) {
    return '$count versions';
  }

  @override
  String get sheetHideChords => 'Masquer les accords';

  @override
  String get editorCompleteChords => 'Compléter les accords';

  @override
  String get editorCheckChords =>
      'Vérifiez les accords proposés : touchez ceux à changer, puis confirmez.';

  @override
  String editorAcceptChords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Confirmer $count accords',
      one: 'Confirmer 1 accord',
    );
    return '$_temp0';
  }

  @override
  String get editorDiscardChords => 'Ignorer les accords proposés';

  @override
  String get categories => 'Catégories';

  @override
  String get categoriesAll => 'Tous les chants';

  @override
  String get categoriesEmptyTitle => 'Aucune catégorie';

  @override
  String get categoriesEmptyMessage =>
      'Les catégories viennent des index des recueils. Vous pouvez aussi les ajouter depuis le menu d’un chant.';

  @override
  String get categoryNew => 'Nouvelle catégorie';

  @override
  String get categoryNewHint => 'Entrée, Noël, Mariage…';

  @override
  String get categoryRename => 'Renommer la catégorie';

  @override
  String get categoryDeleteMessage =>
      'Les chants restent dans la bibliothèque.';

  @override
  String get categoryEmptyTitle => 'Aucun chant';

  @override
  String get categoryEmptyMessage =>
      'Il n’y a pas de chant dans cette catégorie.';
}
