import 'package:equatable/equatable.dart';
import 'package:song_format/song_format.dart';

/// Light, dark or as the system says.
enum ThemePreference { system, light, dark }

/// How the user reads songs.
class Settings extends Equatable {
  const new({
    this.theme = ThemePreference.system,
    this.notation = Notation.italian,
    this.fontScale = 1,
    this.showChords = true,
  });

  /// The settings of who has never changed them, in the language they speak:
  /// chords are called Do Re Mi where notes are.
  new forLanguage(String languageCode)
    : this(
        notation: _solfege.contains(languageCode)
            ? Notation.italian
            : Notation.english,
      );

  static const _solfege = {'it', 'es', 'fr', 'pt', 'ro', 'ca', 'gl'};

  static const minFontScale = 0.7;
  static const maxFontScale = 2.6;

  final ThemePreference theme;
  final Notation notation;

  /// Lyrics size multiplier, between [minFontScale] and [maxFontScale].
  final double fontScale;
  final bool showChords;

  Settings copyWith({
    ThemePreference? theme,
    Notation? notation,
    double? fontScale,
    bool? showChords,
  }) => Settings(
    theme: theme ?? this.theme,
    notation: notation ?? this.notation,
    fontScale: fontScale?.clamp(minFontScale, maxFontScale) ?? this.fontScale,
    showChords: showChords ?? this.showChords,
  );

  @override
  List<Object> get props => [theme, notation, fontScale, showChords];
}
