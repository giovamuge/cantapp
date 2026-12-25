part of 'setlist_cubit.dart';

enum SetlistStatus { loading, success, deleted, failure }

final class SetlistState extends Equatable {
  const new({
    this.status = SetlistStatus.loading,
    this.setlist,
    this.items = const [],
  });

  final SetlistStatus status;
  final Setlist? setlist;
  final List<SetlistItem> items;

  /// Where to go on from; null when the setlist is not under way.
  int? get place {
    if (!items.any((item) => item.played)) return null;
    final index = items.indexWhere((item) => !item.played);
    return index < 0 ? null : index;
  }

  SetlistState copyWith({
    SetlistStatus? status,
    Setlist? setlist,
    List<SetlistItem>? items,
  }) => SetlistState(
    status: status ?? this.status,
    setlist: setlist ?? this.setlist,
    items: items ?? this.items,
  );

  @override
  List<Object?> get props => [status, setlist, items];
}
