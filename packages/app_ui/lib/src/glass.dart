import 'package:app_ui/src/motion.dart';
import 'package:app_ui/src/pressable.dart';
import 'package:app_ui/src/theme.dart';
import 'package:material_ui/material_ui.dart';

/// A floating capsule for controls: a light raised surface.
///
/// Painted by the app. The glass of the system is a view of its own for each
/// control, put together again with the list below at every frame: on an
/// iPhone 16 that made scrolling skip.
class GlassSurface extends StatelessWidget {
  const new({super.key, required this.child, this.tint});
  final Widget child;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final c = context.colors;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: tint ?? c.card.withValues(alpha: 0.94),
        shape: StadiumBorder(side: BorderSide(color: c.hairline, width: 0.5)),
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.4 : 0.10),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// A round floating button with an icon.
class GlassButton extends StatelessWidget {
  const new({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.prominent = false,
  });

  static const size = 46.0;

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;

  /// The screen's main action: filled with the brand orange.
  final bool prominent;

  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    onTap: onTap,
    scale: 0.9,
    child: SizedBox.square(
      dimension: size,
      child: GlassSurface(
        tint: prominent ? AppColors.brand : null,
        child: Center(
          child: SwapAnimation(
            child: Icon(
              icon,
              key: ValueKey(icon),
              size: 23,
              color: prominent ? AppColors.ink : color ?? context.colors.text,
            ),
          ),
        ),
      ),
    ),
  );
}

/// A floating button with a word, as high as a [GlassButton].
class GlassTextButton extends StatelessWidget {
  const new({super.key, required this.label, required this.onTap, this.icon});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: GlassSurface(
      child: SizedBox(
        height: GlassButton.size,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Center(
            widthFactor: 1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                if (icon != null) Icon(icon, size: 21),
                Flexible(
                  child: SwapAnimation(
                    child: Text(
                      label,
                      key: ValueKey(label),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
