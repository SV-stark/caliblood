# caliblood

A fast, pure-[Blood](https://github.com/anomalyco/blood) Calibre-compatible CLI toolkit for **EPUB** metadata, polishing, conversion, and **Calibre library (`metadata.db`)** management.

Compiles to a single native executable. Zero external C libraries or `sqlite3` binary required — EPUB/ZIP/XML processing and the embedded SQLite engine are pure Blood.

## Features

- **`calibredb`** — Manage Calibre libraries (`metadata.db` via embedded pure-Blood SQLite, no `sqlite3` CLI needed):
  - `list`, `search`, `show_metadata`, `set_metadata`, `add`, `remove`, `add_format`, `remove_format`, `backup_metadata`, `list_categories`, `custom_columns`, `saved_searches`, `check_library`, `export`, `embed_metadata`
  - `list_formats`, `catalog` (CSV / JSON / BibTeX), `restore_database`, `clone`, `fts_index`, `fts_search` (sidecar `.caliblood/fts.db` FTS5 full-text index)
  - Calibre search syntax (`title:`, `author:`, `tags:`, `formats:`, `identifiers:`, `rating:>3`, `#custom`, `AND`/`OR`/`NOT`, parentheses, quoted phrases, `=`, `~`, `<`, `>`, `<=`, `>=`, `*` wildcards)
  - Multi-column sorting, `--fields`, `--ascending`/`--descending`, `--offset`, `--limit`, and `--for-machine` JSON
  - Safe writes: automatic timestamped backups in `<library>/.caliblood-backups/` before every mutation, trigger-preserving transactions, and `restore_database`
  - Full-text search via the sidecar FTS5 index (`fts_index` / `fts_search`), supporting phrases, `AND`-joined terms, and `*` prefix terms
- **`meta` (`ebook-meta` parity)** — Read and write full OPF 2/3 metadata (`title`, `title-sort`, `authors`, `author-sort`, `series`, `index`, `tags`, `isbn`, `identifiers`, `publisher`, `pubdate`, `language`, `comments`, `rating`), OPF import/export (`--from-opf`, `--to-opf`), plus cover extraction (`--get-cover` for EPUB/MOBI/AZW3/KFX) and replacement (`--cover`)
- **`polish` (`ebook-polish` parity)** — Upgrade EPUB 2 → 3 (`--upgrade-epub3`/`--upgrade-book`), smarten punctuation (`--smarten`/`--smarten-punctuation`), strip unused archive files (`--remove-unused`), and replace covers (`--cover`)
- **`convert` (`ebook-convert` core)** — Convert `EPUB/KFX/AZW3/MOBI ↔ TXT / MD / HTML / EPUB / KFX / MOBI / AZW3` and `CBZ → EPUB`, with metadata overrides (`--title`, `--authors`, `--tags`, `--language`, `--publisher`, `--isbn`, `--series`, `--index`, `--comments`, `--cover`)
- **`mobi` & `mobi_writer` (`AZW3/KF8` & `MOBI`)** — Pure-Blood PalmDOC LZ77 decompressor, PDB/MOBI/EXTH metadata & image extractor, plus uncompressed MOBI/AZW3 writer with EXTH metadata, inline TOC, and cover image
- **`inspect`** — Summarize any supported book file or an entire Calibre library (`--json`)
- **CLI parity** — `--version`, per-command `--help`, `--opt=value` syntax, hyphen/underscore aliases (`list-formats` = `list_formats`), and `CALIBRE_LIBRARY` environment fallback
- **`kfx` & `kfx_writer`** — Pure-Blood Amazon Ion 1.0 binary decoder & encoder, KFX (`CONT`/`ENTY`) reader & exporter (interop verified with `ebook-rs`), real `SYM_NAVIGATION_TOC` extraction, chapter grouping, and image/cover extraction
- **`toc`, `chapter` & `search`** — Reader backend commands with `--json` output across `EPUB`, `KFX`, `AZW3`, and `MOBI`
- **`validate`** — EPUB structural & metadata validator (`--json`)
- **`analytics`** — Word/char counts, reading time (250 wpm), Kindle-style 128-byte locations, EPUB CFIs, and FNV-1a fingerprint (`--json`)
- **`rag`** — Token-bounded chunker with chapter index & CFIs for LLM/RAG pipelines (`--json`)

## Benchmark (Release vs `ebook-rs` 0.23.1)

*Measured on v0.5.0 (before the embedded SQLite engine) on *Alice in Wonderland* EPUB3 (`956 KB`, `alice.txt` = `145,057 B`), 1 warmup + 5 timed runs:*

| Metric | `caliblood` | `ebook-rs` | Ratio |
| --- | --- | --- | --- |
| Binary size | **900 KB** | 6.38 MB | **7.1× smaller** |
| `EPUB3 → TXT` (median) | **57.9 ms** | 262.1 ms | **4.5× faster** |
| `EPUB3 → MD` (median) | **72.7 ms** | 270.1 ms | **3.7× faster** |
| `EPUB3 → HTML` (median) | **57.4 ms** | 274.1 ms | **4.8× faster*** |
| `TXT → EPUB` (median) | **68.5 ms** | 163.5 ms | **2.4× faster** |
| `MD → EPUB` (median) | **67.8 ms** | 157.6 ms | **2.3× faster** |

*\*`ebook-rs` outputs a larger self-contained HTML file (1.07 MB vs 192 KB). Part of `caliblood`'s edge also reflects its focused feature set and lower startup overhead.*

## Install

Prebuilt release binaries are published for Windows x86-64, Linux x86-64, and macOS arm64.

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/SV-stark/caliblood/HEAD/install.ps1 | iex
```

```sh
# Linux x86-64 / macOS arm64
curl -fsSLO https://raw.githubusercontent.com/SV-stark/caliblood/HEAD/install.sh
sh install.sh
```

The installers resolve the latest GitHub release, download the matching binary plus `SHA256SUMS.txt`, verify SHA-256, and install `caliblood` (`caliblood.exe` on Windows). Pin a version with `--version 0.6.0` (or `-Version 0.6.0` on Windows) and override the repository with `CALIBLOOD_REPO`/`--repo`. Release assets are named `caliblood-windows-x86_64.exe`, `caliblood-linux-x86_64`, and `caliblood-macos-arm64`.

## Build & Test

Requires **Blood 0.0.23+** and **LLVM 18+** (`clang`, `lld-link`, `LLVM-C.dll`; Linux needs Clang 16+). No external `sqlite3` binary is required — `metadata.db` access is compiled in via the pure-Blood `bsqlite` package.

```powershell
blood check
blood test
blood build --release -o caliblood.exe
```

## Quick Start

```powershell
# Inspect EPUB metadata & TOC
./caliblood.exe meta book.epub

# List your Calibre library (CALIBRE_LIBRARY env var also works)
./caliblood.exe calibredb list --with-library "C:\Users\you\Calibre Library" --fields id,title,authors,formats

# Search with Calibre query syntax and build a full-text index
./caliblood.exe calibredb search "author:carroll tags:fantasy" --with-library "C:\Users\you\Calibre Library"
./caliblood.exe calibredb fts_index --with-library "C:\Users\you\Calibre Library"
./caliblood.exe calibredb fts_search "white rabbit" --json --with-library "C:\Users\you\Calibre Library"

# Inspect a library or book file; export/import OPF metadata
./caliblood.exe inspect "C:\Users\you\Calibre Library" --json
./caliblood.exe meta book.epub --to-opf book.opf
./caliblood.exe meta book.epub --from-opf book.opf -o updated.epub

# Validate & inspect analytics / RAG chunks
./caliblood.exe validate book.epub
./caliblood.exe analytics book.epub --json
./caliblood.exe rag book.epub 300 --json

# Convert EPUB -> MOBI/AZW3, KFX, or Markdown
./caliblood.exe convert book.epub book.mobi --title "My Book" --authors "Me"
./caliblood.exe convert book.epub book.kfx
./caliblood.exe convert book.epub book.md
```

See [API.md](API.md) for the ebook reader backend JSON API, [USAGE.md](USAGE.md) for the full command reference, and [CHANGELOG.md](CHANGELOG.md) for release notes.

## Project Structure

- `zip.blood` — ZIP reader/writer (STORE & DEFLATE via `std.compress.deflate` + CRC-32 verification)
- `xml.blood` — XML/XHTML parser, entity decoder, XML escaper, smart punctuation, HTML → text/Markdown
- `epub.blood` — EPUB 2/3 OPF metadata reader/writer, TOC (`nav.xhtml` & `toc.ncx`), cover handling, polish repackager
- `convert.blood` — `EPUB ↔ TXT / MD / HTML`, `KFX / AZW3 / MOBI → EPUB`, and `CBZ → EPUB`
- `kfx.blood` — Clean-room Amazon Ion 1.0 decoder, KFX `CONT`/`ENTY` parser, real `SYM_NAVIGATION_TOC` extraction, chapter grouping, and media/cover extraction
- `kfx_writer.blood` — Clean-room Amazon Ion 1.0 binary encoder & KFX v2 `CONT`/`ENTY` exporter
- `mobi.blood` — Pure-Blood PDB/PalmDOC LZ77/MOBI/EXTH parser for `.azw3` and `.mobi` with image extraction
- `mobi_writer.blood` — Pure-Blood uncompressed MOBI/AZW3 writer with EXTH metadata, inline TOC, and cover record
- `search_query.blood` — Calibre search query tokenizer/parser and SQLite WHERE-clause translator (boolean logic, field ops, custom columns)
- `api.blood` — JSON serializers (`meta`, `toc`, `chapter`, `search`) and case-insensitive full-text search
- `reader_ext.blood` — EPUB validator, HTML/XHTML sanitizer, analytics, Kindle locations, CFIs, FNV-1a fingerprint, and RAG chunker
- `calibredb.blood` — Calibre `metadata.db` CLI operations on embedded `bsqlite`, safe backups/restore, catalog generation, and FTS5 index/search
- `main.blood` — Unified CLI entrypoint, argument normalization, per-command help, and `inspect`
