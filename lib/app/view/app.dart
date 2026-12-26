import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/app/router/app_router.dart';
import 'package:cantapp/import/import.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/received/received.dart';
import 'package:cantapp/settings/settings.dart';
import 'package:cantapp/share/share.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:import_repository/import_repository.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:voice_repository/voice_repository.dart';

/// Gives the repositories, and what lives as long as the app, to every page.
class App extends StatelessWidget {
  const new({
    required this.libraryRepository,
    required this.settingsRepository,
    required this.importRepository,
    required this.voiceRepository,
    required this.settings,
    super.key,
  });

  final LibraryRepository libraryRepository;
  final SettingsRepository settingsRepository;
  final ImportRepository importRepository;
  final VoiceRepository voiceRepository;

  /// The settings as saved.
  final Settings settings;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: libraryRepository),
      RepositoryProvider.value(value: importRepository),
      RepositoryProvider.value(value: voiceRepository),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => SettingsCubit(
            settingsRepository: settingsRepository,
            initial: settings,
          ),
        ),
        BlocProvider(
          create: (_) => ShareCubit(libraryRepository: libraryRepository),
        ),
        BlocProvider(
          create: (_) => ImportsBloc(
            importRepository: importRepository,
            libraryRepository: libraryRepository,
            defaultTitle: lookupAppLocalizations(
              basicLocaleListResolution(
                WidgetsBinding.instance.platformDispatcher.locales,
                AppLocalizations.supportedLocales,
              ),
            ).sharedSongbookTitle,
          ),
        ),
      ],
      child: const AppView(),
    ),
  );
}

class AppView extends StatefulWidget {
  @visibleForTesting
  const new({super.key});

  @override
  State<AppView> createState() => _AppViewState();
}

class _AppViewState extends State<AppView> {
  final GoRouter _router = createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Cantapp',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    themeMode: switch (context.select<SettingsCubit, ThemePreference>(
      (cubit) => cubit.state.theme,
    )) {
      ThemePreference.system => ThemeMode.system,
      ThemePreference.light => ThemeMode.light,
      ThemePreference.dark => ThemeMode.dark,
    },
    localizationsDelegates: localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: _router,
    builder: (context, child) => AnnotatedRegion(
      value: _systemBars(Theme.of(context).brightness),
      child: ReceivedListener(
        onReceived: (source) =>
            unawaited(_router.push('/received', extra: source)),
        child: MessageHost(child: ShareListener(child: child!)),
      ),
    ),
  );
}

/// The page shows behind the system bars; their icons follow the theme of the
/// app, that can differ from the one of the device.
SystemUiOverlayStyle _systemBars(Brightness theme) {
  final icons = theme == Brightness.dark ? Brightness.light : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarBrightness: theme,
    statusBarIconBrightness: icons,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
    systemNavigationBarIconBrightness: icons,
  );
}
