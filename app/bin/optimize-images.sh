#!/usr/bin/env bash
# Génère, pour chaque image de IN, trois versions WebP dans OUT :
#   <nom>-1200.webp (principale), <nom>-600.webp (mobile), <nom>-thumb.webp (vignette, 112 px de haut)
# Usage (depuis app/) : bash bin/optimize-images.sh [dossier_source] [dossier_sortie]
set -euo pipefail

IN="${1:-assets/img}"
OUT="${2:-assets/img/opt}"

if command -v magick >/dev/null 2>&1; then IM="magick"; elif command -v convert >/dev/null 2>&1; then IM="convert"; else
  echo "ImageMagick introuvable (apt-get install -y imagemagick)" >&2; exit 1
fi

mkdir -p "$OUT"
find "$IN" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) -print0 |
while IFS= read -r -d '' f; do
  b="$(basename "${f%.*}")"
  # [0] = première frame ; -auto-orient applique l'orientation EXIF avant -strip
  "$IM" "${f}[0]" -auto-orient -resize '1200x>' -strip -quality 75 "$OUT/${b}-1200.webp"
  "$IM" "${f}[0]" -auto-orient -resize '600x>'  -strip -quality 75 "$OUT/${b}-600.webp"
  "$IM" "${f}[0]" -auto-orient -resize 'x112>'  -strip -quality 70 "$OUT/${b}-thumb.webp"
  echo "ok  $b"
done
