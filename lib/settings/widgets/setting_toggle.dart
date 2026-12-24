import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSwitch;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Something to turn on or off, in a card.
class SettingToggle extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      children: [
        Expanded(child: Text(label, style: AppText.body)),
        CupertinoSwitch(
          value: value,
          activeTrackColor: AppColors.brand,
          onChanged: (value) {
            unawaited(HapticFeedback.selectionClick());
            onChanged(value);
          },
        ),
      ],
    ),
  );
}
