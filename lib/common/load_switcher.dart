import 'package:app_ui/app_ui.dart';
import 'package:cantapp/common/empty_state.dart';
import 'package:material_ui/material_ui.dart';

/// Shows that something is loading, that it failed or what it is, and
/// cross-fades when one turns into another, or when the content changes kind
/// (a list becoming an empty state).
class LoadSwitcher extends StatelessWidget {
  const new({
    required this.isLoading,
    required this.hasFailed,
    required this.child,
    super.key,
  });

  final bool isLoading;
  final bool hasFailed;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: Motion.of(context, Motion.medium),
    switchInCurve: Motion.enter,
    switchOutCurve: Motion.exit,
    child: isLoading
        ? const Center(key: ValueKey(#loading), child: Progress())
        : hasFailed
        ? const ErrorView(key: ValueKey(#failed))
        : KeyedSubtree(key: ValueKey(child.runtimeType), child: child),
  );
}

/// [LoadSwitcher] for pages made of slivers.
class LoadSliver extends StatelessWidget {
  const new({
    required this.isLoading,
    required this.hasFailed,
    required this.sliver,
    super.key,
  });

  final bool isLoading;
  final bool hasFailed;
  final Widget sliver;

  @override
  Widget build(BuildContext context) => isLoading || hasFailed
      ? SliverFillRemaining(
          hasScrollBody: false,
          child: hasFailed
              ? const ErrorView()
              : const Center(child: Progress()),
        )
      : sliver;
}
