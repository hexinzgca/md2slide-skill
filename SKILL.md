---
# Skill Core Metadata (YAML Frontmatter, compatible with Hermes / Skywork Skillhub)
skill_name: md2touying-slide
skill_version: 1.0.0
author: Custom Automation Skill
license: MIT
description: |
  End-to-end pipeline skill to convert Markdown files containing full LaTeX mathematical formulas into presentation slides.
  Workflow chain: Markdown → Pandoc conversion to Typst source → Touying slide compilation → touying-exporter rendering to PDF or PPTX.
  Key capabilities:
  1. Auto detect Markdown slide delimiter `---` and convert to native Touying #slide blocks
  2. Full compatibility with inline $...$ and block $$...$$ LaTeX equations, preserved in Typst math engine without rendering loss
  3. Prebuilt Touying simple academic theme with standard 16:9 aspect ratio
  4. Dual export target support: pdf, pptx, all (generate both formats)
  5. Fully retains code blocks, Mermaid diagrams, multi-line equations, matrices and tensor notations for academic usage
tags:
  - markdown
  - pandoc
  - typst
  - touying
  - presentation
  - latex math
  - pdf export
  - pptx export
platform: linux
entry: ./entry.sh
parameters:
  input_md:
    type: string
    required: true
    desc: File path of input Markdown document, split by --- slide separators with embedded LaTeX math
  output_format:
    type: enum
    enum: ["pdf", "pptx", "all"]
    default: all
    desc: Target export format; "all" generates both PDF vector slides and high-res PPTX
  ppi:
    type: integer
    default: 300
    desc: Bitmap resolution for PPTX page embedding, only effective for pptx/all output modes
  title:
    type: string
    default: Academic Presentation
    desc: Main title displayed on the opening title slide
dependencies:
  cli:
    - pandoc
    - typst
    - touying-exporter
  font:
    - fonts-noto-cjk
env_check: |
  command -v pandoc >/dev/null 2>&1 || echo "Missing dependency: pandoc"
  command -v typst >/dev/null 2>&1 || echo "Missing dependency: typst"
  command -v touying-exporter >/dev/null 2>&1 || echo "Missing dependency: touying-exporter"
---

# md2touying-slide Skill Full Documentation
## 1. Pipeline Overview
Input Markdown (.md)
    ↓ Pandoc conversion: raw Markdown → base Typst markup
    ↓ Auto inject Touying slide template, theme layout and math compatibility headers
    ↓ typst compile generates lossless vector PDF slides
    ↓ touying-exporter reads Typst source and exports high-resolution PPTX slides
Output files: *.typ intermediate source, *.pdf vector slides, *.pptx presentation package

## 2. Supported Markdown Syntax Rules
1. Slide separator: standalone line with `---`, auto translated to Touying #slide blocks
2. Mathematical notation: native inline $equation$ / block $$multi-line equations$$, Pandoc auto translates LaTeX math to Typst math syntax
3. Code fences: ```language code blocks fully preserved with syntax highlighting
4. Heading levels: # / ## mapped to native slide heading styling

## 3. Standard CLI Invocation Examples (Compatible with MCP / Skill runtime)
### Example 1: Generate both PDF and PPTX with custom title
./entry.sh \
  --input_md ./report.md \
  --output_format all \
  --ppi 300 \
  --title "Quantum Chemistry Computational Report"

### Example 2: Export vector PDF only
./entry.sh \
  --input_md ./talk.md \
  --output_format pdf

### Example 3: Export high-DPI PPTX only
./entry.sh \
  --input_md ./slides.md \
  --output_format pptx \
  --ppi 400

## 4. Output File Structure
For input file `report.md`, all outputs generated in the same directory:
- report-slides.typ: Intermediate generated Typst slide source code
- report-slides.pdf: Vector-quality compiled slide PDF
- report-slides.pptx: Bitmap-embedded presentation file

## 5. Math Rendering Compatibility Notes
- Pandoc converts standard amsmath LaTeX expressions to native Typst mathematical notation
- Complex integrals, matrices, Hamiltonian operators and tensor symbols render without clipping
- Noto CJK font preconfigured to resolve Chinese character rendering issues
- PPTX pages are embedded high-DPI bitmaps with complete formula visual fidelity

## 6. Linux Environment Installation Script (Ubuntu / Debian)
# Install official Typst APT repository
curl -fsSL https://apt.typst.app/gpg.key | sudo gpg --dearmor -o /usr/share/keyrings/typst-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/typst-archive-keyring.gpg] https://apt.typst.app/ /" | sudo tee /etc/apt/sources.list.d/typst.list
sudo apt update && sudo apt install typst pandoc fonts-noto-cjk nodejs npm

# Global install Touying PPTX exporter
npm install -g touying-exporter
