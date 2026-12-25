import 'package:app_ui/app_ui.dart';
import 'package:cantapp/import/widgets/import_art.dart';
import 'package:cantapp/import/widgets/import_step_layout.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

/// Where the songbook comes from.
class ImportChooseStep extends StatelessWidget {
  const new({
    required this.canScan,
    required this.onScan,
    required this.onFiles,
    required this.onPhotos,
    required this.onWrite,
    super.key,
  });

  final bool canScan;
  final VoidCallback onScan;
  final VoidCallback onFiles;
  final VoidCallback onPhotos;
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ImportStepLayout(
      children: [
        const SheetsIntoNotebook(),
        const SizedBox(height: 20),
        ImportHeading(title: l10n.importTitle, message: l10n.importMessage),
        const SizedBox(height: 24),
        _Choice(
          icon: CupertinoIcons.doc_text_viewfinder,
          title: l10n.importScan,
          message: canScan
              ? l10n.importScanMessage
              : l10n.importScanUnavailable,
          onTap: canScan ? onScan : null,
        ),
        const SizedBox(height: 12),
        _Choice(
          icon: CupertinoIcons.folder,
          title: l10n.importFile,
          message: l10n.importFileMessage,
          onTap: onFiles,
        ),
        const SizedBox(height: 12),
        _Choice(
          icon: CupertinoIcons.photo_on_rectangle,
          title: l10n.importPhotos,
          message: l10n.importPhotosMessage,
          onTap: onPhotos,
        ),
        const SizedBox(height: 12),
        _Choice(
          icon: CupertinoIcons.square_pencil,
          title: l10n.importWrite,
          message: l10n.importWriteMessage,
          onTap: onWrite,
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.message,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      scale: 0.97,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.card,
          shape: const RoundedSuperellipseBorder(
            borderRadius: BorderRadius.all(Radius.circular(24)),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Row(
            children: [
              SizedBox(width: 38, child: Icon(icon, size: 28, color: c.accent)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.headline),
                    const SizedBox(height: 2),
                    Text(
                      message,
                      style: AppText.callout.copyWith(color: c.secondary),
                    ),
                  ],
                ),
              ),
              Icon(
                CupertinoIcons.chevron_forward,
                size: 18,
                color: c.secondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
