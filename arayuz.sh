#!/usr/bin/env bash
# ------------------------------------------------------------------
# Octave'in GRAFIK ARAYUZUNU (MATLAB'a benzeyen pencereler) proje
# kokunde acar:  Komut Penceresi + Dosya Gezgini + Calisma Alani +
# Komut Gecmisi + Editör.
#
# Kullanim:
#   bash arayuz.sh              # arayuzu ac
#   bash arayuz.sh --kisayol    # masaustune + uygulama menusune kisayol koy
# ------------------------------------------------------------------
set -e

KOK="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"

if ! command -v octave >/dev/null 2>&1; then
    echo "HATA: octave bulunamadi.  Kurulum: sudo apt install octave" >&2
    exit 1
fi

# --- Masaustu kisayolu olustur (istege bagli) ----------------------
if [ "${1:-}" = "--kisayol" ]; then
    HEDEF_ADI="Octave - IIR Yanki Projesi"
    ICERIK="[Desktop Entry]
Type=Application
Name=$HEDEF_ADI
Comment=Proje klasorunde Octave grafik arayuzunu acar
Exec=bash \"$KOK/arayuz.sh\"
Path=$KOK
Icon=octave
Terminal=false
Categories=Education;Math;Development;"
    for d in "$HOME/Masaüstü" "$HOME/Desktop" "$HOME/.local/share/applications"; do
        [ -d "$d" ] || continue
        printf '%s\n' "$ICERIK" > "$d/octave-iir-yanki.desktop"
        chmod +x "$d/octave-iir-yanki.desktop"
        # XFCE/GNOME "guvenilmeyen baslatici" uyarisini kaldir
        command -v gio >/dev/null 2>&1 && \
            gio set "$d/octave-iir-yanki.desktop" metadata::trusted true 2>/dev/null || true
        echo "[kisayol] $d/octave-iir-yanki.desktop"
    done
    # GNOME/XFCE menusunun yenilenmesi icin (varsa)
    command -v update-desktop-database >/dev/null 2>&1 && \
        update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
    echo "Bitti. Masaustundeki 'Octave - IIR Yanki Projesi' simgesine cift tiklayabilirsiniz."
    exit 0
fi

if [ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
    echo "HATA: grafik ortam yok (DISPLAY bos)." >&2
    echo "      Terminal surumu icin: octave --no-gui   (bkz. docs/octave-hizli-basvuru.md)" >&2
    exit 1
fi

echo "Octave arayuzu aciliyor... (proje kok dizini: $KOK)"
echo "Komut Penceresine (Command Window) sunu yazip Enter'a basin:  run('src/main.m')"
cd "$KOK"
exec octave --gui "$@"
