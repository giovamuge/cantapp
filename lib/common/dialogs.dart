import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Asks for a name; null when the user changes their mind.
Future<String?> promptText(
  BuildContext context, {
  required String title,
  String initial = '',
  String? confirm,
  String? hint,
}) => showCupertinoDialog<String>(
  context: context,
  builder: (_) =>
      _TextPrompt(title: title, initial: initial, confirm: confirm, hint: hint),
);

/// Owns what is typed until the dialog is off the screen: it is still painted
/// while it goes.
class _TextPrompt extends StatefulWidget {
  const new({
    required this.title,
    required this.initial,
    required this.confirm,
    required this.hint,
  });

  final String title;
  final String initial;
  final String? confirm;
  final String? hint;

  @override
  State<_TextPrompt> createState() => _TextPromptState();
}

class _TextPromptState extends State<_TextPrompt> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _text.text.trim();
    if (value.isNotEmpty) Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CupertinoAlertDialog(
      title: Text(widget.title),
      content: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: CupertinoTextField(
          controller: _text,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          placeholder: widget.hint,
          clearButtonMode: OverlayVisibilityMode.editing,
          cursorColor: c.accent,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          style: AppText.body.copyWith(color: c.text),
          placeholderStyle: AppText.body.copyWith(color: c.secondary),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(color: c.hairline),
          ),
          onSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        ValueListenableBuilder(
          valueListenable: _text,
          builder: (context, value, _) => CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: value.text.trim().isEmpty ? null : _submit,
            child: Text(widget.confirm ?? context.l10n.save),
          ),
        ),
      ],
    );
  }
}

/// Asks before something that cannot be undone.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  String? confirm,
}) async {
  final result = await showCupertinoDialog<bool>(
    context: context,
    builder: (context) => CupertinoAlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.l10n.cancel),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirm ?? context.l10n.delete),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Says something at the bottom of the page, in place of what was said before.
void showMessage(BuildContext context, String message) =>
    MessageHost.show(context, message);
