import 'dart:convert';
import 'dart:io';

import 'package:cantapp/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Set<String> words(Locale locale) {
    final file = File('lib/l10n/arb/app_${locale.languageCode}.arb');
    final strings = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    return {
      for (final MapEntry(:key, :value) in strings.entries)
        if (!key.startsWith('@') && (value as String).isNotEmpty) key,
    };
  }

  // A missing one would be shown in Italian, and nobody would notice.
  test('every language has all the words', () {
    final italian = words(const Locale('it'));
    for (final locale in AppLocalizations.supportedLocales) {
      expect(words(locale), italian, reason: '$locale');
    }
  });

  test('whoever speaks another language reads English', () {
    expect(
      basicLocaleListResolution([
        const Locale('ja'),
      ], AppLocalizations.supportedLocales),
      const Locale('en'),
    );
  });
}
