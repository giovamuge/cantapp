#!/usr/bin/env bash
# Everything a pull request must pass: formatting, analysis, every test.
set -euo pipefail
cd "$(dirname "$0")/.."

# Not in git: made once, kept if it is already there.
(cd packages/song_package && dart run tool/new_key.dart)

flutter pub get
for package in packages/*/; do (cd "$package" && flutter pub get >/dev/null); done

dart format --output none --set-exit-if-changed lib test packages
flutter analyze

flutter test
for package in packages/*/; do
  [ -d "$package/test" ] || continue
  echo "== $package"
  if grep -q 'sdk: flutter' "$package/pubspec.yaml"; then
    (cd "$package" && flutter test)
  else
    (cd "$package" && dart test)
  fi
done
