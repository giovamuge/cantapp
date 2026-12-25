import 'package:equatable/equatable.dart';

/// What songs are for: a moment of the celebration, a time of the year.
class Category extends Equatable {
  const new({required this.id, required this.name, this.songCount = 0});

  final int id;
  final String name;
  final int songCount;

  @override
  List<Object> get props => [id, name, songCount];
}
