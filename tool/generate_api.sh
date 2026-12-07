#!/usr/bin/env bash
# Regenerates packages/comelo_api from api/openapi.yaml of the Comelo-Shared copy
# pinned in pubspec.yaml. Requires Java 17+ and the Dart SDK. Works in Git Bash.
set -euo pipefail

GENERATOR_VERSION=7.28.0
GENERATOR_SHA256=5790e99b92fb0d3c423aebe524222fbb7b835e7088bafcc4f241f93f73845b00

cd "$(dirname "$0")/.."
APP_ROOT="$(pwd)"
TOOL_DIR=".dart_tool/openapi-generator"
JAR="$TOOL_DIR/openapi-generator-cli-$GENERATOR_VERSION.jar"
OUT="packages/comelo_api"
# Versions of the package's build dependencies, so that regenerating gives
# the same output on every machine.
LOCK="tool/comelo_api.pubspec.lock"

if [ ! -f .dart_tool/package_config.json ]; then
  flutter pub get
fi

# Root of the Comelo-Shared copy: the rootUri of the comelo_design entry.
ROOT_URI="$(awk '
  /"name": *"comelo_design"/ { found = 1 }
  found && /"rootUri"/ {
    sub(/^.*"rootUri": *"/, ""); sub(/".*$/, ""); print; exit
  }' .dart_tool/package_config.json)"
if [ -z "$ROOT_URI" ]; then
  echo "comelo_design not found in .dart_tool/package_config.json" >&2
  exit 1
fi
SHARED_ROOT="${ROOT_URI#file://}"
SHARED_ROOT="${SHARED_ROOT//%20/ }"
# file:///C:/... on Windows.
if [[ "$SHARED_ROOT" =~ ^/[A-Za-z]: ]]; then
  SHARED_ROOT="${SHARED_ROOT#/}"
fi
SPEC="${SHARED_ROOT%/}/api/openapi.yaml"
if [ ! -f "$SPEC" ]; then
  echo "Contract not found: $SPEC" >&2
  exit 1
fi

mkdir -p "$TOOL_DIR"
if [ ! -f "$JAR" ]; then
  curl -fsSL -o "$JAR.part" \
    "https://repo1.maven.org/maven2/org/openapitools/openapi-generator-cli/$GENERATOR_VERSION/openapi-generator-cli-$GENERATOR_VERSION.jar"
  mv "$JAR.part" "$JAR"
fi
ACTUAL_SHA256="$(sha256sum "$JAR" | cut -d' ' -f1)"
if [ "$ACTUAL_SHA256" != "$GENERATOR_SHA256" ]; then
  echo "Checksum mismatch for $JAR: $ACTUAL_SHA256" >&2
  rm -f "$JAR"
  exit 1
fi

rm -rf "$OUT"
java -jar "$JAR" generate \
  -c tool/openapi-generator.yaml \
  -i "$SPEC" \
  -o "$OUT" \
  --global-property apiTests=false,modelTests=false

if [ -f "$LOCK" ]; then
  cp "$LOCK" "$OUT/pubspec.lock"
fi
cd "$OUT"
dart pub get
dart run build_runner build
cd "$APP_ROOT"
cp "$OUT/pubspec.lock" "$LOCK"
