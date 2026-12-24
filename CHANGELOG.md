# Changelog

All notable changes to **`caliblood`** will be documented in this file.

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
