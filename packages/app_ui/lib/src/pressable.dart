import 'dart:async';

import 'package:app_ui/src/motion.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Tap feedback of the whole app: the element itself gives way under the
/// finger and springs back. No ripple, no fill.
///
/// Lists are made of these: until it is touched it has no animation, and then
/// it only paints.
class Pressable extends StatefulWidget {
  const new({
    super.key,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.holdTime = kLongPressTimeout,
    this.label,
    this.selected,
    this.scale = 0.95,
    this.haptic = true,
    this.dim = true,
    this.waitForPress = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// How long it is held for [onLongPress].
  final Duration holdTime;

  /// Read by screen readers instead of the child's own text.
  final String? label;
  final bool? selected;

  /// Size while pressed: close to 1 for wide rows, smaller for buttons.
  final double scale;
  final bool haptic;

  /// Whether the element also fades a little while pressed.
  final bool dim;

  /// Act only once the element has given way, for actions whose own
  /// animation starts from the pressed element.
  final bool waitForPress;

  /// Even the quickest tap is seen: the press lasts at least this long.
  static const pressTime = Duration(milliseconds: 120);

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  bool _down = false;
  bool _focused = false;

  /// 1 when pressed; made by the first touch.
  AnimationController? _give;

  Timer? _press;
  bool _released = false;
  bool _pending = false;

  @override
  void dispose() {
    _press?.cancel();
    _give?.dispose();
    super.dispose();
  }

  void _set(bool down) {
    if (_down == down) return;
    _down = down;
    if (_give == null) setState(() => _give = AnimationController(vsync: this));
    _give!.animateTo(
      down ? 1 : 0,
      duration: Motion.of(context, down ? Pressable.pressTime : Motion.medium),
      curve: Motion.enter,
    );
  }

  void _onFocus(bool focused) {
    final shown =
        focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    if (shown != _focused) setState(() => _focused = shown);
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent || !_activating.contains(event.logicalKey)) {
      return KeyEventResult.ignored;
    }
    _tap();
    return KeyEventResult.handled;
  }

  static final Set<LogicalKeyboardKey> _activating = {
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.select,
    LogicalKeyboardKey.gameButtonA,
  };

  void _start() {
    if (_pending) return;
    _released = false;
    _press?.cancel();
    _press = Timer(Motion.of(context, Pressable.pressTime), _pressed);
    _set(true);
  }

  void _pressed() {
    if (_released) _set(false);
    if (!_pending) return;
    _pending = false;
    widget.onTap?.call();
  }

  void _release() {
    _released = true;
    if (!(_press?.isActive ?? false)) _set(false);
  }

  void _cancel() {
    _press?.cancel();
    _set(false);
  }

  void _hold() {
    _cancel();
    unawaited(HapticFeedback.mediumImpact());
    widget.onLongPress!();
  }

  void _tap() {
    if (widget.haptic) unawaited(HapticFeedback.selectionClick());
    if (widget.waitForPress && (_press?.isActive ?? false)) {
      _pending = true;
    } else {
      widget.onTap!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.label,
      excludeSemantics: widget.label != null,
      onTap: enabled ? _tap : null,
      onLongPress: widget.onLongPress,
      child: Focus(
        canRequestFocus: enabled,
        includeSemantics: false,
        onFocusChange: _onFocus,
        onKeyEvent: enabled ? _onKey : null,
        child: RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          gestures: {
            if (enabled)
              TapGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                    TapGestureRecognizer.new,
                    (tap) => tap
                      ..onTapDown = ((_) => _start())
                      ..onTapUp = ((_) => _release())
                      ..onTapCancel = _cancel
                      ..onTap = _tap
                      ..gestureSettings = MediaQuery.maybeGestureSettingsOf(
                        context,
                      ),
                  ),
            if (widget.onLongPress != null)
              LongPressGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                    LongPressGestureRecognizer
                  >(
                    () => LongPressGestureRecognizer(duration: widget.holdTime),
                    (hold) => hold
                      ..onLongPress = _hold
                      ..gestureSettings = MediaQuery.maybeGestureSettingsOf(
                        context,
                      ),
                  ),
          },
          child: _GiveWay(
            give: _give,
            scale: widget.scale,
            fade: widget.dim ? 0.28 : 0,
            opacity: enabled ? 1 : 0.35,
            ring: _focused ? Theme.of(context).colorScheme.primary : null,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Paints its child smaller and lighter as [give] goes from 0 to 1. At rest
/// the child is painted as it is, with no layer.
class _GiveWay extends SingleChildRenderObjectWidget {
  const new({
    required this.give,
    required this.scale,
    required this.fade,
    required this.opacity,
    required this.ring,
    required super.child,
  });

  final Animation<double>? give;
  final double scale;
  final double fade;
  final double opacity;

  /// The color of the line around what has the focus of the keyboard.
  final Color? ring;

  @override
  _RenderGiveWay createRenderObject(BuildContext context) =>
      _RenderGiveWay(this);

  @override
  void updateRenderObject(BuildContext context, _RenderGiveWay renderObject) =>
      renderObject.look = this;
}

class _RenderGiveWay extends RenderProxyBox {
  new(this._look);

  _GiveWay get look => _look;
  _GiveWay _look;
  set look(_GiveWay look) {
    final old = _look;
    _look = look;
    if (attached && old.give != look.give) {
      old.give?.removeListener(_changed);
      look.give?.addListener(_changed);
    }
    if (old.give != look.give ||
        old.scale != look.scale ||
        old.fade != look.fade ||
        old.opacity != look.opacity ||
        old.ring != look.ring) {
      _changed();
    }
  }

  double get _give => _look.give?.value ?? 0;
  double get _scale => 1 - (1 - _look.scale) * _give;
  double get _opacity => _look.opacity * (1 - _look.fade * _give);

  /// Whether an opacity layer is there, as the parents were told.
  late bool _light = _opacity < 1;

  void _changed() {
    if (_light != _opacity < 1) {
      _light = !_light;
      markNeedsCompositingBitsUpdate();
    }
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => _light;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _look.give?.addListener(_changed);
  }

  @override
  void detach() {
    _look.give?.removeListener(_changed);
    super.detach();
  }

  Matrix4 get _transform => Matrix4.identity()
    ..translateByDouble(size.width / 2, size.height / 2, 0, 1)
    ..scaleByDouble(_scale, _scale, 1, 1)
    ..translateByDouble(-size.width / 2, -size.height / 2, 0, 1);

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (_scale != 1) transform.multiply(_transform);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale == 1) {
      _paintLight(context, offset);
    } else {
      context.pushTransform(needsCompositing, offset, _transform, _paintLight);
    }
  }

  void _paintLight(PaintingContext context, Offset offset) {
    if (_light) {
      context.pushOpacity(offset, (_opacity * 255).round(), _paintChild);
    } else {
      _paintChild(context, offset);
    }
  }

  void _paintChild(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    if (_look.ring case final ring?) {
      context.canvas.drawRRect(
        RRect.fromRectAndRadius(
          (offset & size).deflate(1),
          const Radius.circular(15),
        ),
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }
}
