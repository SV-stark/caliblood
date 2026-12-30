# Changelog

All notable changes to **`caliblood`** will be documented in this file.

## [Unreleased] - 2026-12-31

### Changed
- **Blood `0.0.28` migration** — updated all 21 first-party Blood packages in `package.lock` from `v0.0.25` to `v0.0.28` (`c3b7430d145e`), added `.Random` capability for `bsqlite` in `package.blood` and `gui/package.blood`, and added `.Scheduler` to `caliblood` caps in `gui/package.blood`.
- **`poraui` desktop GUI (`gui.blood`, `package.blood`)** — migrated from `BloodHeroUI` `v0.2.0` (`hero.*`, Blood `0.0.25`) to `poraui.core`, `poraui.theme`, and `poraui` pinned to `BloodHeroUI` `main` (`4c28f6d08672aa51364bc53a57b7f9b9f0a903b7`, Blood `0.0.28`), fixed ownership settling `.clone()` calls for interpolated string branches, and rebuilt `caliblood-gui.exe`.
- **Native HTTP/TLS + structured logging (`fetch_meta.blood`, `main.blood`, `workspace.blood`)** — replaced the `curl` subprocess with `http.execute_with_redirects` + `filter_status_ok()` over `http.Client`, wired `tls.awslc.Sys`/`tls.awslc.Live` + `http.DnsLookup` + `http.ClientFetch` + `log.Stderr` in `main()`, replaced `Stdio.eprintln` calls with `std.Log.debug`/`std.Log.warn`, and added transitive `Grant` entries for `http -> schedule` and `http -> tls.io`.
- **CSV/TSV catalog export (`calibredb.blood`)** — switched `cmd_catalog` CSV output to Blood's `csv.write_field` (`csv.Options.rfc4180()`) and added `tsv` export support (`csv.Options.tsv()`).

### Added
- **Pure-Blood PDF support via [`SV-stark/pageblood`](https://github.com/SV-stark/pageblood) (`engine.blood`, `package.blood`)** — added `Format.Pdf`, `PdfBook`, and `BookInner.Pdf` backed by zero-FFI `pageblood` (`b63f8093b45f0658574c417ad9edb13bc4b8aea8`, `41` verified deps), enabling `%PDF-` detection, page refs, outline TOC extraction, and clean dehyphenated text extraction across the unified `Book` API.
- **Platform utilities (`platform.blood`)** — integrated `walk` (`discover_ebooks`, including `.pdf`), `watch` (`wait_for_library_change`), `config` + `toml` (`load_app_config` / `parse_config_toml` with `std.Redacted<str>` for API keys), and `cache` (`TextCache` over `cache.Lru<str, str>`).
- **Property-based fuzz tests (`verify_tests.blood`)** — added 6 `verify.property` tests covering `cfi` round-trip/fuzz, `search_query`, `mobi`, `kfx`, `fb2`, and `pageblood` PDF parsing (total suite now **51/51 passing**).

### Known Issues
- **`ui.desktop` on Windows MSVC** — omitted because Blood `0.0.28`'s `ui.desktop` (`win/desktop_win.c`) fails native linking on MSVC x86 targets (`inline assembly keyword __asm__ is not allowed on MSVC x86 targets`).

## [0.8.0] - 2026-12-27

### Changed
- **First-party Blood packages (`v0.0.25`)** — added `zip`, `xml`, `html`, `regex`, `fuzzy`, `image`, and `md` (plus transitive `ansi`) and updated `bsqlite` from `v0.0.23` to `v0.0.25`.
- **`zip.blood`** — replaced custom ZIP parser/writer internals with Blood's `zip.Archive`, `zip.Options`, and `zip.Method` while preserving the existing `caliblood.zip` API (`ZipArchive`, `ZipBuilder`, `ZipEntry`, `ZipError`).
- **`xml.blood`** — backed `parse` with Blood's streaming `xml.Scanner`, replaced entity decoding with `html.decode_entities` (full WHATWG entity table), and delegated `escape_xml` to `html.escape_text` (−144 lines).
- **`convert.blood`** — replaced the hand-rolled Markdown parser in `markdown_to_epub` with `md.to_html_with(..., md.Options.gfm())` and exported `markdown_to_html` and `markdown_to_ansi`.

### Added
- **Reader extension helpers** (`reader_ext.blood`) — added `regex_is_match`, `regex_find_all`, `fuzzy_rank`, `probe_cover`, and `resize_cover_png` backed by Blood's `regex`, `fuzzy`, and `image` packages.
- **Tests** — added unit tests for `regex`, `fuzzy`, `image` cover probe/resize, and `md` GFM HTML/ANSI rendering.

## [0.7.0] - 2026-12-27

### Added
- **Online metadata fetcher** (`fetch_meta.blood`, `main.blood`) — `caliblood fetch-meta` (aliases: `fetch-ebook-metadata`, `fetch_metadata`) with `fetch-ebook-metadata.exe` CLI parity (`-t/--title`, `-a/--authors`, `-i/--isbn`, `-I/--identifier`, `-o/--opf`, `--json`, `-c/--cover`, `-d/--timeout`, `-p/--allowed-plugin`, `-v/--verbose`). Queries **Google Books** and **Open Library** (ISBN Books + Search APIs) via OS `curl` with automatic fallback, field merging, and HTTPS cover download.
- **Native FB2 reader** (`fb2.blood`, `main.blood`) — FictionBook 2 XML parser with metadata (title, authors, genres, publisher, year, ISBN, description), base64 cover image extraction, chapters, and `toc`/`render`/`tts` support.
- **Direct CBZ comic reader** (`cbz.blood`, `main.blood`) — sorted comic page index, MIME detection, base64 data URI rendering, `toc --json`, and fixed-layout 2-page spread / single-page viewer support.
- **Full EPUB range CFI engine** (`cfi.blood`, `main.blood`) — parser, builder, validator, JSON serializer, and comparator (`caliblood cfi <cfi> [--compare <other>] [--json]`) supporting step indices, assertion IDs, character offsets, and start/end ranges.
- **Low-memory streaming ZIP reader** (`streaming.blood`, `main.blood`) — `caliblood stream-list` and `caliblood stream-entry` read only the EOCD tail, Central Directory, and the single requested entry via `std.sys.Fs.read_at` (`pread`) with CRC-32 verification, never unpacking entire archives into memory.
- **Self-contained interactive HTML reader & TTS/SSML** (`reader_ux.blood`, `main.blood`) — `caliblood render <file> [-o reader.html]` generates a zero-dependency reader for EPUB, FB2, CBZ, KFX, AZW3/MOBI, and optional PDF.js (`.pdf`) featuring paginated multi-column layout, scroll/single/2-page spread modes, RTL & vertical CJK writing mode, live CSS font/margin/theme (Light/Sepia/Dark/Solarized) injection, DOM-range CFI generation, SVG highlight/underline/squiggle overlayer with `localStorage` persistence & JSON export, footnote popups, and Web Speech API TTS; `caliblood tts <file> <chapter> [--ssml]` exports W3C SSML speech markup.
- **Tests** — expanded to **34/34 passing** (added unit tests for `fetch_meta`, `fb2`, `cbz`, `cfi`, and `generate_ssml`).

## [0.6.0] - 2026-12-26

### Added
- **Push/PR CI workflow** (`.github/workflows/ci.yml`) — runs `blood check` and `blood test` across Ubuntu, Windows, and macOS on push and pull requests.
- **`HUFF/CDIC` decompression** (`mobi.blood`) — supports Kindle `HUFF/CDIC` (`compression = 17480`) text decompression with recursion-depth guards.
- **`MOBI`/`AZW3` reader parity** (`mobi.blood`, `main.blood`) — `toc` and `chapter` (`--html`/`--md`/`--json`) now support `MOBI`/`AZW3` alongside `EPUB` and `KFX`, splitting on `<mbp:pagebreak>` and heading tags.
- **PalmDOC LZ77 compression** (`mobi_writer.blood`) — `build_mobi` now emits PalmDOC LZ77-compressed text records (`compression = 2`) for smaller output files, verified by roundtrip test.
- **Incremental `fts_index`** (`calibredb.blood`) — tracks `(book, format, last_modified, title)` in `fts_meta` inside `.caliblood/fts.db` so unchanged books are skipped and deleted entries are pruned automatically.
- **Batch & custom-column `calibredb` commands** (`calibredb.blood`, `main.blood`) — bulk `remove <id1> <id2,...>` in a single transaction, `add_empty`, and `set_custom <id> <label> <value>`.
- **Deeper EPUB `validate`** (`reader_ext.blood`) — checks duplicate manifest IDs (`MANIFEST_DUP_ID`), broken TOC targets (`TOC_BROKEN_HREF`), and ZIP/manifest path-traversal safety (`ZIP_PATH_TRAVERSAL`).
- **JSON error envelopes** (`main.blood`, `API.md`) — structured `{"error":true,"code":"...","message":"..."}` stderr errors on `--json` reader commands and documented error contract.
- **Tests** — expanded to **27/27 passing** (added PalmDOC roundtrip + malformed-input tests for truncated ZIP, PDB, KFX, and XML entities).
- **Embedded pure-Blood SQLite backend** (`calibredb.blood`) — replaced the external `sqlite3` CLI with the `bsqlite` package (all database access now runs in-process in Blood); automatic compatibility rewrite of stock Calibre multi-`WHEN` `CASE` triggers preserves stored trigger bytes in place (pads to original length, no data loss, rejects WAL). No `sqlite3` binary is needed.
- **Safe library writes** — timestamped `metadata.db` snapshots in `<library>/.caliblood-backups/` before every mutation plus `latest.bak`; `restore_database` safety-backs up the current database before restoring and preserves the restored copy; full book/format `remove` including custom-column link tables; trigger-preserving `set_metadata`, `add`, `add_format`, `remove_format`.
- **Calibre search query engine** (`search_query.blood`) — tokenizer/parser/translator supporting free text, field ops, exact/word/comparison matches, quoted phrases, `AND`/`OR`/`NOT`, parentheses, `*` wildcards, and custom columns; 4 unit tests.
- **Expanded `calibredb`** — `list --fields/--offset/--ascending/--descending` multi-sort, `list_formats`, `clone` (recursive library copy), `catalog` (CSV/JSON/BibTeX, stdout or `-o`), `fts_index` / `fts_search` (sidecar `.caliblood/fts.db` FTS5 index over EPUB/MOBI/AZW3/KFX/TXT/MD/HTML; supports phrases, `AND`-joined terms, and `*` prefix terms), `restore_database`, and full `set_metadata` field coverage (authors, tags, languages, rating, pubdate, identifiers, sorts).
- **CLI parity** — global and per-command `--help`, `--version`/`-V`, `--opt=value` normalization, hyphen/underscore command and option aliases, `CALIBRE_LIBRARY` fallback, clean stderr errors.
- **`meta` extensions** — `--to-opf`, `--from-opf`, `--identifiers`, OPF identifier read/write in `epub.blood`, and cover extraction for MOBI/AZW3 (EXTH cover offset) and KFX.
- **Pure-Blood MOBI/AZW3 writer** (`mobi_writer.blood`) — uncompressed PalmDOC/MOBI v6 with MOBI header, EXTH metadata, inline TOC, and cover image; wired into `convert` for EPUB/KFX/MOBI/TXT/MD/HTML → `.mobi`/`.azw3`, with metadata/cover override options; unit test.
- **`polish` extensions** — `--cover`, `--smarten-punctuation` and `--upgrade-book` aliases.
- **`convert` metadata options** — `--tags`, `--language`, `--publisher`, `--isbn`, `--series`, `--index`, `--comments`, `--cover` across supported outputs; KFX output uses metadata overrides and covers.
- **`inspect` command** — summarize a book file or Calibre library in text or JSON.
- **Cross-platform release pipeline** — Linux/macOS/Windows build matrix with combined `SHA256SUMS.txt` and per-platform assets; `install.ps1` and `install.sh` installers with SHA-256 verification; README install section.
- **Tests** — expanded to **22/22 passing** (`search_query`, `mobi_writer`, plus existing suites).

## [0.5.0] - 2026-12-24

### Added
- **Pure-Blood KFX writer & export** (`kfx_writer.blood`) — clean-room Amazon Ion 1.0 binary encoder & KFX v2 `CONT`/`ENTY` container writer supporting `EPUB/TXT/MD → KFX` with metadata, content body, `SYM_NAVIGATION_TOC (389)`, and cover image. Verified readable by both `caliblood` and `ebook-rs`.
- **EPUB validator** (`reader_ext.blood`) — `caliblood validate <file.epub> [--json]` checking `mimetype` ordering/compression/value, OPF required metadata (`dc:title`, `dc:language`, `dc:identifier`), spine & manifest file existence, and TOC presence.
- **HTML/XHTML sanitizer** (`reader_ext.blood`) — `sanitize_html` stripping `<script>`, `<iframe>`, `<object>`, `<embed>`, `<applet>`, inline `on*=` handlers, and `javascript:` URLs.
- **Reader analytics, locations, CFI & fingerprint** (`reader_ext.blood`) — `caliblood analytics <file> [--json]` computing word/char counts, 250 wpm reading time, Kindle-style 128-byte locations, EPUB CFIs, and FNV-1a 64-bit fingerprint.
- **RAG chunker** (`reader_ext.blood`) — `caliblood rag <file> [max_tokens] [--json]` producing token-bounded chunks with chapter index and CFI.
- **Unit tests** — added 3 tests (`kfx writer roundtrip`, `sanitize_html`, `analytics and rag chunking`) — **16/16 passing**.
- **Documentation** — updated `README.md` with `v0.4.0`–`v0.5.0` features, Blood `0.0.22+` compatibility, and new project modules.

## [0.4.0] - 2026-12-24

### Added
- **Reader Backend JSON API** (`api.blood`) — structured `--json` output for `meta` (EPUB/KFX/AZW3/MOBI), `toc` (EPUB/KFX), `chapter` (EPUB/KFX), and `search`.
- **`search <file> <query> [--json] [--limit N]`** — case-insensitive full-text search across `EPUB`, `KFX`, `AZW3`, and `MOBI` books with UTF-8-safe snippet boundaries.
- **`toc <file> [--json]`** — dedicated Table of Contents command for `EPUB` and `KFX`.
- **`chapter <file> <index> [--html|--md|--json]`** — supports plain text, raw XHTML, Markdown, and JSON envelope output on `EPUB` and `KFX`.
- **Documentation** — added [`API.md`](API.md) with full JSON schemas and Python/TypeScript caller examples.
- **Unit tests** — added `json_quote escapes special characters` and `search_text_in_chapter finds case-insensitive matches` (13/13 passing).

## [0.3.0] - 2026-12-24

### Added
- **Pure-Blood `AZW3`/`MOBI` parser** (`mobi.blood`) — PDB header & record table, PalmDOC LZ77 decompressor, DRM detection, MOBI header + Windows-1252/UTF-8 decoding, EXTH metadata (`100` author, `101` publisher, `103` description, `104` ISBN, `105` tags, `106` pubdate, `201` cover offset, `503` title, `524` language), embedded image extraction, and `mobi_to_epub` conversion.
- **KFX real TOC parity** (`kfx.blood`) — parses Amazon KFX `SYM_NAVIGATION_TOC (389)` directly (exact 13/13 TOC match against `ebook-rs` on *Alice in Wonderland* KFX) and skips consecutive printed TOC headings during chapter splitting.
- **`calibredb` write commands** (`calibredb.blood`) — `add`, `remove`, `add_format`, `remove_format`, and `backup_metadata` (`--all`), safely handling Calibre's custom SQLite `title_sort`/`uuid4` triggers inside transactions.
- **Unit test** — added `decompress_palmdoc literal and backreference` (11/11 passing).

## [0.2.0] - 2026-12-24

### Added
- **Pure-Blood KFX parser & Ion 1.0 decoder** (`kfx.blood`) — clean-room Amazon Ion 1.0 binary decoder (VarUInt, Null, Bool, Int, Decimal, Symbol, String, Blob, List/SExp, Struct incl. sorted `0xD1`, Annotated `0xE`), `CONT` container parser, DRM marker detection, doc symbol table parsing, and `ENTY` header stripping.
- **KFX metadata & content extraction** — reads `title`, `author`, `publisher`, `language`, `description`, `ASIN`/`book_id`, `content_list`, and storyline/section fragments.
- **KFX chapter splitting, TOC & media/cover extraction** — groups paragraphs into chapters, generates TOC entries, and extracts raw embedded images (JPEG/PNG/GIF/WebP/BMP) with cover detection.
- **KFX conversions** — `caliblood convert book.kfx out.epub|out.txt|out.md|out.html` and `caliblood meta book.kfx`.
- **Unit test** — added `ion decodes sorted struct 0xD1` (10/10 passing).

## [0.1.0] - 2026-12-24

### Added
- **Pure-Blood ZIP engine** (`zip.blood`) — `STORE` (0) and `DEFLATE` (8) reader/writer using `std.compress.deflate` and `std.hash.crc32`, with EOCD search and Zip-builder helpers.
- **XML/XHTML parser** (`xml.blood`) — lightweight parser handling comments, CDATA, processing instructions, declarations, namespaces, attributes, entity decoding (`&amp;`, `&lt;`, `&gt;`, `&quot;`, `&apos;`, `&nbsp;`, numeric/hex entities), XML escaping, smart punctuation, and `xhtml_to_text` / `xhtml_to_markdown`.
- **EPUB 2/3 engine** (`epub.blood`) — full OPF metadata read/write (including `calibre:*` fields, `opf:scheme="ISBN"` and `ISBN:` / `urn:isbn:` prefixes, EPUB 3 `belongs-to-collection` / `group-position`), TOC parsing (`nav.xhtml` and `toc.ncx`), cover extraction/replacement, EPUB 2 → 3 upgrade, smart punctuation, and `--remove-unused` orphan cleanup.
- **Conversions** (`convert.blood`) — `EPUB ↔ TXT`, `EPUB ↔ Markdown`, `EPUB → HTML`, and `CBZ → EPUB 3`.
- **Calibre library CLI** (`calibredb.blood`) — `list` (with `--search`, `--sort-by`, `--limit`, `--for-machine`), `search`, `show_metadata`, `set_metadata`, `list_categories`, `custom_columns`, `saved_searches`, `check_library`, `export`, and `embed_metadata`.
- **Unified CLI** (`main.blood`) — `calibredb`, `meta`, `polish`, `convert`, `chapter`, and shorthand `<file.epub>`.
- **Unit tests** — 9/9 passing across `zip`, `xml`, `epub`, `convert`, and `calibredb`.
- **Verified** against real-world *Alice in Wonderland* EPUB2/EPUB3 files and a live Calibre `metadata.db` library.
- **Benchmarked** against `ebook-rs` 0.23.1 release binary (~0.88 MB binary, 2.3×–4.8× faster wall-clock conversions).
- Renamed project from `blood_epub` to **`caliblood`**.
