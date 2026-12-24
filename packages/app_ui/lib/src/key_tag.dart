import 'package:app_ui/src/theme.dart';
import 'package:material_ui/material_ui.dart';

/// A small label with a chord or a key.
class KeyTag extends StatelessWidget {
  const new(this.text, {super.key, this.size = 13, this.proposed = false});
  final String text;
  final double size;

  /// Only an outline: nobody has said yet that it is right.
  final bool proposed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: proposed ? null : context.colors.tag,
      shape: RoundedSuperellipseBorder(
        borderRadius: BorderRadius.circular(size * 0.6),
        side: proposed
            ? BorderSide(color: context.colors.accent, width: 1.5)
            : BorderSide.none,
      ),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: size * 0.5,
        vertical: size * 0.17,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: size,
          height: 1.25,
          fontWeight: FontWeight.w600,
          color: proposed ? context.colors.accent : context.colors.tagInk,
        ),
      ),
    ),
  );
}
