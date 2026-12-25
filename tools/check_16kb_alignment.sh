#!/usr/bin/env bash
# Spike 0 Gate G5 / Release Gate RG-01:
# Verifies that EVERY 64-bit native .so library inside an Android APK/AAB
# has ELF PT_LOAD alignment >= 16 KB (0x4000), required by Google Play
# for Android 15+ (API 35+) starting February 1, 2027.

set -euo pipefail

APK_PATH="${1:-build/app/outputs/flutter-apk/app-release.apk}"
if [[ ! -f "$APK_PATH" ]]; then
  echo "ERROR: APK/AAB not found at: $APK_PATH" >&2
  exit 1
fi

READELF="${LLVM_READELF:-}"
if [[ -z "$READELF" ]]; then
  READELF="$(find "${ANDROID_HOME:-$HOME/Library/Android/sdk}/ndk" -name "llvm-readelf" 2>/dev/null | sort -r | head -n 1 || true)"
fi
if [[ -z "$READELF" || ! -x "$READELF" ]]; then
  echo "ERROR: llvm-readelf not found in ANDROID_HOME/ndk" >&2
  exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

unzip -q "$APK_PATH" "lib/*" -d "$TMP_DIR" 2>/dev/null || true

FAILED=0
CHECKED=0

while IFS= read -r -d '' SO_FILE; do
  REL="${SO_FILE#"$TMP_DIR/"}"
  # Only 64-bit ABIs (arm64-v8a, x86_64) are subject to 16 KB page-size mandate.
  if [[ "$REL" != *"arm64-v8a"* && "$REL" != *"x86_64"* ]]; then
    continue
  fi
  CHECKED=$((CHECKED + 1))
  BAD_LOADS="$("$READELF" -l "$SO_FILE" | awk '/LOAD/ { align = $NF; if (strtonum(align) < 16384) print $0 }' 2>/dev/null || \
    "$READELF" -l "$SO_FILE" | python3 -c "
import sys
for line in sys.stdin:
    if 'LOAD' in line:
        tok = line.strip().split()[-1]
        if int(tok, 16) < 16384:
            print(line.strip())
")"
  if [[ -n "$BAD_LOADS" ]]; then
    echo "FAIL [4KB/unaligned]: $REL"
    echo "$BAD_LOADS"
    FAILED=$((FAILED + 1))
  else
    echo "PASS [16KB aligned]:  $REL"
  fi
done < <(find "$TMP_DIR" -name "*.so" -print0)

echo "Checked $CHECKED 64-bit .so binaries in $APK_PATH (failed: $FAILED)"
if [[ "$FAILED" -gt 0 ]]; then
  exit 1
fi
