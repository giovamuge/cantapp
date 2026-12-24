import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/settings/settings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:voice_repository/voice_repository.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

class _MockSettingsRepository extends Mock implements SettingsRepository;

class _MockVoiceRepository extends Mock implements VoiceRepository;

extension PumpApp on WidgetTester {
  /// Shows [widget] with the theme, the words and the repositories of the app.
  Future<void> pumpApp(
    Widget widget, {
    LibraryRepository? libraryRepository,
    VoiceRepository? voiceRepository,
    Settings settings = const Settings(),
  }) {
    final settingsRepository = _MockSettingsRepository();
    when(() => settingsRepository.save(settings)).thenAnswer((_) async {});
    return pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<LibraryRepository>.value(
            value: libraryRepository ?? _MockLibraryRepository(),
          ),
          RepositoryProvider<VoiceRepository>.value(
            value: voiceRepository ?? _MockVoiceRepository(),
          ),
        ],
        child: BlocProvider(
          create: (_) => SettingsCubit(
            settingsRepository: settingsRepository,
            initial: settings,
          ),
          child: MaterialApp(
            locale: const Locale('it'),
            theme: buildTheme(Brightness.light),
            localizationsDelegates: localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: widget,
          ),
        ),
      ),
    );
  }
}
