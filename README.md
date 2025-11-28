# 📚 PB Verse Comic Converter  
### CBR/CBZ → PDF batch converter for Linux + PocketBook e-readers

A simple, lightweight Bash tool that batch-converts `.cbr` and `.cbz` comic archives into single PDFs — and automatically copies them to a PocketBook e-reader if one is connected.

Originally written because comic readers like Foliate / Librebook on Fedora couldn’t convert comics for a **PocketBook Verse Light Color**. I wanted to test color comics on the new 6" color screen *right away*, and nothing converted the files fast enough.

So this script was born.

---

## ✨ Features

- Convert all `.cbr` and `.cbz` files **in the current directory**
- Output clean **single-PDF files**
- No Calibre, no GUI, no Python environment required
- **Auto-detects PocketBook mount point** by scanning `/run/media/$USER/*/Books`
- Optional manual override via the `POCKET_DIR` environment variable
- Skips files that are already converted
- Writes a log to `batch_convert_here.log`
- **Per-conversion metadata:**
  - Title
  - Page count
  - First-page resolution (if ImageMagick is available)
- **Simple progress bar** for each conversion
- Works on RISC-V, ARM, and x86 Linux

---

## 🧩 Why this exists

- PocketBook devices read PDFs well but do not natively support `.cbr`/`.cbz`
- Desktop readers on Linux often **read** but do not **convert** comics
- Many solutions assume Calibre or heavy GUI tools

If you just want a fast CLI way to **convert a directory of comics and throw them on a PocketBook** (especially the color models), this tool does that with minimal dependencies.

---

## 🚀 Installation

Clone the repo:

```bash
git clone https://github.com/xbandradar/PB_Verse_comic-converter.git
cd PB_Verse_comic-converter
chmod +x batch_convert_here.sh cbr2pdf.sh
