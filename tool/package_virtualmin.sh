#!/usr/bin/env bash
# Prepare an upload archive without credentials or existing site files.
set -euo pipefail
cd "$(dirname "$0")/.."
output="${1:-dist/kebab-virtualmin-upload.zip}"
if [[ -e "$output" ]]; then
  echo "Refusing to overwrite existing archive: $output" >&2
  exit 1
fi
mkdir -p "$(dirname "$output")"
output="$(cd "$(dirname "$output")" && pwd)/$(basename "$output")"
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/public_html" "$stage/bin"
cp server/bootstrap.php server/config.example.php server/schema.sql "$stage/"
cp server/bin/promote.php "$stage/bin/"
cp server/public/index.php server/public/.htaccess "$stage/public_html/"
(cd "$stage" && zip -q -r "$output" bootstrap.php config.example.php schema.sql bin public_html)
echo "Created $output (no database credentials included)."
