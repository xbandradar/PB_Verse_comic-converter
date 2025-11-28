# - --

## 🧩 `batch_convert_here.sh`

This is the repo-friendly version that:

# -  Locates `cbr2pdf.sh` **relative to itself**
# -  Works in **whatever directory you run it from**
# -  Logs locally
# -  Syncs **all PDFs** in the current directory to the PocketBook (if present)

# ```bash
#!/usr/bin/env bash
# Batch convert all .cbr / .cbz files in the current directory to PDF
# using the cbr2pdf.sh script located in the same repository directory.

set -euo pipefail

# Directory where this script lives
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"

CONVERTER="$SCRIPT_DIR/cbr2pdf.sh"
LOG="./batch_convert_here.log"
# Auto-detect PocketBook mount
detect_pocketbook() {
    local base="/run/media/$USER"
    local dirs=("$base"/*/Books)

    for d in "${dirs[@]}"; do
        if [ -d "$d" ]; then
            echo "$d"
            return
        fi
    done

    # No device found
    echo ""
}

POCKET_DIR=$(detect_pocketbook)

if [ -n "$POCKET_DIR" ]; then
    echo "[INFO] PocketBook detected at: $POCKET_DIR"
else
    echo "[INFO] No PocketBook device detected."
fi

# Uncomment and remove previous section on error with auto-detection
# POCKET_DIR="${POCKET_DIR:-/run/media/$USER/PB619/Books}"

if ! command -v bash >/dev/null 2>&1; then
    echo "❌ Bash is required to run this script."
    exit 1
fi

if [ ! -x "$CONVERTER" ]; then
    echo "❌ Converter script not found or not executable: $CONVERTER"
    exit 1
fi

echo "🚀 Starting batch conversion in $(pwd) at $(date)" | tee -a "$LOG"
echo "" >> "$LOG"

shopt -s nullglob nocaseglob

# Convert .cbr / .cbz files in the current directory
for FILE in *.cbr *.cbz; do
    [ -e "$FILE" ] || continue  # skip if no matches

    BASENAME="${FILE%.*}"
    PDF_NAME="${BASENAME}.pdf"

    # Skip if PDF already exists in this directory
    if [ -f "$PDF_NAME" ]; then
        echo "⏭  Already converted: $FILE" | tee -a "$LOG"
        continue
    fi

    echo "🎞  Converting: $FILE" | tee -a "$LOG"

    # Run the converter with full path
    "$CONVERTER" "$(realpath "$FILE")" >>"$LOG" 2>&1 || {
        echo "❌ Conversion failed for: $FILE" | tee -a "$LOG"
        echo "----------------------------------------" >>"$LOG"
        continue
    }

    # Verify output
    if [ -f "$PDF_NAME" ]; then
        echo "✅ Created PDF: $PDF_NAME" | tee -a "$LOG"
    else
        echo "❌ Converter ran but $PDF_NAME not found." | tee -a "$LOG"
    fi

    echo "----------------------------------------" >>"$LOG"
    sleep 1
done

# Optional: sync every PDF in this folder to PocketBook if mounted
if [ -d "$POCKET_DIR" ]; then
    echo "📚 Syncing all PDFs in $(pwd) to PocketBook: $POCKET_DIR" | tee -a "$LOG"
    # -n: do not overwrite existing files on the device
    cp -n ./*.pdf "$POCKET_DIR"/ 2>/dev/null || true
    echo "✅ PDF sync complete." | tee -a "$LOG"
else
    echo "ℹ️ PocketBook directory not found: $POCKET_DIR (skipping sync)" | tee -a "$LOG"
fi

echo "" | tee -a "$LOG"
echo "✅ Batch complete at $(date)" | tee -a "$LOG"
echo "📄 Log saved at: $LOG"
