import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:import_repository/import_repository.dart';

/// Tells when a file is opened with the app, whatever the page.
class ReceivedListener extends StatefulWidget {
  const new({required this.onReceived, required this.child, super.key});

  final ValueChanged<ImportSource> onReceived;
  final Widget child;

  @override
  State<ReceivedListener> createState() => _ReceivedListenerState();
}

class _ReceivedListenerState extends State<ReceivedListener> {
  late final StreamSubscription<ImportSource> _received;

  @override
  void initState() {
    super.initState();
    _received = context.read<ImportRepository>().received.listen(
      (source) => widget.onReceived(source),
    );
  }

  @override
  void dispose() {
    unawaited(_received.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
