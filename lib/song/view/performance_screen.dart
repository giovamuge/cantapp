import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the screen on and toggles immersive mode for performance screens.
mixin PerformanceScreen<T extends StatefulWidget> on State<T> {
  bool chromeVisible = true;

  @override
  void initState() {
    super.initState();
    unawaited(WakelockPlus.enable());
  }

  @override
  void dispose() {
    unawaited(WakelockPlus.disable());
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  void toggleChrome() {
    setState(() => chromeVisible = !chromeVisible);
    unawaited(
      SystemChrome.setEnabledSystemUIMode(
        chromeVisible ? SystemUiMode.edgeToEdge : SystemUiMode.immersiveSticky,
      ),
    );
  }

  /// The bar floats above the sheet and slides away with the controls. The
  /// sheet keeps its place, so the text does not jump.
  Widget performanceLayout({required Widget bar, required Widget body}) {
    final top = MediaQuery.paddingOf(context).top;
    final duration = Motion.of(context, Motion.medium);
    final curve = chromeVisible ? Motion.enter : Motion.exit;
    return Scaffold(
      body: Stack(
        children: [
          body,
          if (BookSheet.of(context)) const Positioned.fill(child: BookFold()),
          IgnorePointer(
            ignoring: !chromeVisible,
            child: ExcludeSemantics(
              excluding: !chromeVisible,
              child: AnimatedSlide(
                offset: chromeVisible ? Offset.zero : const Offset(0, -1),
                duration: duration,
                curve: curve,
                child: SizedBox(
                  height: top + pageBarHeight + 10,
                  child: Stack(
                    children: [
                      EdgeFade(height: top + pageBarHeight + 10),
                      Positioned(
                        left: 16,
                        right: 16,
                        top: top,
                        height: pageBarHeight,
                        child: ArrivingControls(fromTop: true, child: bar),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
