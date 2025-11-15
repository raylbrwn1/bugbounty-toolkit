#!/bin/bash

# ============================
# Site Recon: Subdomains + Live Probing + JS Download
# ============================

source "$(dirname "$0")/bugbounty_functions.sh"

log "Starting Amass subdomain enumeration for $DOMAIN..."
amass enum -passive -d "$DOMAIN" -o "$OUT_DIR/amass_all.txt"
save_output "Subdomain enumeration" "$OUT_DIR/amass_all.txt"

# Clean ANSI color characters (if any exist) and extract clean domains
log "Extracting clean domains from Amass output..."
sed -r "s/\x1B\[[0-9;]*[mK]//g" "$OUT_DIR/amass_all.txt" | grep -oE '[a-zA-Z0-9.-]+\.[a-z]{2,}' | sort -u > "$OUT_DIR/amass_cleaned.txt"

log "Filtering only in-scope domains..."
> "$OUT_DIR/scoped.txt"
for domain in "${SCOPED_DOMAINS[@]}"; do
  cat "$OUT_DIR/amass_cleaned.txt" >> "$OUT_DIR/scoped.txt"
done
sort -u "$OUT_DIR/scoped.txt" -o "$OUT_DIR/scoped.txt"
save_output "Scoped domains" "$OUT_DIR/scoped.txt"

log "Probing live in-scope domains using httpx..."
httpx -l "$OUT_DIR/scoped.txt" -silent -status-code -title -o "$OUT_DIR/live_scoped.txt"
save_output "Live scoped domains" "$OUT_DIR/live_scoped.txt"

log "Scraping JavaScript from live scoped domains..."
mkdir -p "$OUT_DIR/js"
while read -r line; do
  domain=$(echo "$line" | cut -d ' ' -f1 | sed 's|https\?://||;s|/||g')
  folder_name=$(echo "$domain" | tr '.' '_')
  mkdir -p "$OUT_DIR/js/$folder_name"
  wget -r -l2 -np -nd -A "*.js" -P "$OUT_DIR/js/$folder_name" "https://$domain" 2>/dev/null
done < "$OUT_DIR/live_scoped.txt"

log "Recon complete. Results stored in $OUT_DIR"

# === FFUF Directory Fuzzing ===
FFUF_WORDLIST="$HOME/tools/SecLists/Discovery/Web-Content/common.txt"
FFUF_OUT="$OUT_DIR/ffuf"
mkdir -p "$FFUF_OUT"

log "Running FFUF scans on live scoped domains..."
while read -r line; do
  url=$(echo "$line" | cut -d ' ' -f1)
  fname=$(echo "$url" | sed 's|https\?://||;s|/||g' | tr '.' '_')
  ffuf -u "$url/FUZZ" -w "$FFUF_WORDLIST" -mc 200,301,302,403 -o "$FFUF_OUT/$fname.json"
done < "$OUT_DIR/live_scoped.txt"

save_output "FFUF scan results" "$FFUF_OUT"
