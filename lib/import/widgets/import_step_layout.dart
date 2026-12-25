import 'dart:math' as math;

import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Title, words and content of a step, on the whole screen: the content
/// scrolls under the floating buttons and to the bottom edge when the screen
/// is short or the text large.
class ImportStepLayout extends StatelessWidget {
  const new({super.key, required this.children, this.footer});
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final padding = EdgeInsets.fromLTRB(
      24,
      safe.top + pageBarHeight + 8,
      24,
      safe.bottom + 12,
    );
    return SingleChildScrollView(
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          // A step fills the screen. No LayoutBuilder: the animations inside
          // would lay out the whole step again at every frame.
          constraints: BoxConstraints(
            maxWidth: 480,
            minHeight: math.max(
              0,
              MediaQuery.sizeOf(context).height - padding.vertical,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(children: children),
              if (footer case final footer?)
                Padding(padding: const EdgeInsets.only(top: 20), child: footer),
            ],
          ),
        ),
      ),
    );
  }
}

/// What a step is about.
class ImportHeading extends StatelessWidget {
  const new({super.key, required this.title, this.message});
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: AppText.largeTitle.copyWith(fontSize: 30),
        ),
      ),
      if (message != null) ...[
        const SizedBox(height: 8),
        Text(
          message!,
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(color: context.colors.secondary),
        ),
      ],
    ],
  );
}
