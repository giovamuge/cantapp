part of 'setlist_picker_cubit.dart';

enum SetlistPickerStatus { picking, added, failure }

final class SetlistPickerState extends Equatable {
  const new({
    this.status = SetlistPickerStatus.picking,
    this.setlists = const [],
  });

  final SetlistPickerStatus status;
  final List<Setlist> setlists;

  SetlistPickerState copyWith({
    SetlistPickerStatus? status,
    List<Setlist>? setlists,
  }) => SetlistPickerState(
    status: status ?? this.status,
    setlists: setlists ?? this.setlists,
  );

  @override
  List<Object> get props => [status, setlists];
}
