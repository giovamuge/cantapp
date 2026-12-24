part of 'share_cubit.dart';

sealed class ShareState extends Equatable {
  const new();

  @override
  List<Object> get props => [];
}

final class ShareInitial extends ShareState {
  const new();
}

final class ShareInProgress extends ShareState {
  const new();
}

/// The file at [path] is ready to be handed over to the system.
final class ShareReady extends ShareState {
  const new({required this.name, required this.path});

  final String name;
  final String path;

  @override
  List<Object> get props => [name, path];
}

final class ShareFailure extends ShareState {
  const new();
}
