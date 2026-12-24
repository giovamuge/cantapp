import 'package:equatable/equatable.dart';

/// What a songbook was made from.
enum SourceKind { pdf, image, text, shared }

/// A collection of songs, imported or received.
class Songbook extends Equatable {
  const new({
    required this.id,
    required this.title,
    required this.kind,
    this.hasOriginal = false,
    this.pageCount = 0,
    this.songCount = 0,
  });

  final int id;
  final String title;
  final SourceKind kind;

  /// Whether the file it was made from is kept, to look at its pages.
  final bool hasOriginal;
  final int pageCount;
  final int songCount;

  @override
  List<Object> get props => [
    id,
    title,
    kind,
    hasOriginal,
    pageCount,
    songCount,
  ];
}
