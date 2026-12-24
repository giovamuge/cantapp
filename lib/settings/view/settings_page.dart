import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/settings/cubit/settings_cubit.dart';
import 'package:cantapp/settings/widgets/widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoIcons, CupertinoSlidingSegmentedControl;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:settings_repository/settings_repository.dart';

/// How songs look, and how to use the app while playing.
class SettingsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<SettingsCubit>();
    return LargeTitlePage(
      title: l10n.tabSettings,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.list(
            children: [
              CardGroup(
                children: [
                  _Choice(
                    label: l10n.settingsLook,
                    value: (settings) => settings.theme,
                    options: {
                      ThemePreference.light: l10n.settingsThemeLight,
                      ThemePreference.system: l10n.settingsThemeSystem,
                      ThemePreference.dark: l10n.settingsThemeDark,
                    },
                    onChanged: cubit.setTheme,
                  ),
                  const TextSizeSlider(),
                ],
              ),
              _SectionTitle(l10n.settingsChords),
              CardGroup(
                children: [
                  const _ShowChords(),
                  _Choice(
                    label: l10n.settingsNotation,
                    value: (settings) => settings.notation,
                    options: const {
                      Notation.italian: 'Do Re Mi',
                      Notation.english: 'C D E',
                    },
                    onChanged: cubit.setNotation,
                  ),
                ],
              ),
              _SectionTitle(l10n.settingsPlaying),
              CardGroup(
                children: [
                  _Tip(
                    icon: CupertinoIcons.hand_draw,
                    title: l10n.settingsStageTitle,
                    message: l10n.settingsStageMessage,
                  ),
                  _Tip(
                    icon: CupertinoIcons.keyboard,
                    title: l10n.settingsPedalTitle,
                    message: l10n.settingsPedalMessage,
                  ),
                ],
              ),
              _SectionTitle(l10n.settingsLegal),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  l10n.settingsLegalText,
                  style: AppText.caption.copyWith(
                    color: context.colors.secondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShowChords extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => SettingToggle(
    label: context.l10n.settingsShowChords,
    value: context.select<SettingsCubit, bool>(
      (cubit) => cubit.state.showChords,
    ),
    onChanged: (value) =>
        context.read<SettingsCubit>().setShowChords(showChords: value),
  );
}

/// One of a few options, all in sight.
class _Choice<T extends Object> extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T Function(Settings settings) value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final value = context.select<SettingsCubit, T>(
      (cubit) => this.value(cubit.state),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(label, style: AppText.body),
          CupertinoSlidingSegmentedControl<T>(
            groupValue: value,
            thumbColor: context.colors.tag,
            backgroundColor: context.colors.text.withValues(alpha: 0.06),
            onValueChanged: (value) {
              if (value == null) return;
              unawaited(HapticFeedback.selectionClick());
              onChanged(value);
            },
            children: {
              for (final MapEntry(:key, value: name) in options.entries)
                key: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.callout.copyWith(
                      fontWeight: FontWeight.w500,
                      color: key == value
                          ? context.colors.tagInk
                          : context.colors.text,
                    ),
                  ),
                ),
            },
          ),
        ],
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  const new({required this.icon, required this.title, required this.message});

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Icon(icon, size: 24, color: context.colors.accent),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(title, style: AppText.body),
              Text(
                message,
                style: AppText.callout.copyWith(
                  color: context.colors.secondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const new(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.l, Space.xxl, Space.l, Space.m),
    child: Semantics(header: true, child: Text(title, style: AppText.headline)),
  );
}
