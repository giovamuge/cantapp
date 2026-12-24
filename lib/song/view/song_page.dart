import 'package:app_ui/app_ui.dart';
import 'package:cantapp/song/cubit/song_cubit.dart';
import 'package:cantapp/song/cubit/voice_follow_cubit.dart';
import 'package:cantapp/song/view/performance_screen.dart';
import 'package:cantapp/song/widgets/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voice_repository/voice_repository.dart';

/// A song, to read and to play.
class SongPage extends StatelessWidget {
  const new({required this.songId, super.key});

  final int songId;

  @override
  Widget build(BuildContext context) =>
      SongScope(songId: songId, child: const SongView());
}

/// Gives [child] a song and the voice that sings it.
class SongScope extends StatelessWidget {
  const new({required this.songId, required this.child, super.key});

  final int songId;
  final Widget child;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) => SongCubit(
          libraryRepository: context.read<LibraryRepository>(),
          songId: songId,
        ),
      ),
      BlocProvider(
        create: (context) =>
            VoiceFollowCubit(voiceRepository: context.read<VoiceRepository>()),
      ),
    ],
    child: child,
  );
}

class SongView extends StatefulWidget {
  @visibleForTesting
  const new({super.key});

  @override
  State<SongView> createState() => _SongViewState();
}

class _SongViewState extends State<SongView> with PerformanceScreen {
  @override
  Widget build(BuildContext context) => performanceLayout(
    bar: const SongBar(),
    body: SongSheet(
      controlsVisible: chromeVisible && PageSettled.of(context),
      onTap: toggleChrome,
    ),
  );
}
