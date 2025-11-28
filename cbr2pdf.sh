#!/usr/bin/env bash
# Convert a single CBR/CBZ archive into a PDF.
# Adds: metadata extraction, progress bar, clean logging.

set -euo pipefail

INPUT="$1"
if [ ! -f "$INPUT" ]; then
    echo "❌ File not found: $INPUT"
    exit 1
fi

EXT="${INPUT##*.}"
BASENAME="$(basename "$INPUT" ."$EXT")"
OUTPUT_PDF="${BASENAME}.pdf"

# Create temp dir
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

# Extract archive
if command -v bsdtar >/dev/null; then
    bsdtar -xf "$INPUT" -C "$TMPDIR"
else
    echo "❌ Need bsdtar installed."
    exit 1
fi

# Collect images
shopt -s nullglob nocaseglob
IMAGES=( "$TMPDIR"/*.{jpg,jpeg,png,gif,webp} )
shopt -u nullglob nocaseglob

TOTAL_PAGES="${#IMAGES[@]}"
if [ "$TOTAL_PAGES" -eq 0 ]; then
    echo "❌ No images found inside $INPUT"
    exit 1
fi

# Sort them
IFS=$'\n' IMAGES_SORTED=($(printf "%s\n" "${IMAGES[@]}" | sort))
unset IFS

# Metadata: resolution from first image
if command -v identify >/dev/null 2>&1; then
    RESOLUTION=$(identify -format "%wx%h" "${IMAGES_SORTED[0]}" 2>/dev/null || echo "unknown")
else
    RESOLUTION="unknown"
fi

echo "[INFO] Title: $BASENAME"
echo "[INFO] Pages: $TOTAL_PAGES"
echo "[INFO] Resolution: $RESOLUTION"

# Choose converter
if command -v img2pdf >/dev/null; then
    USE_IMG2PDF=1
else
    USE_IMG2PDF=0
    if ! command -v convert >/dev/null; then
        echo "❌ Need img2pdf or ImageMagick convert"
        exit 1
    fi
fi

# Progress bar function
progress() {
    local current=$1 total=$2
    local bar_width=30
    local filled=$(( current * bar_width / total ))
    local empty=$(( bar_width - filled ))
    printf "\r[%s%s] %3d%% (%d/%d pages)" \
        "$(head -c "$filled" < <(printf "%*s" "$filled" | tr ' ' '#'))" \
        "$(head -c "$empty" < <(printf "%*s" "$empty" | tr ' ' '-'))" \
        $(( 100 * current / total )) \
        "$current" "$total"
}

# Convert with progress bar
echo "[INFO] Converting…"

TEMP_IMAGES=()
count=0
for IMG in "${IMAGES_SORTED[@]}"; do
    count=$((count + 1))
    TEMP_IMAGES+=("$IMG")
    progress "$count" "$TOTAL_PAGES"
done

echo ""

# Create PDF
if [ "$USE_IMG2PDF" -eq 1 ]; then
    img2pdf "${IMAGES_SORTED[@]}" -o "$OUTPUT_PDF"
else
    convert "${IMAGES_SORTED[@]}" "$OUTPUT_PDF"
fi

echo "✅ Output PDF: $OUTPUT_PDF"
