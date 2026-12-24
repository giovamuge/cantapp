/// The distances of the app, all on a grid of 4. What belongs together is
/// closer than what does not: rows of a group [s] or [m], a title and its
/// content [xl], one section and the next [xxl].
abstract final class Space {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;

  /// Between the edges of the screen and what is on it: titles, cards, covers
  /// and rows all start on the same line.
  static const page = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}
