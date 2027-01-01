---
name: writing-utils
description: Create and verify PDF and print documents from HTML/CSS with WeasyPrint, ImageMagick, and Poppler utilities. Use for document layout, PDF generation, image conversion, font handling, and page-level verification.
---

# Writing utils

Use the installed tools to produce and verify documents. Prefer HTML and CSS as the source for PDF output

## Tools

- `weasyprint` renders HTML and CSS to PDF with paged media, page counters, embedded images, and local fonts
- `magick` rasterizes SVG assets and edits images
- `pdfinfo`, `pdftoppm`, and `pdfimages` inspect and render PDFs for verification
- Liberation Serif, Liberation Sans, and DejaVu Sans Mono provide body, heading, and monospace fonts

## Workflow

1. Write the document as HTML with CSS. Use `@page` for page size, margins, and footer content. Use `counter(page)` and `counter(pages)` for page numbers. Keep assets relative to the HTML file
2. Render with `weasyprint input.html output.pdf`
3. Prepare raster assets with ImageMagick when needed. For SVG input, preserve transparency and render at high density before resizing:
   `magick -background none -density 600 input.svg -resize 600x600 output.png`
4. Verify the PDF. Check page count, page size, and encryption with `pdfinfo`. List embedded images with `pdfimages -list`. Render pages with `pdftoppm -r 75 -png output.pdf page` and inspect the images for overflow, clipping, broken fonts, and footer placement
5. Use explicit font families and fallbacks in CSS. Keep body and heading typography distinct. Check available fonts with `fc-match` before relying on a family
6. Keep scratch files outside the repository when possible. Remove temporary source and preview images when the task does not need them

## Constraints

- Use installed upstream tools. Do not add inline patches or vendored scripts to work around rendering bugs
- Treat PDF verification as required. Do not report a generated PDF as complete until page geometry and rendering are checked
- Use `rtk` for noisy shell output when it reduces context. Offload large logs to `qwen` when available
- Do not use LibreOffice for HTML to PDF conversion when WeasyPrint is available; it does not reliably embed images or preserve print CSS
