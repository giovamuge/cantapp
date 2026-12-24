import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/share/cubit/share_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Opens the system's share sheet when a file is ready, whatever the page.
class ShareListener extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  Future<void> _open(BuildContext context, ShareReady share) async {
    final box = context.findRenderObject();
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(share.path, mimeType: 'application/octet-stream')],
        subject: share.name,
        text: context.l10n.shareMessage(share.name),
        // Where the sheet comes from on an iPad.
        sharePositionOrigin: box is RenderBox
            ? box.localToGlobal(Offset.zero) & box.size
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocListener<ShareCubit, ShareState>(
    listener: (context, state) {
      switch (state) {
        case ShareReady():
          unawaited(_open(context, state));
        case ShareFailure():
          MessageHost.show(context, context.l10n.shareFailed);
        case ShareInitial() || ShareInProgress():
          break;
      }
    },
    child: child,
  );
}
