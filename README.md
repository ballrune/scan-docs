# scan-docs

Small shell tools for turning paper documents (certificates, diplomas, work papers)
into searchable PDFs on Linux, with a safe way to black out personal details
before you send copies to anyone.

Built around an HP DeskJet 3070A on USB via `hplip`, but any SANE scanner works.

| Command | What it does |
|---|---|
| `scan-page OUT.jpg [--flip] [--gray] [--dpi N] [--full]` | Scan one A4 page to JPEG (colour, 300 dpi by default). |
| `redact IN.jpg OUT.jpg X1,Y1,X2,Y2 ...` | Black out rectangles in a page image, keeping the original. |
| `make-pdf OUT.pdf page1.jpg page2.jpg ...` | Combine pages into one PDF and add an OCR text layer. |
| `ocr-scans [file.pdf ...]` | Add an OCR text layer (Norwegian + English) to scanned PDFs, in place. |
| `check-redacted FILE.pdf TEXT ...` | Confirm blacked-out text is not left in the PDF's hidden text layer. |

## Setup (Arch Linux)

```sh
sudo pacman -S --needed sane hplip imagemagick poppler ghostscript tesseract tesseract-data-eng tesseract-data-nor
uv tool install ocrmypdf          # ocrmypdf is AUR-only on Arch; PyPI is simpler
./install.sh                      # symlinks bin/* into ~/.local/bin
scanimage -L                      # should list your scanner
```

`hplip` provides the SANE backend for HP all-in-ones. Other scanners need their own backend
(for network scanners, `sane-airscan`).

If more than one scanner is listed, pick one with `export SCAN_DEVICE='hpaio:/usb/...'`.
OCR languages default to `nor+eng`; override with `OCR_LANGS=eng`, for example.

## Workflow

```sh
mkdir -p ~/Documents/Scans/raw && cd ~/Documents/Scans

# 1. Scan each page. Use --flip if it came out upside down.
scan-page raw/cert-1.jpg

# 2. Black out anything sensitive in a separate copy (the original stays untouched).
#    Find the coordinates by cropping and looking:  magick raw/cert-1.jpg -crop 800x200+1500+400 crop.jpg
redact raw/cert-1.jpg raw/cert-1-redacted.jpg 1740,480,2030,545

# 3. Build PDFs: one with everything, one for sending.
make-pdf 2008-Certificate.pdf          raw/cert-1.jpg
make-pdf 2008-Certificate-REDACTED.pdf raw/cert-1-redacted.jpg

# 4. Check the redacted copy's text layer.
check-redacted 2008-Certificate-REDACTED.pdf "123456 78901"
```

## What to black out before sending

Norwegian school, military and employment papers often contain things an employer
does not need:

- **Fødselsnummer** (national ID number): on vitnemål, kompetansebevis, lærekontrakt,
  tjenesteuttalelse, NAV letters. It never changes, so treat it as sensitive forever.
- **Salary** on employment contracts and sluttattester, if you do not want it to affect negotiations.

Date of birth alone is usually fine.

## Notes and pitfalls

- **Redaction is done on the image, before OCR.** That is what makes it safe: the hidden
  text layer is made from the blacked-out image, so the number is not in the PDF at all.
  Drawing a black box on top of a finished PDF does *not* remove the text underneath.
  Still, always look at the result and run `check-redacted`.
- `ocr-scans` **skips any PDF that already contains text**, so digital documents
  (Word exports, digitally signed PDFs) in the same folder are never rewritten.
- Scanning straight to PNG crashed `scanimage` in its default lineart mode; these tools use JPEG.
- The flatbed is A4. A3 documents (such as a fagbrev) do not fit; a phone document scanner
  app gives a better result than stitching flatbed scans.
- Two-sided documents: scan both sides, then pass them to `make-pdf` in order.
  Look for "Side 1 av 2" / "Side II" to get the order right.

## License

MIT
