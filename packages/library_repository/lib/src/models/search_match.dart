import 'package:equatable/equatable.dart';

/// A part of a text, its end excluded.
typedef TextMark = ({int start, int end});

/// Why a song was found: the words searched, where they are.
class SearchMatch extends Equatable {
  const new({this.title = const [], this.line, this.lineMarks = const []});

  /// Words found in the title.
  final List<TextMark> title;

  /// The line of the lyrics that tells the most, if the title is not enough.
  final String? line;
  final List<TextMark> lineMarks;

  @override
  List<Object?> get props => [title, line, lineMarks];
}
