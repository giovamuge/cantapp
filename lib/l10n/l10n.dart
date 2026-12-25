import 'package:cantapp/l10n/gen/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

export 'gen/app_localizations.dart';

/// The words of the app and of its controls. The list Flutter generates still
/// names the controls that are now in `material_ui` and `cupertino_ui`.
const List<LocalizationsDelegate<Object>> localizationsDelegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];

extension AppLocalizationsX on BuildContext {
  /// The words of the app in the user's language.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
