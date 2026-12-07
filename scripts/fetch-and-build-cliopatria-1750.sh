#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CACHE_DIR="${1:-$ROOT/out/source-cache}"
OUTPUT_DIR="${2:-$ROOT/out/historical/1750}"
ARCHIVE="$CACHE_DIR/cliopatria-v0.2.2.geojson.zip"
URL="https://raw.githubusercontent.com/Seshat-Global-History-Databank/cliopatria/v0.2.2/cliopatria.geojson.zip"
EXPECTED_GIT_BLOB_SHA="9957104d328475236a292584349d7170aba016d4"

mkdir -p "$CACHE_DIR"
if [[ ! -s "$ARCHIVE" ]]; then
  curl --fail --location --retry 3 --retry-delay 2 "$URL" --output "$ARCHIVE"
fi

ACTUAL_GIT_BLOB_SHA="$(git hash-object "$ARCHIVE")"
if [[ "$ACTUAL_GIT_BLOB_SHA" != "$EXPECTED_GIT_BLOB_SHA" ]]; then
  echo "Cliopatria v0.2.2 archive integrity check failed." >&2
  echo "Expected Git blob SHA: $EXPECTED_GIT_BLOB_SHA" >&2
  echo "Actual Git blob SHA:   $ACTUAL_GIT_BLOB_SHA" >&2
  exit 1
fi

python3 "$ROOT/scripts/build-cliopatria-1750.py" --input "$ARCHIVE" --output-dir "$OUTPUT_DIR"
