import 'package:app_ui/app_ui.dart';
import 'package:cantapp/import/widgets/import_art.dart';
import 'package:cantapp/import/widgets/import_step_layout.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

/// How to get pages that can be read.
class ImportScanGuideStep extends StatelessWidget {
  const new({required this.onStart, super.key});

  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tips = [
      (CupertinoIcons.sun_max, l10n.importTipLight),
      (CupertinoIcons.book, l10n.importTipFlat),
      (CupertinoIcons.checkmark_alt, l10n.importTipFrame),
    ];
    return ImportStepLayout(
      footer: SizedBox(
        width: double.infinity,
        child: MainButton(label: l10n.importScanStart, onTap: onStart),
      ),
      children: [
        const ScanningPages(),
        const SizedBox(height: 16),
        ImportHeading(title: l10n.importScan),
        const SizedBox(height: 24),
        for (final (icon, text) in tips)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 24, color: context.colors.accent),
                const SizedBox(width: 16),
                Expanded(child: Text(text, style: AppText.body)),
              ],
            ),
          ),
      ],
    );
  }
}
