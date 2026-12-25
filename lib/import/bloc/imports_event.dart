part of 'imports_bloc.dart';

sealed class ImportsEvent extends Equatable {
  const new();

  @override
  List<Object> get props => [];
}

/// The user chose something to import.
final class ImportsSourcesAdded extends ImportsEvent {
  const new(this.sources);

  final List<ImportSource> sources;

  @override
  List<Object> get props => [sources];
}

/// The user has seen how the finished imports went.
final class ImportsFinishedDismissed extends ImportsEvent {
  const new();
}

final class _ImportsJobStarted extends ImportsEvent {
  const new(this.source);

  final ImportSource source;

  @override
  List<Object> get props => [source];
}
