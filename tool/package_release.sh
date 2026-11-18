#!/usr/bin/env bash
# Build a hand-in release: signed APK, Linux bundle tarball, server tree, docs.
# Usage: tool/package_release.sh https://forum.example.sch.id
set -euo pipefail

API_URL="${1:-}"
if ! [[ "$API_URL" =~ ^https://[^[:space:]]+$ ]]; then
  echo "usage: tool/package_release.sh https://your.domain" >&2
  echo "The API URL is required and must use https:// — release builds block cleartext HTTP." >&2
  exit 1
fi
API_URL="${API_URL%/}"

cd "$(dirname "$0")/.."

FLUTTER="${FLUTTER:-flutter}"
if ! command -v "$FLUTTER" >/dev/null 2>&1; then
  echo "flutter not found. Set FLUTTER=/path/to/flutter and retry." >&2
  exit 1
fi

if [[ ! -f android/key.properties ]]; then
  echo "android/key.properties is missing: the APK would be signed with the debug key." >&2
  echo "See README → Release builds before packaging." >&2
  exit 1
fi

VERSION="$(awk '/^version:/{print $2}' pubspec.yaml | cut -d+ -f1)"
NAME="kebab-$VERSION"
DIST="dist/$NAME"

if [[ -e "$DIST" ]]; then
  echo "$DIST already exists; preserve it and bump the version before packaging." >&2
  exit 1
fi
mkdir -p "$DIST/android" "$DIST/linux"

echo "==> Android release ($API_URL)"
"$FLUTTER" build apk --release \
  --dart-define=API_BASE_URL="$API_URL" \
  --obfuscate --split-debug-info=build/symbols/android
cp build/app/outputs/flutter-apk/app-release.apk "$DIST/android/kebab-$VERSION.apk"
cp -r build/symbols/android "$DIST/android/symbols"

echo "==> Linux release"
"$FLUTTER" build linux --release \
  --dart-define=API_BASE_URL="$API_URL" \
  --obfuscate --split-debug-info=build/symbols/linux

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
cp -a build/linux/x64/release/bundle/. "$STAGE/"
cp packaging/linux/install.sh "$STAGE/install.sh"
cp linux/assets/kebab.png "$STAGE/kebab.png"
chmod +x "$STAGE/install.sh" "$STAGE/common_ground"
tar -czf "$DIST/linux/kebab-$VERSION-linux-x64.tar.gz" -C "$STAGE" .
cp -r build/symbols/linux "$DIST/linux/symbols"

echo "==> Server and docs"
mkdir -p "$DIST/server"
cp server/bootstrap.php server/config.example.php server/schema.sql "$DIST/server/"
cp -r server/public server/bin server/migrations "$DIST/server/"
cp DEPLOY.md README.md "$DIST/"

(
  cd "$DIST"
  find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS
)

echo
echo "Release $VERSION packaged in $DIST"
du -h "$DIST/android/kebab-$VERSION.apk" "$DIST/linux/kebab-$VERSION-linux-x64.tar.gz"
echo "APK API URL: $API_URL"
