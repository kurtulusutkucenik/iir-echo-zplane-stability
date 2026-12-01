#!/usr/bin/env bash
set -e

PROJE_DIZINI="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
cd "$PROJE_DIZINI"

echo "[run.sh] Çalışma dizini: $PROJE_DIZINI"
echo "[run.sh] Bitince Octave oturumu AÇIK kalır (--persist)."
echo "[run.sh] Kabuk komutlarına dönmek için: exit"
octave --persist src/main.m || exit 1
echo "[run.sh] Octave kapandı, kabuktasınız."
