import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Cantapp's palette: warm paper, dark ink and the orange of the logo. The
/// orange marks where the musician is and the main action, nothing else.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const new({
    required this.page,
    required this.card,
    required this.text,
    required this.secondary,
    required this.hairline,
    required this.tag,
    required this.tagInk,
    required this.accent,
  });

  /// The logo's orange: for fills, with [ink] on top. Too light for text on
  /// paper, where [accent] is used instead.
  static const brand = Color(0xFFF67E00);
  static const ink = Color(0xFF211408);

  static const light = AppColors(
    page: Color(0xFFFBF8F3),
    card: Color(0xFFFFFFFF),
    text: Color(0xFF000000),
    secondary: Color(0xFF6F675E),
    hairline: Color(0x1F3C2A18),
    tag: Color(0xFFF0E5D6),
    tagInk: Color(0xFF5A3A17),
    accent: Color(0xFFB25400),
  );

  static const dark = AppColors(
    page: Color(0xFF120E0A),
    card: Color(0xFF211B15),
    text: Color(0xFFFFFFFF),
    secondary: Color(0xFFA89F94),
    hairline: Color(0x26F3D9B8),
    tag: Color(0xFF3A2E22),
    tagInk: Color(0xFFF3D9B8),
    accent: Color(0xFFFF9E3D),
  );

  final Color page;
  final Color card;
  final Color text;
  final Color secondary;
  final Color hairline;

  /// Background and text of chord and key labels.
  final Color tag;
  final Color tagInk;

  /// The brand orange adjusted to be readable as text and icons.
  final Color accent;

  @override
  AppColors copyWith({Color? page}) => AppColors(
    page: page ?? this.page,
    card: card,
    text: text,
    secondary: secondary,
    hairline: hairline,
    tag: tag,
    tagInk: tagInk,
    accent: accent,
  );

  @override
  AppColors lerp(AppColors? other, double t) => other == null
      ? this
      : AppColors(
          page: Color.lerp(page, other.page, t)!,
          card: Color.lerp(card, other.card, t)!,
          text: Color.lerp(text, other.text, t)!,
          secondary: Color.lerp(secondary, other.secondary, t)!,
          hairline: Color.lerp(hairline, other.hairline, t)!,
          tag: Color.lerp(tag, other.tag, t)!,
          tagInk: Color.lerp(tagInk, other.tagInk, t)!,
          accent: Color.lerp(accent, other.accent, t)!,
        );
}

extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

/// Text sizes of the design. Colors come from the surrounding text style; the
/// family is the platform's own.
abstract final class AppText {
  static const largeTitle = TextStyle(
    fontSize: 34,
    height: 1.15,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
  );
  static const headline = TextStyle(
    fontSize: 17,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
  );
  static const body = TextStyle(fontSize: 17, height: 1.3, letterSpacing: -0.3);
  static const callout = TextStyle(
    fontSize: 15,
    height: 1.3,
    letterSpacing: -0.15,
  );
  static const caption = TextStyle(fontSize: 13, height: 1.25);
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final c = dark ? AppColors.dark : AppColors.light;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.brand,
        brightness: brightness,
      ).copyWith(
        primary: c.accent,
        onPrimary: dark ? AppColors.ink : Colors.white,
        primaryContainer: c.tag,
        onPrimaryContainer: c.tagInk,
        secondaryContainer: c.tag,
        onSecondaryContainer: c.tagInk,
        surface: c.page,
        onSurface: c.text,
        onSurfaceVariant: c.secondary,
        outlineVariant: c.hairline,
        surfaceContainerLowest: c.card,
        surfaceContainerLow: c.card,
        surfaceContainer: c.card,
        surfaceContainerHigh: c.card,
        surfaceContainerHighest: c.tag,
        surfaceTint: Colors.transparent,
      );
  final type = Typography.material2021(platform: defaultTargetPlatform);
  final base = ThemeData(
    colorScheme: scheme,
    // Material's wide tracking is made for labels, not for reading.
    typography: type.copyWith(
      englishLike: type.englishLike.apply(letterSpacingFactor: 0),
    ),
    // Feedback is a press animation and haptics, never ink filling a shape.
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    splashColor: Colors.transparent,
    hoverColor: Colors.transparent,
  );
  const noOverlay = WidgetStatePropertyAll(Colors.transparent);
  return base.copyWith(
    scaffoldBackgroundColor: c.page,
    appBarTheme: AppBarTheme(
      backgroundColor: c.page,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: (dark ? type.white : type.black).titleLarge
          ?.merge(AppText.largeTitle)
          .copyWith(fontSize: 24, color: c.text),
    ),
    dividerTheme: DividerThemeData(color: c.hairline, space: 1, thickness: 0.5),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.page,
      shape: const RoundedSuperellipseBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
      ),
    ),
    searchBarTheme: SearchBarThemeData(
      elevation: const WidgetStatePropertyAll(0),
      overlayColor: noOverlay,
      backgroundColor: WidgetStatePropertyAll(c.card),
    ),
    extensions: [c],
  );
}
