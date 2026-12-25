import 'package:app_ui/src/glass.dart';
import 'package:app_ui/src/motion.dart';
import 'package:app_ui/src/pressable.dart';
import 'package:app_ui/src/theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

const _inset = 44.0;

/// The shape of a search field; without a [hint] the text goes over it.
class _Capsule extends StatelessWidget {
  const new({this.hint});
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: ShapeDecoration(color: c.card, shape: const StadiumBorder()),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: GlassButton.size),
        child: Row(
          children: [
            SizedBox(
              width: _inset,
              child: Icon(CupertinoIcons.search, size: 20, color: c.secondary),
            ),
            if (hint case final hint?)
              Expanded(
                child: Text(
                  hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body.copyWith(color: c.secondary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The capsule in flight from the page to the search and back. The text field
/// stays out of it: it keeps the keyboard while the capsule moves.
class _FlyingCapsule extends StatelessWidget {
  const new({required this.hint, this.showHint = true});
  final String hint;
  final bool showHint;

  @override
  Widget build(BuildContext context) => Hero(
    tag: _FlyingCapsule,
    createRectTween: (begin, end) => RectTween(begin: begin, end: end),
    flightShuttleBuilder: (_, _, _, _, _) => Material(
      type: MaterialType.transparency,
      child: _Capsule(hint: hint),
    ),
    child: _Capsule(hint: showHint ? hint : null),
  );
}

/// Looks like a search field and opens the search, where the field flies to.
class SearchButton extends StatelessWidget {
  const new({super.key, required this.hint, required this.onTap});
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    label: hint,
    scale: 0.98,
    onTap: onTap,
    child: _FlyingCapsule(hint: hint),
  );
}

/// A field to search what is below it.
class AppSearchField extends StatefulWidget {
  const new({
    super.key,
    required this.hint,
    required this.clearLabel,
    required this.onChanged,
    this.autofocus = false,
    this.flies = false,
  });

  final String hint;
  final String clearLabel;
  final ValueChanged<String> onChanged;
  final bool autofocus;

  /// Whether it comes from a [SearchButton].
  final bool flies;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _clear() {
    _query.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget field = TextField(
      controller: _query,
      autofocus: widget.autofocus,
      autocorrect: false,
      textInputAction: TextInputAction.search,
      onChanged: widget.onChanged,
      style: AppText.body,
      decoration: InputDecoration(
        border: InputBorder.none,
        isCollapsed: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        hintText: widget.hint,
        hintMaxLines: 1,
        hintStyle: AppText.body.copyWith(color: c.secondary),
      ),
    );
    final arriving = widget.flies ? ModalRoute.of(context)?.animation : null;
    if (arriving != null) {
      // Its text takes the place of the one that lands.
      field = FadeTransition(
        opacity: arriving.drive(CurveTween(curve: const Interval(0.85, 1))),
        child: field,
      );
    }
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: widget.flies
              ? _FlyingCapsule(hint: widget.hint, showHint: false)
              : const _Capsule(),
        ),
        Row(
          children: [
            const SizedBox(width: _inset),
            Expanded(child: field),
            SizedBox.square(
              dimension: GlassButton.size,
              child: ValueListenableBuilder(
                valueListenable: _query,
                builder: (context, value, _) => SwapAnimation(
                  child: value.text.isEmpty
                      ? const SizedBox()
                      : Pressable(
                          key: const ValueKey(#clear),
                          label: widget.clearLabel,
                          scale: 0.85,
                          onTap: _clear,
                          child: Center(
                            child: Icon(
                              CupertinoIcons.xmark_circle_fill,
                              size: 18,
                              color: c.secondary,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A page that comes into view in place, while something flies between it and
/// the one below.
class FadePage<T> extends Page<T> {
  const new({super.key, required this.child});
  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _FadeRoute(
    page: this,
    duration: Motion.of(context, const Duration(milliseconds: 340)),
  );
}

class _FadeRoute<T> extends PageRoute<T> {
  new({required FadePage<T> page, required this.duration})
    : super(settings: page);

  final Duration duration;

  @override
  Duration get transitionDuration => duration;
  @override
  Color? get barrierColor => null;
  @override
  String? get barrierLabel => null;
  @override
  bool get maintainState => true;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => (settings as FadePage<T>).child;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(
    opacity: animation.drive(CurveTween(curve: Motion.enter)),
    child: child,
  );
}
