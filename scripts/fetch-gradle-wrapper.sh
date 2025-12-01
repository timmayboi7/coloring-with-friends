#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WRAPPER_JAR="$ROOT_DIR/gradle/wrapper/gradle-wrapper.jar"
PROPS_FILE="$ROOT_DIR/gradle/wrapper/gradle-wrapper.properties"

if [ -f "$WRAPPER_JAR" ]; then
  echo "Gradle wrapper JAR already exists at $WRAPPER_JAR"
  exit 0
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "curl is required to download the Gradle distribution." >&2
  exit 1
fi

if ! command -v unzip >/dev/null 2>&1; then
  echo "unzip is required to extract the Gradle wrapper JAR." >&2
  exit 1
fi

if [ ! -f "$PROPS_FILE" ]; then
  echo "Cannot find wrapper properties file at $PROPS_FILE" >&2
  exit 1
fi

DIST_URL=$(grep distributionUrl "$PROPS_FILE" | cut -d= -f2- | tr -d '\r')
if [ -z "$DIST_URL" ]; then
  echo "distributionUrl is not defined in $PROPS_FILE" >&2
  exit 1
fi

TMP_DIR=$(mktemp -d)
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

ZIP_PATH="$TMP_DIR/gradle-dist.zip"
DIST_NAME=$(basename "$DIST_URL" .zip) # e.g., gradle-7.6.3-bin
DIST_DIR=${DIST_NAME%-bin}

echo "Downloading Gradle distribution from $DIST_URL ..."
curl -L "$DIST_URL" -o "$ZIP_PATH"

echo "Extracting wrapper JAR into $WRAPPER_JAR ..."
unzip -p "$ZIP_PATH" "$DIST_DIR/lib/gradle-wrapper.jar" > "$WRAPPER_JAR"
chmod 644 "$WRAPPER_JAR"

echo "Gradle wrapper JAR downloaded successfully."
