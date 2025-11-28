#!/usr/bin/env bash
# Convert a single .cbr / .cbz archive to a PDF.
# Usage: ./cbr2pdf.sh /path/to/comic.cbr
#
# Output: ./<basename>.pdf in the current directory.

set -euo pipefail

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 /path/to/comic.(cbr|cbz)" >&2
    exit 1
fi

INPUT="$1"

if [ ! -f "$INPUT" ]; then
    echo "❌ File not found: $INPUT" >&2
    exit 1
fi

EXT="${INPUT##*.}"
BASENAME="$(basename "$INPUT" ."$EXT")"
OUTPUT_PDF="${BASENAME}.pdf"

# Prefer img2pdf if available, fall back to ImageMagick convert
if command -v img2pdf >/dev/null 2>&1; then
    USE_IMG2PDF=1
elif command -v convert >/dev/null 2>&1; then
    USE_IMG2PDF=0
else
    echo "❌ Neither 'img2pdf' nor ImageMagick 'convert' is installed." >&2
    exit 1
fi

TMPDIR="$(mktemp -d)"
cleanup() {
    rm -rf "$TMPDIR"
}
trap cleanup EXIT

echo "📦 Extracting '$INPUT' to temporary directory: $TMPDIR"

# Use bsdtar for both .cbr and .cbz (rar/zip)
if command -v bsdtar >/dev/null 2>&1; then
    bsdtar -xf "$INPUT" -C "$TMPDIR"
else
    echo "❌ 'bsdtar' is required to extract archives." >&2
    exit 1
fi

# Collect images (common comic formats)
shopt -s nullglob nocaseglob
IMAGES=( "$TMPDIR"/*.{jpg,jpeg,png,gif,webp} )
shopt -u nullglob nocaseglob

if [ "${#IMAGES[@]}" -eq 0 ]; then
    echo "❌ No images found inside archive: $INPUT" >&2
    exit 1
fi

# Sort images by name
IFS=$'\n' IMAGES_SORTED=($(printf '%s\n' "${IMAGES[@]}" | sort))
unset IFS

echo "🖼  Found ${#IMAGES_SORTED[@]} page images."

if [ "$USE_IMG2PDF" -eq 1 ]; then
    echo "📝 Creating PDF with img2pdf: $OUTPUT_PDF"
    img2pdf "${IMAGES_SORTED[@]}" -o "$OUTPUT_PDF"
else
    echo "📝 Creating PDF with ImageMagick convert: $OUTPUT_PDF"
    convert "${IMAGES_SORTED[@]}" "$OUTPUT_PDF"
fi

echo "✅ Created PDF: $OUTPUT_PDF"
