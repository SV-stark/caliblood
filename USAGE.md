# USAGE

Complete CLI reference for **`caliblood`** (v0.6.0).

## Global Conventions

```powershell
caliblood --help
caliblood --version            # or -V
caliblood <command> --help     # per-command help
```

- `--opt=value` is accepted anywhere a `--opt value` pair is accepted (e.g. `--limit=10`, `--with-library=C:\lib`).
- `calibredb` subcommands accept hyphen or underscore forms (`list_formats` = `list-formats`, `show_metadata` = `show-metadata`).
- Long options accept underscore/hyphen aliases in `calibredb` (e.g. `--sort_by` = `--sort-by`).
- Diagnostics and errors go to **stderr**; data/JSON goes cleanly to **stdout**.
- `--json` / `--for-machine` produce machine-readable output where supported.

---

## 1. `calibredb` — Calibre Library Management

All `calibredb` subcommands accept `--with-library <PATH>` (aliases: `--library-path <PATH>`, `--library <PATH>`). If omitted, the library defaults to the `CALIBRE_LIBRARY` environment variable, then `$USERPROFILE\Calibre Library` (Windows) or `$HOME/Calibre Library` (Unix).

`metadata.db` is accessed through the embedded pure-Blood SQLite driver (`bsqlite`); no `sqlite3` executable is required.

### Safe Writes & Backups

Every mutating command first copies `metadata.db` to:

- `<library>/.caliblood-backups/metadata.db.<timestamp>.bak`
- `<library>/.caliblood-backups/latest.bak`

Writes run in transactions with Calibre's `books_*` / `series_*` triggers dropped and restored, and the Calibre-generated trigger forms are made compatible with the embedded SQLite engine automatically. Restore with:

```powershell
caliblood calibredb restore_database --with-library <LIB> [--from <BACKUP_FILE>]
```

`clone` makes a complete copy of a library (database, auxiliary files, and all book directories):

```powershell
caliblood calibredb clone <DEST_DIR> --with-library <LIB>
```

### List Books

```powershell
caliblood calibredb list --with-library "C:\Users\you\Calibre Library"
caliblood calibredb list --search "King" --sort-by title --limit 10 --offset 5
caliblood calibredb list --fields id,title,authors,series,formats --sort-by authors,title --descending
caliblood calibredb list --for-machine --json
```

Options:

- `--search <QUERY>` / `-s <QUERY>` — filter using Calibre search syntax
- `--fields <F1,F2,...>` — columns to select (default `id,title,authors,series,formats`); supported fields include `id`, `title`, `title_sort`/`sort`, `authors`/`author`, `author_sort`, `series`, `series_index`, `publisher`/`publishers`, `formats`/`format`, `tags`/`tag`, `rating`, `languages`/`language`, `pubdate`, `timestamp`, `last_modified`, `comments`/`comment`, `identifiers`/`identifier`, `isbn`, `path`, `uuid`, `has_cover`, `size`
- `--sort-by <FIELD[,FIELD...]>` — multi-column sort; prefix a field with `-` to reverse it
- `--ascending` / `--descending` — sort direction (default ascending)
- `--limit <N>` — maximum rows
- `--offset <N>` — skip rows
- `--for-machine` / `--json` — emit a JSON array of row objects (numeric fields as JSON numbers)

### Calibre Search Syntax

`search`, `list --search`, `catalog`, and `fts` companion filters share `search_query.blood`:

```powershell
caliblood calibredb search 'title:alice author:carroll tags:fantasy' --with-library <LIB>
caliblood calibredb search '(author:carroll OR author:gaiman) and not tags:horror and rating:>=4'
caliblood calibredb search 'formats:EPUB identifiers:isbn:978* title:"Alice in Wonderland"'
```

Supported: free text (title/authors/tags/series/publisher), `field:value`, exact `field:=value`, word match `field:~value`, comparisons `<`, `<=`, `>`, `>=`, quoted phrases, `AND`/`OR`/`NOT` (case-insensitive), parentheses, and custom columns such as `#genre:scifi`.

`search` prints comma-separated matching book IDs (or nothing when there are no matches).

### Show & Set Metadata

```powershell
caliblood calibredb show_metadata 3 --with-library <LIB>
caliblood calibredb show_metadata 3 --json
```

`set_metadata` supports every standard field and updates author/title sort keys automatically when not supplied:

```powershell
caliblood calibredb set_metadata 3 `
  --title "New Title" --title-sort "Title, New" `
  --authors "Ada Lovelace, Charles Babbage" --author-sort "Lovelace, Ada & Babbage, Charles" `
  --series "My Series" --index 2 --tags "classic, computing" `
  --publisher "Blood Press" --languages "en,fr" --rating 8 --pubdate "2026-01-01" `
  --identifiers "isbn:9781234567890,goodreads:12345" --comments "Notes"
```

### Formats

```powershell
caliblood calibredb list_formats 3 [--json] --with-library <LIB>
caliblood calibredb add_format 3 book.azw3 --with-library <LIB>
caliblood calibredb remove_format 3 AZW3 --with-library <LIB>
```

`list_formats` prints `format`, `name`, and uncompressed size.

### Add / Remove / Custom Columns / Export / Embed

```powershell
caliblood calibredb add book.epub --title "Title" --authors "Author" --with-library <LIB>
caliblood calibredb add_empty --title "Planned Book" --authors "Author" --with-library <LIB>
caliblood calibredb set_custom 3 genre "Sci-Fi" --with-library <LIB>
caliblood calibredb remove 3 4,5 --with-library <LIB>
caliblood calibredb export 3 --to-dir "C:\tmp\export" --with-library <LIB>
caliblood calibredb embed_metadata 3 --with-library <LIB>
```

- `add` extracts EPUB metadata when available and derives safe author/title paths (`Author/Title (id)/Title - Author.epub`).
- `add_empty` creates a metadata-only book record with no format file attached.
- `set_custom` writes custom column values (text/multi-tag, bool, int, float, rating, comments, datetime) using the column label (with or without leading `#`).
- `remove` accepts one or more IDs (space- or comma-separated) and deletes all child & custom-column link rows in a single transaction.
- `add_format` replaces an existing format for the book and marks metadata dirty.
- `export` copies all format files for the book into `--to-dir`.
- `embed_metadata` rebuilds the book's EPUB with current library metadata and clears `metadata_dirtied`.

### Categories, Custom Columns, Saved Searches & Integrity

```powershell
caliblood calibredb list_categories --with-library <LIB>
caliblood calibredb custom_columns --with-library <LIB>
caliblood calibredb saved_searches --with-library <LIB>
caliblood calibredb check_library [--json] --with-library <LIB>
caliblood calibredb backup_metadata [--all] --with-library <LIB>
```

`check_library` verifies every format file recorded in `metadata.db` exists on disk. `backup_metadata` writes `metadata.opf` for dirty books, or for all books with `--all`.

### Catalog Generation

```powershell
caliblood calibredb catalog --format csv --search "author:carroll" -o catalog.csv --with-library <LIB>
caliblood calibredb catalog --format json --with-library <LIB>
caliblood calibredb catalog --format bibtex -o books.bib --with-library <LIB>
```

Formats: `csv`, `json`, `bibtex`. With no `-o/--output`, the catalog is written to stdout.
Columns: `id`, `title`, `authors`, `series`, `series_index`, `publisher`, `pubdate`, `tags`, `isbn`, `formats`, `rating`, `comments`.

### Full-Text Search Index (FTS5)

```powershell
caliblood calibredb fts_index --with-library <LIB>
caliblood calibredb fts_search "white rabbit" --with-library <LIB>
caliblood calibredb fts_search "\"white rabbit\"" --json --with-library <LIB>
```

Builds a sidecar SQLite FTS5 database at `<library>/.caliblood/fts.db`, indexing title and full extracted text from EPUB, MOBI/AZW3, KFX, TXT, HTML, and Markdown formats. Queries use the supported FTS5 `MATCH` subset: space-separated or `AND`-joined terms, quoted phrases, and `*` prefix terms (boolean `OR`/`NOT`/`NEAR` and parenthesized groups are not supported by the embedded engine). Results return `book`, `format`, and `title`.

---

## 2. `meta` — Metadata (`ebook-meta` parity)

Shortcut: `caliblood <file>` is equivalent to `caliblood meta <file>`.

```powershell
caliblood meta book.epub
caliblood meta book.epub --json
```

### Update Metadata (EPUB)

```powershell
caliblood meta book.epub `
  --title "Alice (Edited)" --title-sort "Alice" `
  --authors "Lewis Carroll" --author-sort "Carroll, Lewis" `
  --series "Wonderland" --index 1 --tags "classic,fantasy" `
  --isbn "9783988655851" --identifiers "isbn:9783988655851,goodreads:11" `
  --publisher "Seven Books" --pubdate "2024-09-24" `
  --language "en" --comments "Updated description" --rating 10 `
  -o out.epub
```

If `-o <OUT.epub>` is omitted, the input file is updated in place.

### OPF Import/Export

```powershell
caliblood meta book.epub --to-opf book.opf
caliblood meta book.kfx --to-opf book.opf
caliblood meta book.epub --from-opf book.opf -o updated.epub
```

`--to-opf` writes an OPF XML file from EPUB, MOBI/AZW3, or KFX metadata. `--from-opf` loads OPF metadata into the update patch for EPUB (explicit flags appearing after `--from-opf` override it).

### Cover Extraction & Replacement

```powershell
caliblood meta book.epub --get-cover cover.jpg
caliblood meta book.azw3 --get-cover cover.jpg
caliblood meta book.kfx --get-cover cover.jpg
caliblood meta book.epub --cover new_cover.jpg -o out.epub
```

Cover extraction works for EPUB, MOBI/AZW3 (EXTH cover offset), and KFX (cover media). Cover replacement applies to EPUB.

---

## 3. `polish` — EPUB Polishing (`ebook-polish` parity)

```powershell
caliblood polish input.epub output.epub --upgrade-epub3 --smarten --remove-unused --cover cover.jpg
```

Options:

- `--upgrade-epub3` / `--upgrade-book` — upgrade OPF `version="2.0"` to `"3.0"`
- `--smarten` / `--smarten-punctuation` — convert straight quotes, `--`, and `...` in XHTML chapters to typographic punctuation
- `--remove-unused` — remove orphaned archive files not referenced by the spine, OPF, chapters, CSS, or NCX
- `--cover <IMG>` — replace the cover image

If `output.epub` is omitted, the input file is updated in place.

---

## 4. `convert` — Format Conversion (`ebook-convert` core)

```powershell
# EPUB -> TXT / Markdown / HTML / KFX / MOBI / AZW3
caliblood convert book.epub book.txt
caliblood convert book.epub book.md
caliblood convert book.epub book.html
caliblood convert book.epub book.kfx
caliblood convert book.epub book.mobi --title "My Book" --authors "Me" --cover cover.jpg
caliblood convert book.epub book.azw3

# KFX -> EPUB 3 / TXT / Markdown / HTML / MOBI
caliblood convert book.kfx book.epub
caliblood convert book.kfx book.txt
caliblood convert book.kfx book.md
caliblood convert book.kfx book.html
caliblood convert book.kfx book.mobi

# MOBI/AZW3 -> EPUB 3 / TXT / Markdown / HTML / MOBI
caliblood convert book.azw3 book.epub
caliblood convert book.azw3 book.txt

# TXT / Markdown / HTML / CBZ -> EPUB 3
caliblood convert notes.txt notes.epub --title "Notes" --authors "You"
caliblood convert draft.md draft.epub --title "Draft" --authors "You"
caliblood convert comic.cbz comic.epub --title "Comic" --authors "Artist"

# TXT / Markdown / HTML -> KFX or MOBI
caliblood convert notes.txt notes.mobi --title "Notes" --authors "Author"
caliblood convert notes.txt notes.kfx --title "Notes" --authors "Author"
```

Metadata/output options for MOBI/AZW3 and KFX outputs:

- `--title <S>`, `--authors <A>` (multiple separated with `&`), `--tags <T1,T2>`, `--language <CODE>`, `--publisher <P>`, `--isbn <I>`, `--series <S>`, `--index <N>` / `--series-index <N>`, `--comments <C>`, `--cover <IMG>`

The MOBI/AZW3 writer emits an uncompressed PalmDOC/MOBI v6 container with a MOBI header, EXTH metadata (`100` authors, `101` publisher, `103` description, `104` ISBN, `105` subjects, `106` pubdate, `201`/`202`/`203` cover offsets, `501` EBOK, `503` updated title, `524` language), inline HTML table of contents, and an optional cover image record.

---

## 5. `inspect` — File or Library Summary

```powershell
caliblood inspect book.epub
caliblood inspect book.mobi --json
caliblood inspect book.kfx --json
caliblood inspect "C:\Users\you\Calibre Library" --json
caliblood inspect "C:\Users\you\Calibre Library\metadata.db"
```

For a library directory (or its `metadata.db`), reports book/author/tag/series/publisher counts and format totals. For a book file, reports format-specific metadata, chapter/image stats, or text word/line counts.

---

## 6. Reader Commands

```powershell
# TOC
caliblood toc book.epub [--json]
caliblood toc book.kfx --json

# Chapter extraction (0-based)
caliblood chapter book.epub 1 [--html|--md|--json]
caliblood chapter book.kfx 0 --json

# Full-text search inside one book
caliblood search book.epub "white rabbit" [--json] [--limit 20]

# Validation, analytics, RAG chunks
caliblood validate book.epub [--json]
caliblood analytics book.epub [--json]
caliblood rag book.epub 300 [--json]
```

Reader commands work across EPUB, KFX, AZW3, and MOBI inputs (format support varies per command; see `API.md`).
