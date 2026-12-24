import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/source/cubit/source_cubit.dart';
import 'package:cantapp/source/widgets/original_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// The original imported file, rendered natively (PDFium for PDFs).
class SourcePage extends StatelessWidget {
  const new({required this.songbookId, this.page = 1, super.key});

  final int songbookId;

  /// The page to open at.
  final int page;

  @override
  Widget build(BuildContext context) => SourceScope(
    songbookId: songbookId,
    child: SourceView(page: page),
  );
}

class SourceView extends StatefulWidget {
  @visibleForTesting
  const new({this.page = 1, super.key});

  final int page;

  @override
  State<SourceView> createState() => _SourceViewState();
}

class _SourceViewState extends State<SourceView> {
  @override
  void initState() {
    super.initState();
    unawaited(WakelockPlus.enable());
  }

  @override
  void dispose() {
    unawaited(WakelockPlus.disable());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: pageBarHeight,
              child: PageBar(
                title: context.select<SourceCubit, String>(
                  (cubit) => switch (cubit.state) {
                    SourceSuccess(:final songbook) => songbook.title,
                    _ => '',
                  },
                ),
                collapsed: const AlwaysStoppedAnimation(true),
                showBack: true,
              ),
            ),
          ),
          Expanded(child: SourceOriginal(page: widget.page)),
        ],
      ),
    ),
  );
}
