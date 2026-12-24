import 'dart:async';

import 'package:app_ui/src/motion.dart';
import 'package:app_ui/src/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Where the app says that something happened: a capsule at the bottom, above
/// every page, that goes away by itself or with a tap.
class MessageHost extends StatefulWidget {
  const new({super.key, required this.child});
  final Widget child;

  /// Says [message] in place of what was said before.
  static void show(BuildContext context, String message) =>
      context.findAncestorStateOfType<_MessageHostState>()?._show(message);

  @override
  State<MessageHost> createState() => _MessageHostState();
}

class _MessageHostState extends State<MessageHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shown = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    reverseDuration: const Duration(milliseconds: 180),
  );
  final ValueNotifier<String> _message = ValueNotifier('');
  Timer? _end;

  void _show(String message) {
    _end?.cancel();
    _message.value = message;
    if (MediaQuery.disableAnimationsOf(context)) {
      _shown.value = 1;
    } else {
      _shown.forward(from: 0);
    }
    // Longer messages stay longer.
    _end = Timer(Duration(milliseconds: 2400 + message.length * 30), _hide);
  }

  void _hide() {
    _end?.cancel();
    if (mounted) _shown.reverse();
  }

  @override
  void dispose() {
    _end?.cancel();
    _shown.dispose();
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    textDirection: Directionality.of(context),
    fit: StackFit.expand,
    children: [
      widget.child,
      AnimatedBuilder(
        animation: _shown,
        // Nothing is there until something is said.
        builder: (context, child) =>
            _shown.isDismissed ? const SizedBox.shrink() : child!,
        child: _Message(message: _message, shown: _shown, onTap: _hide),
      ),
    ],
  );
}

class _Message extends StatelessWidget {
  const new({required this.message, required this.shown, required this.onTap});
  final ValueNotifier<String> message;
  final Animation<double> shown;
  final VoidCallback onTap;

  /// Above the tab bar.
  static const _bottom = 92.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final curve = CurvedAnimation(
      parent: shown,
      curve: Motion.enter,
      reverseCurve: Motion.exit,
    );
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        insets > 0
            ? insets + 16
            : MediaQuery.viewPaddingOf(context).bottom + _bottom,
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: FadeTransition(
          opacity: curve,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.4),
              end: Offset.zero,
            ).animate(curve),
            child: GestureDetector(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    // Ink on paper, and the other way round in the dark.
                    color: c.text,
                    shape: const RoundedSuperellipseBorder(
                      borderRadius: BorderRadius.all(Radius.circular(22)),
                    ),
                    shadows: const [
                      BoxShadow(
                        color: Color(0x26000000),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Semantics(
                      liveRegion: true,
                      child: ValueListenableBuilder(
                        valueListenable: message,
                        builder: (context, text, _) => Text(
                          text,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium!
                              .merge(AppText.callout)
                              .copyWith(
                                color: c.page,
                                decoration: TextDecoration.none,
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
