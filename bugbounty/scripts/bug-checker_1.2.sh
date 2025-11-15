#!/bin/bash

# ============================
# Bug Checker: JS + APK Secrets
# ============================

source "$(dirname "$0")/bugbounty_functions.sh"

# === LinkFinder (JS Analysis) ===
mkdir -p "$OUT_DIR/results"
LINKFINDER="$HOME/bugbounty/tools/LinkFinder/linkfinder.py"

log "Running LinkFinder on downloaded JavaScript..."
for jsfile in $(find "$OUT_DIR/js" -type f -name "*.js"); do
  python3 "$LINKFINDER" -i "$jsfile" -o cli >> "$OUT_DIR/results/js_links.txt"
done
save_output "JS LinkFinder output" "$OUT_DIR/results/js_links.txt"

# === APK Analysis ===
APK_URL="https://apkcombo.com/syfe/com.syfe/download/apk"
APK_NAME="Syfe.apk"
APK_OUT="$OUT_DIR/apk"
mkdir -p "$APK_OUT"

log "Downloading APK..."
wget -O "$APK_OUT/$APK_NAME" "$APK_URL"

log "Decompiling APK with JADX..."
jadx -d "$APK_OUT/jadx_output" "$APK_OUT/$APK_NAME"

log "Extracting secrets and URLs from APK..."
grep -Eorh "https?://[a-zA-Z0-9./?=_-]*" "$APK_OUT/jadx_output" | sort -u > "$OUT_DIR/results/apk_urls.txt"
grep -Eorih "api[_-]?key|token|auth|secret" "$APK_OUT/jadx_output" | sort -u > "$OUT_DIR/results/apk_secrets.txt"

save_output "APK URLs" "$OUT_DIR/results/apk_urls.txt"
save_output "APK secrets" "$OUT_DIR/results/apk_secrets.txt"

# === Burp Prep ===
cut -d ' ' -f1 "$OUT_DIR/live_scoped.txt" > "$OUT_DIR/results/burp_scope.txt"
save_output "Burp Suite targets" "$OUT_DIR/results/burp_scope.txt"

log "Bug check complete. Review results in $OUT_DIR/results"
