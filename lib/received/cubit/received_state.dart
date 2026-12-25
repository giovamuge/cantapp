part of 'received_cubit.dart';

sealed class ReceivedState extends Equatable {
  const new();

  @override
  List<Object> get props => [];
}

final class ReceivedReading extends ReceivedState {
  const new();
}

/// What the file contains, not in the library yet.
final class ReceivedReady extends ReceivedState {
  const new(this.songbook, {this.adding = false, this.failed = false});

  final ImportedSongbook songbook;
  final bool adding;

  /// The last attempt to add it did not work.
  final bool failed;

  @override
  List<Object> get props => [songbook, adding, failed];
}

/// Now in the library: a song when [alone], a songbook otherwise.
final class ReceivedAdded extends ReceivedState {
  const new({required this.id, required this.alone});

  final int id;
  final bool alone;

  @override
  List<Object> get props => [id, alone];
}

final class ReceivedFailure extends ReceivedState {
  const new(this.error);

  final ImportError error;

  @override
  List<Object> get props => [error];
}
