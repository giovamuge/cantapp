import 'package:app_ui/src/motion.dart';
import 'package:app_ui/src/pressable.dart';
import 'package:app_ui/src/theme.dart';
import 'package:material_ui/material_ui.dart';

/// The action a screen is there for.
class MainButton extends StatelessWidget {
  const new({super.key, required this.label, required this.onTap, this.icon});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: 0.96,
    child: DecoratedBox(
      decoration: const ShapeDecoration(
        color: AppColors.brand,
        shape: StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        child: SwapAnimation(
          child: Row(
            key: ValueKey(label),
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              if (icon != null) Icon(icon, size: 20, color: AppColors.ink),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppText.headline.copyWith(color: AppColors.ink),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
