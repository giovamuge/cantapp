part of 'source_cubit.dart';

sealed class SourceState extends Equatable {
  const new();

  @override
  List<Object> get props => [];
}

final class SourceInProgress extends SourceState {
  const new();
}

final class SourceSuccess extends SourceState {
  const new({required this.songbook, required this.path});

  final Songbook songbook;
  final String path;

  @override
  List<Object> get props => [songbook, path];
}

/// The original is not there any more, or cannot be found.
final class SourceFailure extends SourceState {
  const new();
}
