<p align="center">
  <img src="./assets/banner.png" alt="caliblood" width="480">
</p>

<h1 align="center">caliblood</h1>

<p align="center"><b>A fast, pure-Blood Calibre-compatible CLI toolkit for EPUB, KFX, AZW3/MOBI, and <code>metadata.db</code> management.</b></p>

<p align="center">
  <a href="https://github.com/SV-stark/caliblood/releases"><img src="https://img.shields.io/github/v/release/SV-stark/caliblood?style=flat&colorA=111111&colorB=c41224&label=release" alt="Release"></a>
  <a href="https://github.com/SV-stark/caliblood/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/SV-stark/caliblood/ci.yml?style=flat&colorA=111111&colorB=c41224&label=CI" alt="CI"></a>
  <a href="https://github.com/anomalyco/blood"><img src="https://img.shields.io/badge/Blood-0.0.28+-c41224?style=flat&colorA=111111&colorB=c41224" alt="Blood 0.0.28+"></a>
  <a href="#capabilities"><img src="https://img.shields.io/badge/SQLite-embedded_bsqlite-c41224?style=flat&colorA=111111&colorB=c41224" alt="Embedded SQLite"></a>
  <a href="#development"><img src="https://img.shields.io/badge/tests-51%2F51_passing-c41224?style=flat&colorA=111111&colorB=c41224" alt="Tests 51/51 passing"></a>
  <a href="#install"><img src="https://img.shields.io/badge/platforms-win_%7C_linux_%7C_macOS-c41224?style=flat&colorA=111111&colorB=c41224" alt="Platforms"></a>
  <a href="#license"><img src="https://img.shields.io/badge/license-MIT-111111?style=flat&colorA=111111&colorB=c41224" alt="MIT License"></a>
</p>

**caliblood** reads, writes, validates, converts, searches, and manages ebooks and Calibre libraries (`metadata.db`) using pure [Blood](https://github.com/anomalyco/blood) — compiling to a single native executable with zero external C libraries and no `sqlite3` binary required. EPUB/ZIP/XML processing, KFX/Ion, MOBI/PalmDOC, and the embedded SQLite engine (`bsqlite`) all run in-process in pure Blood.

<table>
<tr>
<td width="33%" valign="top">
<b>Pure-Blood Core</b><br>
Zero external C libraries or <code>sqlite3</code> CLI. Pure-Blood ZIP, XML/XHTML, Ion 1.0/KFX, PalmDOC/MOBI, and embedded <code>bsqlite</code> SQLite engine.<br>
<a href="#capabilities">Capabilities</a>
</td>
<td width="33%" valign="top">
<b>Fast Native Binary</b><br>
Compiles to a single standalone executable. Benchmarked <b>2.3×–4.8× faster</b> and <b>7.1× smaller</b> than <code>ebook-rs</code> 0.23.1 on v0.5.0.<br>
<a href="#performance">Performance</a>
</td>
<td width="33%" valign="top">
<b>Safe Library Writes</b><br>
Automatic timestamped backups before every mutation, trigger-preserving transactions, <code>restore_database</code>, and sidecar FTS5 full-text search.<br>
<a href="#safety-and-backups">Safety &amp; backups</a>
</td>
</tr>
</table>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#quick-start">Quick Start</a> ·
  <a href="#desktop-gui">Desktop GUI</a> ·
  <a href="#performance">Performance</a> ·
  <a href="#capabilities">Capabilities</a> ·
  <a href="#architecture">Architecture</a> ·
  <a href="#safety-and-backups">Safety</a> ·
  <a href="#development">Development</a> ·
  <a href="#contributing">Contributing</a> ·
  <a href="#license">License</a>
</p>

---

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

The installers resolve the latest GitHub release, download the matching binary plus `SHA256SUMS.txt`, verify SHA-256, and install `caliblood` (`caliblood.exe` on Windows). Pin a version with `--version 0.8.0` (or `-Version 0.8.0` on Windows) and override the repository with `CALIBLOOD_REPO`/`--repo`. Release assets are named `caliblood-windows-x86_64.exe`, `caliblood-linux-x86_64`, and `caliblood-macos-arm64`.

---

## Quick Start

### 1. Inspect metadata & libraries

```powershell
# Inspect EPUB/KFX/AZW3/MOBI metadata & TOC
./caliblood.exe meta book.epub

# Summarize a book file or an entire Calibre library as JSON
./caliblood.exe inspect "C:\Users\you\Calibre Library" --json

# Export or import OPF metadata
./caliblood.exe meta book.epub --to-opf book.opf
./caliblood.exe meta book.epub --from-opf book.opf -o updated.epub
```

### 2. Manage & search a Calibre library

```powershell
# List books (CALIBRE_LIBRARY env var also works)
./caliblood.exe calibredb list --with-library "C:\Users\you\Calibre Library" --fields id,title,authors,formats

# Search with Calibre query syntax
./caliblood.exe calibredb search "author:carroll tags:fantasy" --with-library "C:\Users\you\Calibre Library"

# Build and query the sidecar FTS5 full-text index
./caliblood.exe calibredb fts_index --with-library "C:\Users\you\Calibre Library"
./caliblood.exe calibredb fts_search "white rabbit" --json --with-library "C:\Users\you\Calibre Library"
```

### 3. Convert between ebook formats

```powershell
./caliblood.exe convert book.epub book.mobi --title "My Book" --authors "Me"
./caliblood.exe convert book.epub book.kfx
./caliblood.exe convert book.epub book.md
```

### 4. Validate, analytics & RAG chunking

```powershell
./caliblood.exe validate book.epub
./caliblood.exe analytics book.epub --json
./caliblood.exe rag book.epub 300 --json
```

See [API.md](API.md) for the ebook reader backend JSON API, [USAGE.md](USAGE.md) for the full command reference, and [CHANGELOG.md](CHANGELOG.md) for release notes.

---

## Desktop GUI

<p align="center">
  <img src="./assets/caliblood-logo.png" alt="caliblood desktop logo" width="112">
</p>

`caliblood` includes a native desktop GUI built with **[BloodHeroUI](https://github.com/Porabuild/BloodHeroUI) `v0.2.0`** and `ui.app` (`gui.blood`, entrypoint `caliblood.gui.main`), with the custom multi-size icon (`assets/caliblood.ico`) embedded as PE icon group `1` on Windows for the taskbar, titlebar, Alt-Tab, and Explorer.

- **Library browser:** Auto-loads your Calibre `metadata.db` via embedded `bsqlite`, with live search/filtering by title, author, format, or series.
- **Unified reader:** Opens **EPUB, KFX, AZW3, MOBI, FB2, and CBZ** files directly via `caliblood.engine.Book.open`, with chapter navigation and a collapsible TOC list.
- **Metadata & stats inspector:** Shows selected book metadata, format chips, chapter count, and word count.
- **Theming:** Dark/Light toggle and 7 OKLCH accent presets (`Blood Red`, `Blue`, `Emerald`, `Rose`, `Amber`, `Violet`, `Cyan`).

```powershell
# Run directly
blood run caliblood.gui.main

# Build standalone Windows executable with embedded logo icon
blood build caliblood.gui.main -o caliblood-gui.exe
.\caliblood-gui.exe
```

*(A separate `gui/` workspace member, `caliblood_gui`, is also available in the repository.)*

---

## Performance

Release benchmark against `ebook-rs` `0.23.1` on *Alice in Wonderland* EPUB3 (`956 KB`, `alice.txt` = `145,057 B`), 1 warmup + 5 timed runs:

*Measured on v0.5.0 (before the embedded SQLite engine). On v0.6.0 with embedded `bsqlite` + FTS5 compiled in, the Windows x86-64 release binary is **6.71 MB** (`7,037,440 B`):*

| Metric | `caliblood` | `ebook-rs` | Ratio |
| :--- | ---: | ---: | ---: |
| Binary size | **`900 KB`** | `6.38 MB` | **`7.1× smaller`** |
| `EPUB3 → TXT` (median) | **`57.9 ms`** | `262.1 ms` | **`4.5× faster`** |
| `EPUB3 → MD` (median) | **`72.7 ms`** | `270.1 ms` | **`3.7× faster`** |
| `EPUB3 → HTML` (median) | **`57.4 ms`** | `274.1 ms` | **`4.8× faster`*** |
| `TXT → EPUB` (median) | **`68.5 ms`** | `163.5 ms` | **`2.4× faster`** |
| `MD → EPUB` (median) | **`67.8 ms`** | `157.6 ms` | **`2.3× faster`** |

*\*`ebook-rs` outputs a larger self-contained HTML file (`1.07 MB` vs `192 KB`). Part of `caliblood`'s edge also reflects its focused feature set and lower startup overhead.*

---

## Capabilities

| Subsystem | Supported Features |
| :--- | :--- |
| **`calibredb`** | Manage Calibre `metadata.db` via embedded pure-Blood `bsqlite` (no `sqlite3` CLI needed): `list`, `search`, `show_metadata`, `set_metadata`, `set_custom`, `add`, `add_empty`, `remove` (single or bulk IDs), `add_format`, `remove_format`, `backup_metadata`, `list_categories`, `custom_columns`, `saved_searches`, `check_library`, `export`, `embed_metadata`, `list_formats`, `catalog` (CSV / JSON / BibTeX), `restore_database`, `clone`, incremental `fts_index`, and `fts_search` (sidecar `.caliblood/fts.db` FTS5 index with `fts_meta` change tracking). Calibre search syntax (`title:`, `author:`, `tags:`, `formats:`, `identifiers:`, `rating:>3`, `#custom`, `AND`/`OR`/`NOT`, parentheses, quoted phrases, `=`, `~`, `<`, `>`, `<=`, `>=`, `*` wildcards), multi-column sorting, `--fields`, `--ascending`/`--descending`, `--offset`, `--limit`, and `--for-machine` JSON. |
| **`meta`** | `ebook-meta` parity: read and write full OPF 2/3 metadata (`title`, `title-sort`, `authors`, `author-sort`, `series`, `index`, `tags`, `isbn`, `identifiers`, `publisher`, `pubdate`, `language`, `comments`, `rating`), OPF import/export (`--from-opf`, `--to-opf`), cover extraction (`--get-cover` for EPUB/MOBI/AZW3/KFX), and cover replacement (`--cover`). |
| **`polish`** | `ebook-polish` parity: upgrade EPUB 2 → 3 (`--upgrade-epub3`/`--upgrade-book`), smarten punctuation (`--smarten`/`--smarten-punctuation`), strip unused archive files (`--remove-unused`), and replace covers (`--cover`). |
| **`convert`** | `ebook-convert` core: convert `EPUB/KFX/AZW3/MOBI ↔ TXT / MD / HTML / EPUB / KFX / MOBI / AZW3` and `CBZ → EPUB`, with metadata overrides (`--title`, `--authors`, `--tags`, `--language`, `--publisher`, `--isbn`, `--series`, `--index`, `--comments`, `--cover`). |
| **`kfx` & `kfx_writer`** | Clean-room Amazon Ion 1.0 binary decoder & encoder, KFX (`CONT`/`ENTY`) reader & exporter (interop verified with `ebook-rs`), real `SYM_NAVIGATION_TOC` extraction, chapter grouping, and image/cover extraction. |
| **`mobi` & `mobi_writer`** | Pure-Blood PalmDOC LZ77 & `HUFF/CDIC` decompressor, PDB/MOBI/EXTH metadata, chapter/TOC & image extractor, plus PalmDOC LZ77-compressed MOBI/AZW3 writer with EXTH metadata, inline TOC, and cover image. |
| **`inspect`, `toc`, `chapter` & `search`** | Summarize any supported book file or an entire Calibre library (`inspect --json`). Reader backend commands (`toc`, `chapter`, `search`) with `--json` output across `EPUB`, `KFX`, `AZW3`, and `MOBI`. |
| **`validate`, `analytics` & `rag`** | EPUB structural & metadata validator (`--json`); word/char counts, reading time (250 wpm), Kindle-style 128-byte locations, EPUB CFIs, and FNV-1a fingerprint (`--json`); token-bounded RAG chunker with chapter index & CFIs (`--json`). |
| **CLI Parity** | `--version`/`-V`, global and per-command `--help`, `--opt=value` syntax, hyphen/underscore aliases (`list-formats` = `list_formats`), `CALIBRE_LIBRARY` environment fallback, and clean stderr errors. |

---

## Architecture

<details>
<summary><b>Module layout (13 source files)</b></summary>

<br>

| File | Responsibility |
| :--- | :--- |
| `zip.blood` | ZIP reader/writer (`STORE` & `DEFLATE` via `std.compress.deflate` + CRC-32 verification) |
| `xml.blood` | XML/XHTML parser, entity decoder, XML escaper, smart punctuation, HTML → text/Markdown |
| `epub.blood` | EPUB 2/3 OPF metadata reader/writer, TOC (`nav.xhtml` & `toc.ncx`), cover handling, polish repackager |
| `convert.blood` | `EPUB ↔ TXT / MD / HTML`, `KFX / AZW3 / MOBI → EPUB`, and `CBZ → EPUB` |
| `kfx.blood` | Clean-room Amazon Ion 1.0 decoder, KFX `CONT`/`ENTY` parser, real `SYM_NAVIGATION_TOC` extraction, chapter grouping, and media/cover extraction |
| `kfx_writer.blood` | Clean-room Amazon Ion 1.0 binary encoder & KFX v2 `CONT`/`ENTY` exporter |
| `mobi.blood` | Pure-Blood PDB/PalmDOC LZ77/MOBI/EXTH parser for `.azw3` and `.mobi` with image extraction |
| `mobi_writer.blood` | Pure-Blood uncompressed MOBI/AZW3 writer with EXTH metadata, inline TOC, and cover record |
| `search_query.blood` | Calibre search query tokenizer/parser and SQLite `WHERE`-clause translator (boolean logic, field ops, custom columns) |
| `api.blood` | JSON serializers (`meta`, `toc`, `chapter`, `search`) and case-insensitive full-text search |
| `reader_ext.blood` | EPUB validator, HTML/XHTML sanitizer, analytics, Kindle locations, CFIs, FNV-1a fingerprint, and RAG chunker |
| `calibredb.blood` | Calibre `metadata.db` CLI operations on embedded `bsqlite`, safe backups/restore, `csv` catalog export (CSV/TSV/JSON/BibTeX), and FTS5 index/search |
| `platform.blood` | Blood `0.0.28` platform helpers: `walk` ebook discovery, `watch` library change waiter, `config`/`toml` layered config loader (`std.Redacted`), and `cache.Lru` `TextCache` |
| `verify_tests.blood` | Property-based parser fuzz tests powered by `verify` (`cfi`, `search_query`, `mobi`, `kfx`, `fb2`, and `pageblood` PDF) |
| `main.blood` | Unified CLI entrypoint, argument normalization, per-command help, and `inspect` |

</details>

---

## Safety and Backups

- **Pure Blood, no external `sqlite3` CLI:** Database access runs in-process through the `bsqlite` package with automatic compatibility rewriting for stock Calibre multi-`WHEN` `CASE` triggers (preserving stored trigger bytes in place and rejecting WAL databases).
- **Automatic backups before every mutation:** Timestamped `metadata.db` snapshots are written to `<library>/.caliblood-backups/` (plus `latest.bak`) before writes, and `restore_database` backs up the current database before restoring.
- **Trigger-preserving transactions:** Write commands (`set_metadata`, `add`, `add_format`, `remove_format`, `remove`) update link tables and triggers safely inside transactions.

---

## Development

Requires **Blood `0.0.28`+** and **LLVM `18`+** (`clang`, `lld-link`, `LLVM-C.dll`; Linux needs Clang `16`+). No external `sqlite3` binary is required — `metadata.db` access is compiled in via the pure-Blood `bsqlite` package, PDF parsing/text extraction uses pure-Blood [`pageblood`](https://github.com/SV-stark/pageblood), and the desktop GUI uses `poraui` (`BloodHeroUI` `main` targeting Blood `0.0.28`).

```powershell
blood check --offline
blood test --offline
blood build --release -o caliblood.exe
blood build caliblood.gui.main -o caliblood-gui.exe --offline
```

The test suite (**`51/51` passing**) covers ZIP, XML, EPUB 2/3, PDF (`pageblood`), conversions, KFX/Ion 1.0 roundtrips, PalmDOC LZ77 compress/decompress & MOBI writer roundtrips, `search_query`, `api` JSON escaping & search, HTML sanitization, analytics, RAG chunking, `platform` (`cache`/`toml`/ebook discovery), `verify` property-based fuzz tests, malformed-input handling (truncated ZIP/PDB/KFX & XML entities), and `calibredb`.

---

## Contributing

Contributions are welcome! To keep the toolkit small, fast, and self-contained:

1. **Pure Blood core:** Keep `caliblood` free of external C libraries and avoid shell-outs to `sqlite3`.
2. **Verify before opening a PR:** Run `blood check` and `blood test`.
3. **Include focused tests:** Add unit tests alongside new features or bug fixes.
4. **Keep commits focused:** One logical change per PR, and update [`CHANGELOG.md`](CHANGELOG.md) for user-visible changes.

By submitting a pull request, you agree that your contribution will be licensed under the same [MIT License](LICENSE) that covers this project.

---

## License

MIT © [SV-stark](https://github.com/SV-stark). See [LICENSE](LICENSE) for details.
