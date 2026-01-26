# Synthetic Docs

Generate realistic synthetic tax documents and degrade them to look like real user uploads (phone scans, blurry PDFs, partial crops) for OCR / Document AI testing.

## Supports

- W-2
- 1099
- 1040
- Random "misc" PDFs with boxes and layout (cards/notes)
- Clean PDFs (some are kept at random)
- Messy / degraded PDFs

## System requirements

- macOS 12+ (recommended)
- Homebrew installed

## Install system dependencies

```sh
brew install \
  imagemagick \
  poppler \
  pdftk-java
```

Verify:

```sh
magick -version
pdftoppm -h
pdftk --version
```

Then install Ruby deps:

```sh
bundle install
```

## Project structure

```
app/
└── services/
    └── synthetic/
        ├── irs_w2_filler.rb         # Generates clean W-2 PDF
        ├── irs_1099_filler.rb       # Generates clean 1099 PDF
        ├── irs_1040_filler.rb       # Generates clean 1040 PDF
        ├── doc_degrader.rb          # Makes PDFs look like real uploads
        ├── random_pdf_generator.rb  # Generates random layout PDFs
        └── generate_synthetic_docs.rb

templates/
└── irs/
    ├── w2.pdf
    ├── 1099.pdf
    └── 1040.pdf

output/
└── synthetic_docs/
    ├── w2/
    ├── 1099/
    ├── 1040/
    ├── misc/
    └── degraded/
```

## Usage

```rb
Synthetic::GenerateSyntheticDocs.call(count: 10, types: :w2)
Synthetic::GenerateSyntheticDocs.call(count: 10, types: [:irs1099, :irs1040])
```

If no types are passed, it generates all tax types plus a misc PDF each run.

Check output folders for generated PDFs.