#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

IMAGE_DIR="${IMAGE_DIR:-}"
AUDIO="${AUDIO:-$SKILL_DIR/assets/audio/Benn - running up on hill full.mp3}"
WORKSPACE_DIR="${WORKSPACE_DIR:-$PWD}"
OUT="${1:-}"

if [[ -z "$IMAGE_DIR" ]]; then
  echo "IMAGE_DIR is required. Example: IMAGE_DIR=/path/to/images bash $0 /path/to/output.mp4" >&2
  exit 2
fi

if [[ ! -d "$IMAGE_DIR" ]]; then
  echo "IMAGE_DIR does not exist: $IMAGE_DIR" >&2
  exit 2
fi

if [[ ! -f "$AUDIO" ]]; then
  echo "Audio file does not exist: $AUDIO" >&2
  exit 2
fi

if [[ -z "${IMG1:-}" || -z "${IMG2:-}" || -z "${IMG3:-}" || -z "${IMG4:-}" || -z "${IMG5:-}" ]]; then
  mapfile -t PNGS < <(
    find "$IMAGE_DIR" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \) \
      ! -iname '*contact*sheet*' \
      ! -iname '*contacts*sheet*' \
      ! -iname '*preview*' \
      ! -iname '*grid*' \
      ! -iname '*thumb*' \
      ! -iname '*thumbnail*' \
      | sort
  )
  if [[ "${#PNGS[@]}" -lt 5 ]]; then
    echo "Need 5 images in IMAGE_DIR, or set IMG1..IMG5 explicitly." >&2
    exit 2
  fi
  IMG1="$(basename "${PNGS[0]}")"
  IMG2="$(basename "${PNGS[1]}")"
  IMG3="$(basename "${PNGS[2]}")"
  IMG4="$(basename "${PNGS[3]}")"
  IMG5="$(basename "${PNGS[4]}")"
fi

if [[ -z "$OUT" ]]; then
  OUT="$WORKSPACE_DIR/beat_edit/theme_megastructure_20s_benn_trim_1p3s_fadeout_3s.mp4"
fi

mkdir -p "$(dirname "$OUT")"

ffmpeg -y \
  -loop 1 -t 3.000000 -i "$IMAGE_DIR/$IMG1" \
  -loop 1 -t 2.250000 -i "$IMAGE_DIR/$IMG2" \
  -loop 1 -t 3.000000 -i "$IMAGE_DIR/$IMG3" \
  -loop 1 -t 2.7083333333 -i "$IMAGE_DIR/$IMG4" \
  -loop 1 -t 2.4166666667 -i "$IMAGE_DIR/$IMG5" \
  -loop 1 -t 2.500000 -i "$IMAGE_DIR/$IMG1" \
  -loop 1 -t 4.125000 -i "$IMAGE_DIR/$IMG2" \
  -ss 1.3 -t 20 -i "$AUDIO" \
  -filter_complex "[0:v]scale=1920:3840:force_original_aspect_ratio=increase,crop=1920:3840,setsar=1,fps=24,format=yuv420p[v0];[1:v]scale=1920:3840:force_original_aspect_ratio=increase,crop=1920:3840,setsar=1,fps=24,format=yuv420p[v1];[2:v]scale=1920:3840:force_original_aspect_ratio=increase,crop=1920:3840,setsar=1,fps=24,format=yuv420p[v2];[3:v]scale=1920:3840:force_original_aspect_ratio=increase,crop=1920:3840,setsar=1,fps=24,format=yuv420p[v3];[4:v]scale=1920:3840:force_original_aspect_ratio=increase,crop=1920:3840,setsar=1,fps=24,format=yuv420p[v4];[5:v]scale=1920:3840:force_original_aspect_ratio=increase,crop=1920:3840,setsar=1,fps=24,format=yuv420p[v5];[6:v]scale=1920:3840:force_original_aspect_ratio=increase,crop=1920:3840,setsar=1,fps=24,format=yuv420p[v6];[v0][v1][v2][v3][v4][v5][v6]concat=n=7:v=1:a=0[v];[7:a:0]atrim=0:20,asetpts=PTS-STARTPTS,afade=t=out:st=17:d=3[a]" \
  -map "[v]" -map "[a]" -t 20 \
  -c:v libx264 -preset slow -crf 18 -r 24 \
  -c:a aac -b:a 192k -movflags +faststart \
  "$OUT"

ffprobe -v error \
  -show_entries format=duration:stream=index,codec_type,codec_name,width,height,r_frame_rate,duration \
  -of json "$OUT"
