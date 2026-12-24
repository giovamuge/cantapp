import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/settings/cubit/settings_cubit.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSlider;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:settings_repository/settings_repository.dart';

/// The size of the lyrics, from a small letter to a large one.
class TextSizeSlider extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text('A', style: AppText.caption.copyWith(fontWeight: FontWeight.w600)),
      Expanded(
        child: Semantics(
          label: context.l10n.sheetTextSize,
          child: SizedBox(
            width: double.infinity,
            child: CupertinoSlider(
              value: context.select<SettingsCubit, double>(
                (cubit) => cubit.state.fontScale,
              ),
              min: Settings.minFontScale,
              max: Settings.maxFontScale,
              activeColor: AppColors.brand,
              onChanged: context.read<SettingsCubit>().setFontScale,
            ),
          ),
        ),
      ),
      const Text(
        'A',
        style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
      ),
    ],
  );
}
