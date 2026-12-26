import 'dart:math' as math;

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/import/import.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

typedef _Tab = ({IconData icon, String label});

/// The tabs, and what floats over them.
class HomeShell extends StatelessWidget {
  const new({super.key, required this.shell});
  final StatefulNavigationShell shell;

  static const _settings = 3;

  void _go(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = <_Tab>[
      (icon: CupertinoIcons.music_note_2, label: l10n.tabSongs),
      (icon: CupertinoIcons.book_fill, label: l10n.tabSongbooks),
      (icon: CupertinoIcons.list_number, label: l10n.tabSetlists),
    ];
    final wide = MediaQuery.sizeOf(context).width >= 840;
    if (!wide) {
      return Scaffold(
        // Pages scroll under the floating bar; its height reaches them as
        // bottom padding.
        extendBody: true,
        body: shell,
        bottomNavigationBar: ValueListenableBuilder(
          valueListenable: BookOpening.progress,
          // Out of the way of a songbook that opens, back when it closes.
          builder: (_, open, bar) => FractionalTranslation(
            translation: Offset(
              0,
              const Interval(
                0.14,
                0.42,
                curve: Curves.easeInCubic,
              ).transform(open),
            ),
            child: bar,
          ),
          child: _FloatingBar(
            tabs: tabs,
            current: shell.currentIndex,
            settings: _settings,
            onSelect: _go,
          ),
        ),
      );
    }
    // Tablets and landscape: rail on the side, more room for the sheet.
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: _go,
            labelType: NavigationRailLabelType.all,
            destinations: [
              for (final t in tabs)
                NavigationRailDestination(
                  icon: Icon(t.icon),
                  label: Text(t.label),
                ),
              NavigationRailDestination(
                icon: const Icon(CupertinoIcons.gear_alt),
                label: Text(l10n.tabSettings),
              ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Column(
              children: [
                Expanded(child: shell),
                const ImportBanner(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The tabs in a capsule, settings in a round button beside it, and
/// running imports above.
class _FloatingBar extends StatelessWidget {
  const new({
    required this.tabs,
    required this.current,
    required this.settings,
    required this.onSelect,
  });

  static const _height = 62.0;

  final List<_Tab> tabs;
  final int current;
  final int settings;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final safe = MediaQuery.viewPaddingOf(context).bottom;
    // The iPhone's thin home line may sit under the bar, Android's keys not.
    final bottom = switch (Theme.of(context).platform) {
      _ when safe == 0 => 14.0,
      .iOS => safe - 8,
      _ => safe + 8,
    };
    return Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none, // The fade starts above the bar.
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: EdgeFade(height: _height + safe + 56, bottom: true),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ImportBanner(),
              SizedBox(
                height: _height,
                child: Row(
                  children: [
                    Expanded(
                      child: GlassSurface(
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Stack(
                            children: [
                              // One pill that moves to the tab.
                              AnimatedAlign(
                                alignment: Alignment(
                                  -1 +
                                      2 *
                                          math.min(current, tabs.length - 1) /
                                          (tabs.length - 1),
                                  0,
                                ),
                                duration: Motion.of(
                                  context,
                                  const Duration(milliseconds: 240),
                                ),
                                curve: Motion.enter,
                                child: AnimatedOpacity(
                                  opacity: current < tabs.length ? 1 : 0,
                                  duration: Motion.of(context, Motion.medium),
                                  child: FractionallySizedBox(
                                    widthFactor: 1 / tabs.length,
                                    heightFactor: 1,
                                    child: DecoratedBox(
                                      decoration: ShapeDecoration(
                                        color: c.text.withValues(alpha: 0.07),
                                        shape: const StadiumBorder(),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  for (final (i, t) in tabs.indexed)
                                    Expanded(
                                      child: _TabButton(
                                        tab: t,
                                        selected: i == current,
                                        onTap: () => onSelect(i),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Pressable(
                      label: context.l10n.tabSettings,
                      selected: current == settings,
                      scale: 0.9,
                      onTap: () => onSelect(settings),
                      child: SizedBox.square(
                        dimension: _height,
                        child: GlassSurface(
                          child: Center(
                            child: Icon(
                              CupertinoIcons.gear_alt,
                              size: 26,
                              color: current == settings ? c.accent : c.text,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  const new({required this.tab, required this.selected, required this.onTap});
  final _Tab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = selected ? c.accent : c.text;
    return Pressable(
      label: tab.label,
      selected: selected,
      onTap: onTap,
      child: SizedBox(
        height: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(tab.icon, size: 24, color: color),
            const SizedBox(height: 2),
            Text(
              tab.label,
              maxLines: 1,
              textScaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.3),
              style: TextStyle(
                fontSize: 11,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
