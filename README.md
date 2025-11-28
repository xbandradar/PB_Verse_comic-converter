# Comic Batch Converter

Simple shell scripts to batch-convert `.cbr` / `.cbz` comic archives to `.pdf`
and (optionally) sync them to a PocketBook e-reader.

## Features

- Convert all `.cbr` / `.cbz` files in the **current directory**
- Uses a pluggable `cbr2pdf.sh` converter script
- Writes a log file to `batch_convert_here.log`
- Optionally syncs all PDFs in the current directory to a PocketBook device

> These scripts are designed for Linux and Bash.

## Requirements

- Bash
- `bsdtar` (or GNU `tar` with rar/zip support)
- One of:
  - [`img2pdf`](https://pypi.org/project/img2pdf/), or
  - ImageMagick `convert` (as a fallback)

You can adjust `cbr2pdf.sh` to use whatever tools you prefer.

## Installation

Clone this repository:

```bash
git clone https://github.com/<your-username>/comic-batch-converter.git
cd comic-batch-converter
chmod +x batch_convert_here.sh cbr2pdf.sh
