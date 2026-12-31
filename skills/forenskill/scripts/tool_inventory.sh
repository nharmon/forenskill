#!/usr/bin/env bash
# Report presence and version of every tool the forenskill phases rely on.
# Usage: bash scripts/tool_inventory.sh | tee -a notes/methodology.md
#
# Version flags are not uniform (Sleuth Kit and libewf use -V, ExifTool uses
# -ver, poppler uses -v, most GNU tools use --version), so each is tried in
# turn and the first output line that looks like a version is kept.

tool_version() {
  local t="$1" flag out
  for flag in --version -V -version -ver -v; do
    out=$(timeout 5 "$t" "$flag" </dev/null 2>&1 | grep -a -m1 -E '[0-9]+\.[0-9]+')
    [ -n "$out" ] && { printf '%s\n' "$out"; return; }
  done
  echo "present (version not detected — record manually)"
}

for t in mmls fsstat fls icat istat tsk_recover blkls blkstat ifind img_stat \
         ewfmount ewfinfo affuse xmount \
         exiftool file binwalk foremost scalpel photorec bulk_extractor \
         7z unzip zipinfo pdftotext pdfinfo xxd strings \
         regripper hivexml sqlite3 \
         log2timeline.py psort.py \
         john hashcat \
         md5sum sha1sum sha256sum; do
  printf '%-16s ' "$t"
  if command -v "$t" >/dev/null 2>&1; then tool_version "$t"; else echo "NOT FOUND"; fi
done

# Volatility goes by different command names depending on how it was
# installed, so report the first one found rather than one line per name.
vol_cmd=""
for t in vol vol3 vol.py; do
  if command -v "$t" >/dev/null 2>&1; then vol_cmd="$t"; break; fi
done
printf '%-16s ' volatility
if [ -n "$vol_cmd" ]; then
  printf '%s: ' "$vol_cmd"; tool_version "$vol_cmd"
else
  echo "NOT FOUND"
fi
