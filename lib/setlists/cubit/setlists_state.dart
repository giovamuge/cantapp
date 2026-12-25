part of 'setlists_cubit.dart';

enum SetlistsStatus { loading, success, failure }

final class SetlistsState extends Equatable {
  const new({
    this.status = SetlistsStatus.loading,
    this.setlists = const [],
    this.createdId,
  });

  final SetlistsStatus status;
  final List<Setlist> setlists;

  /// The setlist the user has just made here, to open it.
  final int? createdId;

  SetlistsState copyWith({
    SetlistsStatus? status,
    List<Setlist>? setlists,
    int? createdId,
  }) => SetlistsState(
    status: status ?? this.status,
    setlists: setlists ?? this.setlists,
    createdId: createdId ?? this.createdId,
  );

  @override
  List<Object?> get props => [status, setlists, createdId];
}
