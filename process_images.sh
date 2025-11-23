#!/bin/bash

# Usage: ./process_images.sh /path/to/folder

if [ -z "$1" ]; then
  echo "ERROR: No input folder specified."
  echo "Usage: $0 /path/to/image/folder"
  exit 1
fi

INPUT_DIR="$1"

# Check if folder exists
if [ ! -d "$INPUT_DIR" ]; then
  echo "ERROR: Folder does not exist: $INPUT_DIR"
  exit 1
fi

TARGET_SIZE=500    # KB
MIN_QUALITY=70     # minimum allowed quality
MAX_QUALITY=95     # starting quality for search
QUALITY_STEP=5     # decrease step

echo "Processing folder: $INPUT_DIR"

cd "$INPUT_DIR" || {
  echo "ERROR: Cannot enter folder: $INPUT_DIR"
  exit 1
}

# Find matching JPG/JPEG files (case-insensitive)
shopt -s nullglob
FILES=( *.jpg *.jpeg *.JPG *.JPEG )
shopt -u nullglob

if [ ${#FILES[@]} -eq 0 ]; then
  echo "No JPG/JPEG files found."
  exit 0
fi

for f in "${FILES[@]}"; do
  echo "Processing: $f"

  base="${f%.*}"
  ext="${f##*.}"

  # Final output filename in SAME FOLDER, with prefix lq_:
  output="lq_${base}.${ext}"

  # Temporary resized file:
  resized="_resized_${f}"

  # Step 1: resize to 2500px width (keeping aspect ratio)
  magick "$f" -resize 2500x "$resized"

  best_quality=""
  best_size_kb=""
  best_file=""

  # Step 2: try qualities from MAX_QUALITY down to MIN_QUALITY
  for ((quality=MAX_QUALITY; quality>=MIN_QUALITY; quality-=QUALITY_STEP)); do
    candidate="_candidate_${quality}_${f}"

    magick "$resized" -quality "$quality" "$candidate"
    size_kb=$(du -k "$candidate" | cut -f1)

    echo "  Tried quality ${quality}% -> ${size_kb} KB"

    if [ "$size_kb" -le "$TARGET_SIZE" ]; then
      # We found a file under the target size.
      # Keep the FIRST such one we encounter (since we are going from high to low,
      # the first is the highest quality that fits).
      if [ -z "$best_quality" ]; then
        best_quality=$quality
        best_size_kb=$size_kb
        best_file="$candidate"
      else
        # Already have a best match, discard lower-quality candidate
        rm -f "$candidate"
      fi
    else
      # Larger than target size
      if [ "$quality" -eq "$MIN_QUALITY" ] && [ -z "$best_quality" ]; then
        # No quality hit the target, so we fall back to MIN_QUALITY,
        # even if it's larger than TARGET_SIZE.
        best_quality=$quality
        best_size_kb=$size_kb
        best_file="$candidate"
      else
        rm -f "$candidate"
      fi
    fi
  done

  if [ -n "$best_file" ]; then
    mv "$best_file" "$output"
    echo "  -> Using quality ${best_quality}% (final size: ${best_size_kb} KB)"
  else
    echo "  ERROR: Could not determine quality for $f"
  fi

  # Cleanup temp resized file
  rm -f "$resized"
done

echo "Done!"