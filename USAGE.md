# USAGE

Complete CLI reference for **`caliblood`**.

## Global Help

```powershell
caliblood --help
```

---

## 1. `calibredb` — Calibre Library Management

All `calibredb` subcommands accept `--with-library <PATH>` (alias: `--library-path <PATH>`). If omitted, defaults to `$USERPROFILE\Calibre Library` on Windows or `$HOME/Calibre Library` on Unix.

Requires `sqlite3` on `PATH`.

### List Books
```powershell
caliblood calibredb list --with-library "C:\Users\you\Calibre Library"
caliblood calibredb list --search "King" --sort-by title --limit 10
caliblood calibredb list --for-machine
```
Options:
- `--search <QUERY>` / `-s <QUERY>` — filter by title, author, tag, or series
- `--sort-by <FIELD>` — `id`, `title`, `author`, `pubdate`, `timestamp`
- `--limit <N>` — limit number of rows
- `--for-machine` — emit JSON array (via `sqlite3 -json`)

### Search Books
```powershell
caliblood calibredb search "King" --with-library "C:\Users\you\Calibre Library"
```
Prints comma-separated matching book IDs across title, author, tag, series, publisher, and identifiers.

### Show Metadata
```powershell
caliblood calibredb show_metadata 3 --with-library "C:\Users\you\Calibre Library"
```

### Set Metadata
```powershell
caliblood calibredb set_metadata 3 --title "New Title" --series "My Series" --index 2 --comments "Notes"
```
Updates `metadata.db` inside a transaction and marks `metadata_dirtied`.

### Categories, Custom Columns & Saved Searches
```powershell
caliblood calibredb list_categories
caliblood calibredb custom_columns
caliblood calibredb saved_searches
```

### Check Library Integrity
```powershell
caliblood calibredb check_library
```
Verifies that every format file recorded in `metadata.db` exists on disk and reports any missing files.

### Export Formats
```powershell
caliblood calibredb export 3 --to-dir "C:\tmp\export"
```

### Embed DB Metadata into EPUB
```powershell
caliblood calibredb embed_metadata 3
```
Writes the latest metadata from `metadata.db` directly back into the book's `.epub` file using `caliblood`'s pure-Blood EPUB writer.

---

## 2. `meta` — EPUB Metadata (`ebook-meta` parity)

Shortcut: passing `<file.epub>` directly runs `meta <file.epub>`.

### Read Metadata & Table of Contents
```powershell
caliblood meta book.epub
caliblood book.epub
```

### Update Metadata
```powershell
caliblood meta book.epub `
  --title "Alice (Edited)" `
  --title-sort "Alice" `
  --authors "Lewis Carroll" `
  --author-sort "Carroll, Lewis" `
  --series "Wonderland" `
  --index 1 `
  --tags "classic,fantasy" `
  --isbn "9783988655851" `
  --publisher "Seven Books" `
  --pubdate "2024-09-24" `
  --language "en" `
  --comments "Updated description" `
  --rating 10 `
  -o out.epub
```
If `-o <OUT.epub>` is omitted, the input file is updated in place.

### Extract or Replace Cover
```powershell
caliblood meta book.epub --get-cover cover.jpg
caliblood meta book.epub --cover new_cover.jpg -o out.epub
```

---

## 3. `polish` — EPUB Polishing (`ebook-polish` parity)

```powershell
caliblood polish input.epub output.epub --upgrade-epub3 --smarten --remove-unused
```
Options:
- `--upgrade-epub3` — upgrade OPF `version="2.0"` to `version="3.0"`
- `--smarten` — convert straight quotes, `--`, and `...` in XHTML chapters to typographic punctuation
- `--remove-unused` — remove orphaned archive files not referenced in the spine, OPF, chapters, CSS, or NCX

If `output.epub` is omitted, the input file is updated in place.

---

## 4. `convert` — Format Conversion (`ebook-convert` core)

```powershell
# EPUB -> TXT / Markdown / HTML
caliblood convert book.epub book.txt
caliblood convert book.epub book.md
caliblood convert book.epub book.html

# KFX -> EPUB 3 / TXT / Markdown / HTML
caliblood meta book.kfx
caliblood convert book.kfx book.epub
caliblood convert book.kfx book.txt
caliblood convert book.kfx book.md
caliblood convert book.kfx book.html

# TXT / Markdown / CBZ -> EPUB 3
caliblood convert notes.txt notes.epub --title "Notes" --authors "You"
caliblood convert draft.md draft.epub --title "Draft" --authors "You"
caliblood convert comic.cbz comic.epub --title "Comic" --authors "Artist"
```

---

## 5. `chapter` — Chapter Plain Text Extraction

```powershell
caliblood chapter book.epub 1
```
Prints the plain text of the spine item at the given 0-based index.
