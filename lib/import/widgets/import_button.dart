import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the import, from screens that have nothing to show yet.
class ImportButton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => MainButton(
    label: context.l10n.songbooksAdd,
    onTap: () => context.push('/import'),
  );
}
