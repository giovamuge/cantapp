import 'package:cantapp/l10n/l10n.dart';
import 'package:import_repository/import_repository.dart';

extension ImportErrorMessage on ImportError {
  /// What went wrong, for the user.
  String message(AppLocalizations l10n) => switch (this) {
    ImportError.unsupported => l10n.importErrorUnsupported,
    ImportError.noText => l10n.importErrorNoText,
    ImportError.tooLarge => l10n.importErrorTooLarge,
    ImportError.unknownPackage => l10n.importErrorUnknownPackage,
    ImportError.newerVersion => l10n.importErrorNewerVersion,
    ImportError.damagedPackage => l10n.importErrorDamaged,
    ImportError.emptyPackage => l10n.importErrorEmptyPackage,
    ImportError.unreadable => l10n.importErrorUnreadable,
  };
}
