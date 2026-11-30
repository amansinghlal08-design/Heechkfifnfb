#!/usr/bin/env bash
# ============================================================================
# NexChecker v4.0.0 builder — turns the NexChecker-fixed (v3) zip into the
# fully-advanced v4 source tree in one command.
#
#   bash apply-upgrade.sh            → produces ./NexChecker (v4.0.0, 27 platforms)
#   bash apply-upgrade.sh /tmp/v4    → produces /tmp/v4
#
# What it does:
#   1. unzips NexChecker-fixed (the v3.5 base project),
#   2. decodes + decompresses upgrade-v4.patch.gz.b64,
#   3. applies the patch (44 files: 14 new services, rate limiting, caching,
#      CSV export, 27 SVG logos, tests),
#   4. drops the eight old binary PNG logos (superseded by the SVG set),
#   5. optionally runs the test suite (RUN_TESTS=0 to skip; needs deps).
#
# Requires: unzip, patch, base64, gzip, python3 (for the optional test run).
# ============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${1:-NexChecker}"
ZIP="${NEXCHECKER_ZIP:-$SCRIPT_DIR/NexChecker-fixed}"
B64_PATCH="${B64_PATCH:-$SCRIPT_DIR/upgrade-v4.patch.gz.b64}"
RUN_TESTS="${RUN_TESTS:-1}"

for tool in unzip patch base64 gunzip; do
  command -v "$tool" >/dev/null 2>&1 || {
    echo "✖ '$tool' is required but not installed." >&2
    exit 1
  }
done
[ -f "$ZIP" ] || { echo "✖ Base project zip not found: $ZIP" >&2; exit 1; }
[ -f "$B64_PATCH" ] || { echo "✖ Patch file not found: $B64_PATCH" >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "→ Unpacking $ZIP …"
unzip -q "$ZIP" -d "$TMP"

echo "→ Applying the v4.0.0 upgrade patch …"
base64 -d "$B64_PATCH" | gunzip > "$TMP/upgrade-v4.patch"
( cd "$TMP/NexChecker" && patch -s -p2 < "$TMP/upgrade-v4.patch" )
rm -f "$TMP/NexChecker/web/src/logos/"*.png   # superseded by the 27 SVG logos

rm -rf "$DEST"
mv "$TMP/NexChecker" "$DEST"
echo "✔ NexChecker v4.0.0 ready in '$DEST' (27 platforms, rate limiting, caching, CSV export)."

if [ "$RUN_TESTS" = "1" ]; then
  if python3 -c "import fastapi, pytest" >/dev/null 2>&1; then
    echo "→ Running the test suite …"
    ( cd "$DEST" && python3 -m pytest tests -q ) || echo "⚠ Tests failed — install requirements.txt first." >&2
  else
    echo "ℹ Skipped tests (fastapi/pytest not installed)."
    echo "  pip install -r $DEST/requirements.txt && python3 -m pytest $DEST/tests -q"
  fi
fi

echo
echo "Next steps:"
echo "  cd $DEST"
echo "  cp .env.example .env   # add BOT_TOKEN / NEXNUM_API_KEY"
echo "  python -m uvicorn api.main:app --host 0.0.0.0 --port 8000"
