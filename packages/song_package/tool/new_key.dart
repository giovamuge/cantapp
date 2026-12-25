import 'dart:io';
import 'dart:math';

/// Writes the key of the `.cantapp` files, which is not tracked, unless there
/// is one already: files made with a key open only with that key.
///
/// Run from the package: `dart run tool/new_key.dart`.
void main() {
  final file = File('lib/src/package_key.dart');
  if (file.existsSync()) {
    stdout.writeln('${file.path} is already there: nothing changed.');
    return;
  }
  final random = Random.secure();
  final lines = [
    for (var i = 0; i < 32; i++) '  0x${_hex(random.nextInt(256))},',
  ];
  file.writeAsStringSync(
    '/// 256-bit key of the `.cantapp` files. Never commit it.\n'
    'const packageKey = [\n${lines.join('\n')}\n];\n',
  );
  stdout.writeln('${file.path} written: keep a copy in a safe place.');
}

String _hex(int byte) => byte.toRadixString(16).padLeft(2, '0');
