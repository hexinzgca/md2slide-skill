#!/bin/bash
set -euo pipefail

# Default parameter values
INPUT_MD=""
OUTPUT_FORMAT="all"
PPI=300
TITLE="Academic Presentation"

# Argument parser
while [[ $# -gt 0 ]]; do
  case "$1" in
    --input_md)
      INPUT_MD="$2"
      shift 2
      ;;
    --output_format)
      OUTPUT_FORMAT="$2"
      shift 2
      ;;
    --ppi)
      PPI="$2"
      shift 2
      ;;
    --title)
      TITLE="$2"
      shift 2
      ;;
    *)
      echo "[ERROR] Unknown argument: $1"
      exit 1
      ;;
  esac
done

# Validate required input file
if [[ -z "$INPUT_MD" || ! -f "$INPUT_MD" ]]; then
  echo "[FATAL ERROR] Input Markdown file not found: $INPUT_MD"
  exit 1
fi

# Dependency existence check utility
check_dependency() {
  if ! command -v "$1" &> /dev/null; then
    echo "[FATAL ERROR] Required CLI dependency missing: $1"
    exit 1
  fi
}
check_dependency pandoc
check_dependency typst
check_dependency touying-exporter

# Resolve file paths and output names
BASE_NAME=$(basename "$INPUT_MD" .md)
WORK_DIR=$(dirname "$INPUT_MD")
TYPST_SOURCE="${WORK_DIR}/${BASE_NAME}-slides.typ"
PDF_TARGET="${WORK_DIR}/${BASE_NAME}-slides.pdf"
PPTX_TARGET="${WORK_DIR}/${BASE_NAME}-slides.pptx"

echo "[STEP 1] Run Pandoc: Convert Markdown base content to raw Typst markup"
pandoc "$INPUT_MD" \
  -f markdown+raw_tex \
  -t typst \
  --mathjax \
  -o "${WORK_DIR}/tmp-base.typ"

echo "[STEP 2] Assemble full Touying slide template header + converted Typst content"
cat > "$TYPST_SOURCE" << EOF
#import "@preview/touying:0.14.4": *
#import themes.simple: *
# show: simple-theme.with(aspect-ratio: "16-9")

#slide[
  #align(center)[
    #set text(size: 32pt, weight: bold)
    $TITLE
  ]
]
EOF

# Replace Markdown slide separators with Touying slide blocks, append content
sed 's/---/#slide\[/g' "${WORK_DIR}/tmp-base.typ" >> "$TYPST_SOURCE"
rm -f "${WORK_DIR}/tmp-base.typ"

echo "[STEP 3] Compile Typst source to vector PDF (if enabled)"
if [[ "$OUTPUT_FORMAT" == "pdf" || "$OUTPUT_FORMAT" == "all" ]]; then
  typst compile "$TYPST_SOURCE" "$PDF_TARGET"
  echo "[SUCCESS] Generated PDF slides: $PDF_TARGET"
fi

echo "[STEP 4] Export PPTX presentation via touying-exporter (if enabled)"
if [[ "$OUTPUT_FORMAT" == "pptx" || "$OUTPUT_FORMAT" == "all" ]]; then
  touying-exporter \
    --input "$TYPST_SOURCE" \
    --output "$PPTX_TARGET" \
    --ppi "$PPI"
  echo "[SUCCESS] Generated PPTX presentation: $PPTX_TARGET"
fi

echo "[FINISHED] Entire Markdown → Touying export pipeline completed"
echo "Intermediate Typst source: $TYPST_SOURCE"
[[ -f "$PDF_TARGET" ]] && echo "Vector PDF output: $PDF_TARGET"
[[ -f "$PPTX_TARGET" ]] && echo "PPTX presentation output: $PPTX_TARGET"
