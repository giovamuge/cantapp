// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get tabSongs => 'Canciones';

  @override
  String get tabSongbooks => 'Libros';

  @override
  String get tabSetlists => 'Listas';

  @override
  String get tabSettings => 'Ajustes';

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    return '$_temp0';
  }

  @override
  String get genericErrorTitle => 'Algo ha salido mal';

  @override
  String get genericErrorMessage => 'Inténtalo de nuevo en un momento.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get rename => 'Cambiar nombre';

  @override
  String get share => 'Compartir';

  @override
  String get close => 'Cerrar';

  @override
  String get back => 'Atrás';

  @override
  String get play => 'Tocar';

  @override
  String get noResultsTitle => 'Sin resultados';

  @override
  String get noResultsMessage => 'Prueba con otras palabras.';

  @override
  String get songsSearchHint => 'Título, verso o número';

  @override
  String get searchFavoritesHint => 'Buscar en favoritas';

  @override
  String get searchStartTitle => '¿Qué recuerdas?';

  @override
  String get searchStartMessage =>
      'Un título, un verso o el número del libro. No pasa nada si hay algún error.';

  @override
  String get songsSearchClear => 'Borrar';

  @override
  String get songsFavorites => 'Favoritas';

  @override
  String get songsNoFavoritesTitle => 'Sin favoritas';

  @override
  String get songsNoFavoritesMessage =>
      'Mantén pulsada una canción para añadirla a favoritas.';

  @override
  String get songsEmptyTitle => 'La biblioteca está vacía';

  @override
  String get songsEmptyMessage =>
      'Importa un libro: Cantapp reconoce títulos, letras y acordes.';

  @override
  String songNumberInline(String number) {
    return 'n.º $number';
  }

  @override
  String get songWithoutSongbook => 'Sin libro';

  @override
  String get songHasChords => 'Con acordes';

  @override
  String get songFavorite => 'Favorita';

  @override
  String get songAddFavorite => 'Añadir a favoritas';

  @override
  String get songRemoveFavorite => 'Quitar de favoritas';

  @override
  String get songAddToSetlist => 'Añadir a una lista';

  @override
  String get songAddedToSetlist => 'Añadida a la lista';

  @override
  String get songEdit => 'Editar letra y acordes';

  @override
  String get songOriginalPage => 'Página original';

  @override
  String get songOriginalImage => 'Imagen original';

  @override
  String get songShowWords => 'Mostrar la letra';

  @override
  String get songShowScore => 'Mostrar la partitura';

  @override
  String get songScore => 'Partitura';

  @override
  String get songDelete => 'Eliminar canción';

  @override
  String get songDeleteMessage =>
      'La canción se quitará de la biblioteca y de las listas.';

  @override
  String get songNotFound => 'Canción no encontrada';

  @override
  String deleteQuestion(String name) {
    return '¿Eliminar \"$name\"?';
  }

  @override
  String get sheetKey => 'Tono';

  @override
  String sheetKeyValue(String key) {
    return 'Tono $key';
  }

  @override
  String sheetCapoValue(int fret) {
    return 'Cejilla $fret';
  }

  @override
  String get sheetKeyAndText => 'Tono y texto';

  @override
  String get sheetText => 'Texto';

  @override
  String get sheetTextSize => 'Tamaño del texto';

  @override
  String get sheetScrollStart => 'Desplazamiento automático';

  @override
  String get sheetScrollStop => 'Detener el desplazamiento';

  @override
  String get sheetSlower => 'Más lento';

  @override
  String get sheetFaster => 'Más rápido';

  @override
  String sheetSpeed(int level) {
    return 'Velocidad $level';
  }

  @override
  String get sheetFollowStart => 'Seguir la voz';

  @override
  String get sheetFollowStop => 'Dejar de seguir la voz';

  @override
  String get sheetFollowDenied =>
      'Para seguir tu voz, permite el micrófono en Ajustes.';

  @override
  String get sheetFollowNoLyrics => 'Esta canción no tiene letra que seguir.';

  @override
  String get sheetFollowUnavailable => 'Micrófono no disponible.';

  @override
  String get sheetChorus => 'Estribillo';

  @override
  String get optionsOriginalKey => 'Volver al tono original';

  @override
  String get optionsKeyDown => 'Bajar un semitono';

  @override
  String get optionsKeyUp => 'Subir un semitono';

  @override
  String get optionsCapo => 'Cejilla';

  @override
  String get optionsNoCapo => 'No';

  @override
  String get optionsCapoDown => 'Bajar la cejilla';

  @override
  String get optionsCapoUp => 'Subir la cejilla';

  @override
  String get optionsShowChords => 'Mostrar acordes';

  @override
  String get optionsItalianNames => 'Nombres Do Re Mi';

  @override
  String chordMajor(String note) {
    return '$note mayor';
  }

  @override
  String chordMinor(String note) {
    return '$note menor';
  }

  @override
  String get chordSimplified => 'Posición simplificada.';

  @override
  String chordFrets(String frets) {
    return 'trastes $frets';
  }

  @override
  String get chordMutedString => 'apagada';

  @override
  String chordLabel(String name, String frets) {
    return 'Acorde $name, $frets';
  }

  @override
  String get editorTitle => 'Editar canción';

  @override
  String get editorTitleMissing => 'El título es obligatorio';

  @override
  String get editorLeaveTitle => '¿Salir sin guardar?';

  @override
  String get editorLeaveMessage => 'Se perderán los cambios.';

  @override
  String get editorLeaveConfirm => 'Salir';

  @override
  String get editorTitleField => 'Título';

  @override
  String get editorArtistField => 'Autor (opcional)';

  @override
  String get editorBodyField => 'Letra y acordes';

  @override
  String get editorHelp =>
      'Puedes pegar una letra con los acordes escritos sobre las palabras: Cantapp los pone en su sitio, entre corchetes. Deja una línea vacía entre las estrofas y escribe Estribillo o Puente encima de esas partes.';

  @override
  String get songbooksImport => 'Importar';

  @override
  String get songbooksEmptyTitle => 'Ningún libro';

  @override
  String get songbooksEmptyMessage =>
      'Escanea las páginas de un libro de papel o importa un PDF, fotos o un texto.';

  @override
  String get songbooksAdd => 'Añadir un libro';

  @override
  String get songbookIndex => 'Índice';

  @override
  String get songbookOriginal => 'Original';

  @override
  String get songbookRename => 'Cambiar nombre del libro';

  @override
  String get songbookDeleteMessage =>
      'Se eliminarán el libro, el archivo original y todas sus canciones.';

  @override
  String get songbookEmptyTitle => 'Ninguna canción';

  @override
  String get songbookEmptyMessage => 'Este libro está vacío.';

  @override
  String get songbookGoToNumber => 'Ir al número';

  @override
  String get songbookSearch => 'Buscar en el libro';

  @override
  String get songbookSearchClose => 'Cerrar búsqueda';

  @override
  String get songbookNumberHint => 'Número';

  @override
  String get songbookSearchHint => 'Título o primer verso';

  @override
  String get sourceMissingTitle => 'Archivo no disponible';

  @override
  String get sourceMissingMessage => 'El archivo original ya no está.';

  @override
  String get setlistsNewTitle => 'Nueva lista';

  @override
  String get setlistsNewHint => 'Ej. Concierto del sábado';

  @override
  String get setlistsCreate => 'Crear';

  @override
  String get setlistsEmptyTitle => 'Ninguna lista';

  @override
  String get setlistsEmptyMessage =>
      'Prepara el orden de las canciones para una celebración, un ensayo o un concierto y pásalas una tras otra, también con pedal.';

  @override
  String get setlistRename => 'Cambiar nombre de la lista';

  @override
  String get setlistDeleteMessage => 'Las canciones siguen en la biblioteca.';

  @override
  String get setlistEdit => 'Editar';

  @override
  String get setlistEditDone => 'Listo';

  @override
  String setlistContinue(int number) {
    return 'Continuar desde la $number';
  }

  @override
  String get setlistRestart => 'Empezar de nuevo';

  @override
  String get setlistPlayed => 'Ya tocada';

  @override
  String setlistRemoveSong(String title) {
    return 'Quitar $title';
  }

  @override
  String setlistMoveSong(String title) {
    return 'Mover $title';
  }

  @override
  String get setlistAddSongs => 'Añadir canciones';

  @override
  String get setlistEmptyTitle => 'Lista vacía';

  @override
  String get setlistEmptyMessage =>
      'Añade las canciones en el orden en que las tocarás.';

  @override
  String get setlistSearchSong => 'Buscar una canción';

  @override
  String setlistPosition(int index, int count) {
    return '$index de $count';
  }

  @override
  String setlistNext(String title) {
    return 'Después: $title';
  }

  @override
  String get settingsLook => 'Aspecto';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeDark => 'Escenario';

  @override
  String get settingsChords => 'Acordes';

  @override
  String get settingsNotation => 'Nombres de los acordes';

  @override
  String get settingsShowChords => 'Mostrar los acordes';

  @override
  String get settingsPlaying => 'Mientras tocas';

  @override
  String get settingsStageTitle => 'Toca la partitura para el modo escenario';

  @override
  String get settingsStageMessage =>
      'Oculta barras y controles; pellizca para ampliar.';

  @override
  String get settingsPedalTitle => 'Pedal y teclado';

  @override
  String get settingsPedalMessage =>
      'Av Pág / flecha abajo: adelante (al final de la canción pasa a la siguiente de la lista). Re Pág / flecha arriba: atrás. Intro: desplazamiento automático.';

  @override
  String get settingsLegal => 'Aviso legal';

  @override
  String get settingsLegalText =>
      'Cantapp no proporciona ni distribuye canciones: es un contenedor para los libros que importas tú. Los archivos originales se quedan en la memoria privada de la app y nunca se comparten. Lo que compartes contiene solo el texto extraído, cifrado y legible únicamente por Cantapp. Las letras y la música pertenecen a sus autores: comparte solo contenido que tengas derecho a usar.';

  @override
  String shareMessage(String name) {
    return 'Abrir con Cantapp: $name';
  }

  @override
  String get shareFailed =>
      'No se ha podido preparar el archivo para compartir. Inténtalo de nuevo.';

  @override
  String get sharedSongbookTitle => 'Canciones compartidas';

  @override
  String get importTitle => 'Nuevo libro';

  @override
  String get importMessage =>
      'Cantapp lee las páginas y encuentra títulos, letras y acordes.';

  @override
  String get importScan => 'Escanear las páginas';

  @override
  String get importScanMessage => 'Con la cámara, una hoja tras otra';

  @override
  String get importScanUnavailable => 'No disponible en este dispositivo';

  @override
  String get importFile => 'Elegir un archivo';

  @override
  String get importFileMessage =>
      'PDF, texto, ChordPro o un archivo de Cantapp';

  @override
  String get importPhotos => 'Usar fotos';

  @override
  String get importPhotosMessage => 'Serán las páginas de un solo libro';

  @override
  String importPhotosName(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Fotos del $dateString';
  }

  @override
  String importScanName(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Escaneo del $dateString';
  }

  @override
  String get importTipLight => 'Busca buena luz, sin sombras sobre la hoja.';

  @override
  String get importTipFlat => 'Mantén la página lo más plana posible.';

  @override
  String get importTipFrame =>
      'Encuadra una página cada vez: la foto es automática. Al terminar, toca Guardar.';

  @override
  String get importScanStart => 'Empezar a escanear';

  @override
  String get importCameraDenied =>
      'Para escanear, permite la cámara a Cantapp en los Ajustes del teléfono.';

  @override
  String get importPagesFailed =>
      'Las páginas no se han guardado. Inténtalo de nuevo.';

  @override
  String get importPickerFailed =>
      'No se ha podido abrir la selección. Inténtalo de nuevo.';

  @override
  String get importPhaseQueued => 'En cola';

  @override
  String get importPhaseReading => 'Leyendo…';

  @override
  String importPhasePages(int percent) {
    return 'Leyendo páginas $percent%';
  }

  @override
  String get importPhaseAnalyzing => 'Reconociendo títulos y acordes…';

  @override
  String get importPhaseSaving => 'Guardando…';

  @override
  String importPhaseDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones importadas',
      one: '1 canción importada',
    );
    return '$_temp0';
  }

  @override
  String get importOpen => 'Abrir';

  @override
  String get importCanClose => 'Puedes cerrar: la lectura continúa sola.';

  @override
  String get importReadingTitle => 'Leyendo las páginas';

  @override
  String get importSearchingTitle => 'Buscando las canciones';

  @override
  String get importPreparingTitle => 'Preparando el libro';

  @override
  String importQueue(int index, int count) {
    return 'Archivo $index de $count';
  }

  @override
  String get importStepPages => 'Lectura de las páginas';

  @override
  String get importStepSongs => 'Títulos, letras y acordes';

  @override
  String get importStepSongbook => 'Libro';

  @override
  String importStepPage(int page, int count) {
    return '$page de $count';
  }

  @override
  String get importStepDone => 'Hecho';

  @override
  String get importNameTitle => 'Nombre del libro';

  @override
  String get importOpenSongbook => 'Abrir el libro';

  @override
  String get importChangeName => 'Cambiar nombre';

  @override
  String get importReadyTitle => 'El libro está listo';

  @override
  String importReadyMany(int count) {
    return '$count libros listos';
  }

  @override
  String importOnlyLyrics(String songs) {
    return '$songs, solo letra.';
  }

  @override
  String importAllChords(String songs) {
    return '$songs con acordes.';
  }

  @override
  String importSomeChords(String songs, int count) {
    return '$songs, $count con acordes.';
  }

  @override
  String importAllScores(String songs) {
    return '$songs con partitura.';
  }

  @override
  String importSomeScores(String songs, int count) {
    return '$songs, $count con partitura.';
  }

  @override
  String importTotal(String songs) {
    return 'En total, $songs.';
  }

  @override
  String importNotRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos no se han leído.',
      one: 'Un archivo no se ha leído.',
    );
    return '$_temp0';
  }

  @override
  String get importGoToSongbooks => 'Ir a los libros';

  @override
  String get importRetry => 'Reintentar';

  @override
  String get importFailedTitle => 'No puedo leerlo';

  @override
  String get importErrorUnsupported => 'Este tipo de archivo no es compatible.';

  @override
  String get importErrorNoText => 'No se ha reconocido texto en el archivo.';

  @override
  String get importErrorTooLarge =>
      'El archivo es demasiado grande para ser un archivo compartido.';

  @override
  String get importErrorUnknownPackage => 'El archivo no es de Cantapp.';

  @override
  String get importErrorNewerVersion =>
      'Compartido con una versión más reciente de Cantapp: actualiza la app.';

  @override
  String get importErrorDamaged => 'El archivo está dañado o se ha modificado.';

  @override
  String get importErrorEmptyPackage =>
      'El archivo compartido no contiene canciones.';

  @override
  String get importErrorUnreadable =>
      'El archivo puede estar dañado o protegido. Prueba con otro.';

  @override
  String get songsAdd => 'Añadir una canción';

  @override
  String get editorWords => 'Letra';

  @override
  String get editorChords => 'Acordes';

  @override
  String get editorChordsHelp => 'Toca una palabra para ponerle un acorde.';

  @override
  String get editorNoWords =>
      'Escribe primero la letra y luego pon los acordes.';

  @override
  String get editorOriginalShow => 'Mostrar el original';

  @override
  String get editorOriginalHide => 'Ocultar el original';

  @override
  String get editorSongbook => 'Libro';

  @override
  String editorChordOn(String word) {
    return 'Acorde en \"$word\"';
  }

  @override
  String get editorChordAlone => 'Acorde';

  @override
  String get editorChordsUsed => 'En esta canción';

  @override
  String get editorChordsAll => 'Todos';

  @override
  String get editorChordRemove => 'Quitar acorde';

  @override
  String get importWrite => 'Escribir o pegar una canción';

  @override
  String get importWriteMessage => 'Sin archivo: solo la letra y los acordes';

  @override
  String get receivedTitle => 'Recibido';

  @override
  String get receivedAdd => 'Añadir a la biblioteca';

  @override
  String songVersions(int count) {
    return '$count versiones';
  }

  @override
  String get sheetHideChords => 'Ocultar acordes';

  @override
  String get editorCompleteChords => 'Completar los acordes';

  @override
  String get editorCheckChords =>
      'Revisa los acordes propuestos: toca los que quieras cambiar y confirma.';

  @override
  String editorAcceptChords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Confirmar $count acordes',
      one: 'Confirmar 1 acorde',
    );
    return '$_temp0';
  }

  @override
  String get editorDiscardChords => 'Descartar los acordes propuestos';

  @override
  String get categories => 'Categorías';

  @override
  String get categoriesAll => 'Todas las canciones';

  @override
  String get categoriesEmptyTitle => 'Sin categorías';

  @override
  String get categoriesEmptyMessage =>
      'Las categorías salen de los índices de los cancioneros. También puedes añadirlas tú, desde el menú de una canción.';

  @override
  String get categoryNew => 'Nueva categoría';

  @override
  String get categoryNewHint => 'Entrada, Navidad, Boda…';

  @override
  String get categoryRename => 'Renombrar categoría';

  @override
  String get categoryDeleteMessage =>
      'Las canciones se quedan en la biblioteca.';

  @override
  String get categoryEmptyTitle => 'Sin canciones';

  @override
  String get categoryEmptyMessage => 'No hay canciones en esta categoría.';
}
