/// Why a file did not become a songbook.
enum ImportError {
  /// Not a kind of file the app reads.
  unsupported,

  /// No words were found in it.
  noText,

  /// Too big to be a package of songs.
  tooLarge,

  /// A `.cantapp` file that Cantapp did not make.
  unknownPackage,

  /// A `.cantapp` file made by a more recent version.
  newerVersion,

  /// A `.cantapp` file that was damaged or changed.
  damagedPackage,

  /// A package with no songs inside.
  emptyPackage,

  /// Broken, protected or impossible to read.
  unreadable,
}

class ImportException implements Exception {
  const new(this.error);

  final ImportError error;

  @override
  String toString() => 'ImportException: ${error.name}';
}

/// Why pages could not be taken with the camera or from photos.
enum PagesError {
  /// The user does not allow the camera.
  cameraDenied,

  /// The system could not hand over the pages.
  failed,
}

class PagesException implements Exception {
  const new(this.error);

  final PagesError error;

  @override
  String toString() => 'PagesException: ${error.name}';
}
