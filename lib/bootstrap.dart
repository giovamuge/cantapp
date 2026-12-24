import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';

/// Tells the console about the errors that blocs meet.
class AppBlocObserver extends BlocObserver {
  const new();

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    log('onError(${bloc.runtimeType})', error: error, stackTrace: stackTrace);
    super.onError(bloc, error, stackTrace);
  }
}

/// Starts the app that [builder] puts together.
Future<void> bootstrap(FutureOr<Widget> Function() builder) async {
  Bloc.observer = const AppBlocObserver();
  final app = await builder();
  // Photos are the only images: a few pages are enough.
  PaintingBinding.instance.imageCache.maximumSizeBytes = 32 << 20;
  runApp(app);
}
