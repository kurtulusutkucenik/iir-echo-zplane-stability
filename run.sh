#!/usr/bin/env bash
# ------------------------------------------------------------------
# Projeyi hangi dizinden çağırdığınız fark etmeksizin doğru klasörde
# çalıştırır:   bash ~/Masaüstü/Sinyaller*/run.sh
# ------------------------------------------------------------------
set -e

PROJE_DIZINI="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
cd "$PROJE_DIZINI"

echo "[run.sh] Çalışma dizini: $PROJE_DIZINI"
exec octave --persist src/main.m
