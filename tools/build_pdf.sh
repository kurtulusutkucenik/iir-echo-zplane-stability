#!/usr/bin/env bash
set -e

KOK="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
cd "$KOK"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

cat > "$TMP/stil.css" <<'CSS'
@page { size: A4; margin: 18mm 16mm; }
header#title-block-header { display: none; }
body { font-family: "DejaVu Sans", sans-serif; font-size: 10.5pt; line-height: 1.45; color: #111; }
h1 { font-size: 20pt; border-bottom: 2px solid #333; padding-bottom: 4px; }
h2 { font-size: 14pt; margin-top: 18px; border-bottom: 1px solid #bbb;
     break-after: avoid; page-break-after: avoid; }
h3 { font-size: 11.5pt; margin-top: 12px;
     break-after: avoid; page-break-after: avoid; }
code { font-family: "DejaVu Sans Mono", monospace; font-size: 9pt; background: #f2f2f2; padding: 0 2px; }
pre { background: #f6f6f6; border: 1px solid #ddd; border-left: 3px solid #666;
      padding: 6px 8px; font-size: 8.6pt; line-height: 1.3; page-break-inside: avoid; }
table { border-collapse: collapse; width: 100%; font-size: 9.2pt; margin: 8px 0; page-break-inside: avoid; }
th, td { border: 1px solid #bbb; padding: 3px 5px; vertical-align: top; }
th { background: #eee; }
blockquote { border-left: 3px solid #999; margin-left: 0; padding-left: 10px; color: #333; }
img { max-width: 88%; height: auto; display: block; margin: 6px auto; }
figure { margin: 6px 0; page-break-inside: avoid; }
figcaption { font-size: 9pt; color: #555; text-align: center; }
CSS

donustur() {
    md="$1"; baslik="$2"; pdf="${md%.md}.pdf"
    pandoc "$md" -s --mathml --embed-resources --resource-path=.:docs \
           --css "$TMP/stil.css" \
           --metadata "title=$baslik" -o "$TMP/sayfa.html"
    chromium --headless=new --disable-gpu --no-pdf-header-footer \
             --print-to-pdf="$pdf" "file://$TMP/sayfa.html" >/dev/null 2>&1
    printf '[PDF] %-40s %6.1f KB\n' "$pdf" "$(stat -c %s "$pdf" | awk '{print $1/1024}')"
}

donustur docs/rapor.md                "Teslim Raporu - IIR Yanki Sistemi"
donustur docs/ek-kod.md               "Ek - Kaynak Kod ve Test Ciktilari"
donustur docs/octave-hizli-basvuru.md "GNU Octave Hizli Basvuru"

# Tek dosya teslim: rapor + ek (sistem yalnizca .pdf kabul ettiginde kullanilir)
if command -v pdfunite >/dev/null 2>&1; then
    pdfunite docs/rapor.pdf docs/ek-kod.pdf "$TMP/birlesik.pdf"
    # pdfunite obje numaralandirmasi tutarsiz birakir; qpdf ile temizle + linearize et
    if command -v qpdf >/dev/null 2>&1; then
        qpdf --linearize "$TMP/birlesik.pdf" docs/teslim-tek-dosya.pdf
    else
        cp "$TMP/birlesik.pdf" docs/teslim-tek-dosya.pdf
    fi
    printf '[PDF] %-40s %6.1f KB\n' "docs/teslim-tek-dosya.pdf" \
           "$(stat -c %s docs/teslim-tek-dosya.pdf | awk '{print $1/1024}')"
fi
