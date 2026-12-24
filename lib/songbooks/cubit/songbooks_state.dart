part of 'songbooks_cubit.dart';

enum SongbooksStatus { loading, success, failure }

final class SongbooksState extends Equatable {
  const new({this.status = SongbooksStatus.loading, this.songbooks = const []});

  final SongbooksStatus status;
  final List<Songbook> songbooks;

  SongbooksState copyWith({
    SongbooksStatus? status,
    List<Songbook>? songbooks,
  }) => SongbooksState(
    status: status ?? this.status,
    songbooks: songbooks ?? this.songbooks,
  );

  @override
  List<Object> get props => [status, songbooks];
}
