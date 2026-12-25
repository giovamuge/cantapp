import 'package:bloc_test/bloc_test.dart';
import 'package:cantapp/settings/settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:settings_repository/settings_repository.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository;

void main() {
  group(SettingsCubit, () {
    late SettingsRepository repository;

    setUpAll(() => registerFallbackValue(const Settings()));

    setUp(() {
      repository = _MockSettingsRepository();
      when(() => repository.save(any())).thenAnswer((_) async {});
    });

    SettingsCubit build() => SettingsCubit(
      settingsRepository: repository,
      initial: const Settings(),
    );

    test('starts from the saved settings', () {
      expect(build().state, const Settings());
    });

    blocTest<SettingsCubit, Settings>(
      'shows and saves the new theme',
      build: build,
      act: (cubit) => cubit.setTheme(ThemePreference.dark),
      expect: () => [const Settings(theme: ThemePreference.dark)],
      verify: (_) => verify(
        () => repository.save(const Settings(theme: ThemePreference.dark)),
      ).called(1),
    );

    blocTest<SettingsCubit, Settings>(
      'saves nothing when nothing changes',
      build: build,
      act: (cubit) => cubit.setTheme(const Settings().theme),
      expect: () => <Settings>[],
      verify: (_) => verifyNever(() => repository.save(any())),
    );

    blocTest<SettingsCubit, Settings>(
      'keeps the change on screen and reports when saving fails',
      setUp: () => when(() => repository.save(any())).thenThrow(Exception()),
      build: build,
      act: (cubit) => cubit.setNotation(Notation.english),
      expect: () => [const Settings(notation: Notation.english)],
      errors: () => [isA<Exception>()],
    );
  });
}
