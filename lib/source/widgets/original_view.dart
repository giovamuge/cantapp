import 'dart:async';
import 'dart:io';

import 'package:cantapp/common/common.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/source/cubit/source_cubit.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

/// Finds the original of a songbook for the widgets below.
class SourceScope extends StatelessWidget {
  const new({required this.songbookId, required this.child, super.key});

  final int songbookId;
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) {
      final cubit = SourceCubit(
        libraryRepository: context.read<LibraryRepository>(),
        songbookId: songbookId,
      );
      unawaited(cubit.load());
      return cubit;
    },
    child: child,
  );
}

/// The original of the [SourceScope] above, once found, opened at [page].
class SourceOriginal extends StatelessWidget {
  const new({required this.page, super.key});

  final int page;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SourceCubit>().state;
    return LoadSwitcher(
      isLoading: state is SourceInProgress,
      hasFailed: false,
      child: switch (state) {
        SourceSuccess(:final songbook, :final path) => _Original(
          songbook: songbook,
          path: path,
          page: page,
        ),
        _ => EmptyState(
          icon: CupertinoIcons.doc_text,
          title: context.l10n.sourceMissingTitle,
          message: context.l10n.sourceMissingMessage,
        ),
      },
    );
  }
}

class _Original extends StatelessWidget {
  const new({required this.songbook, required this.path, required this.page});

  final Songbook songbook;
  final String path;
  final int page;

  static const _maxSide = 3000;

  @override
  Widget build(BuildContext context) => songbook.kind == SourceKind.pdf
      ? PdfViewer.file(
          path,
          initialPageNumber: page.clamp(
            1,
            songbook.pageCount < 1 ? 1 : songbook.pageCount,
          ),
          params: PdfViewerParams(
            backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
          ),
        )
      : InteractiveViewer(
          maxScale: 6,
          child: Center(
            child: Image(
              // Sharp when enlarged, without a whole photo in memory: one of
              // 48 megapixels takes almost 200 MB.
              image: ResizeImage(
                FileImage(File(path)),
                width: _maxSide,
                height: _maxSide,
                policy: ResizeImagePolicy.fit,
              ),
            ),
          ),
        );
}
