# `caliblood` Reader Backend API

Caliblood is a compact native binary that any desktop, mobile, TUI, or web ebook reader frontend (Rust, Tauri, Electron, Flutter, GPUI, Python, Go, Node.js) can invoke via subprocess with structured **JSON** output. `calibredb` uses an embedded pure-Blood SQLite engine and no external `sqlite3` binary.

Supported input formats: **`EPUB 2/3`**, **`KFX` (Ion 1.0)**, **`AZW3 / KF8`**, **`MOBI`** (incl. PalmDOC LZ77 & HUFF/CDIC), **`CBZ`**, **`TXT`**, **`Markdown`**, **`HTML`**.

## Error Envelopes & Exit Codes

When `--json` is supplied on reader commands (`toc`, `chapter`, etc.), runtime/parse errors are emitted to **stderr** as a single JSON line:

```json
{"error":true,"code":"PARSE_ERROR","message":"Failed to parse MOBI/AZW3: book.mobi"}
```

Standard error codes:
- `PARSE_ERROR` — malformed or unreadable container/stream
- `DRM_PROTECTED` — encrypted ebook (unsupported)
- `OUT_OF_RANGE` — chapter index out of bounds
- `IO_ERROR` — file read/write failure
- `BAD_ARG` — missing or invalid CLI arguments

Exit status is `0` on normal CLI completion and non-zero on unhandled I/O or fatal errors.

## 0. `inspect <path> [--json]`

Summarize a book file or a Calibre library in one call.

```powershell
caliblood inspect book.epub --json
caliblood inspect "C:\Users\you\Calibre Library" --json
```

Library response:
```json
{
  "kind": "library",
  "path": "C:\\Users\\you\\Calibre Library",
  "books": 12,
  "authors": 9,
  "tags": 20,
  "series": 2,
  "publishers": 7,
  "formats": 18,
  "format_kinds": 4
}
```

Book responses reuse the format metadata JSON (`epub`/`kfx`/`mobi`) documented below; text files return `kind`, `path`, `bytes`, `lines`, `words`, and unknown binaries return `kind`, `path`, `bytes`.

---

## 1. Metadata — `meta <file> --json`

```powershell
caliblood meta book.epub --json
caliblood meta book.kfx  --json
caliblood meta book.azw3 --json
caliblood meta book.mobi --json
```

### EPUB Response
```json
{
  "format": "epub",
  "version": "3.0",
  "title": "Alice in Wonderland",
  "title_sort": "Alice in Wonderland",
  "authors": ["Lewis Carroll"],
  "author_sort": "",
  "publisher": "Seven Books",
  "pubdate": "2024-09-24T18:30:00+00:00",
  "language": "en",
  "identifier": "ISBN:9783988655851",
  "isbn": "9783988655851",
  "series": "",
  "series_index": "",
  "tags": ["Juvenile Fiction", "Fiction", "Classics"],
  "rating": "",
  "description": "<div>...</div>",
  "cover": "cover1.jpeg",
  "opf_path": "content.opf",
  "chapter_count": 16,
  "toc_count": 13
}
```

### KFX Response
```json
{
  "format": "kfx",
  "version": "2",
  "title": "Alice in Wonderland",
  "authors": ["Lewis Carroll"],
  "publisher": "Seven Books",
  "language": "en",
  "identifier": "BTQOCJ7EDEAwv1dJSYgwloY",
  "description": "<div>...</div>",
  "entities": 222,
  "chapter_count": 12,
  "image_count": 37,
  "paragraph_count": 1049,
  "toc_count": 13
}
```

### AZW3 / MOBI Response
```json
{
  "format": "azw3",
  "title": "Alice in Wonderland",
  "authors": ["Lewis Carroll"],
  "publisher": "Seven Books",
  "pubdate": "2024-09-24T18:30:00+00:00",
  "language": "en",
  "isbn": "9783988655851",
  "tags": ["Juvenile Fiction", "Fiction", "Classics"],
  "description": "...",
  "compression": 2,
  "record_count": 109,
  "image_count": 38
}
```

### Cover Extraction
```powershell
caliblood meta book.epub --get-cover cover.jpg
```

---

## 2. Table of Contents — `toc <file> --json`

```powershell
caliblood toc book.epub --json
caliblood toc book.kfx  --json
caliblood toc book.azw3 --json
caliblood toc book.mobi --json
```

### Response
```json
[
  { "index": 0, "label": "Title page", "href": "OEBPS/Text/001.html" },
  { "index": 1, "label": "CHAPTER I. Down the Rabbit-Hole", "href": "OEBPS/Text/003.html" }
]
```
*(KFX entries omit `href` and return `{ "index", "label" }`.)*

---

## 3. Chapter Content — `chapter <file> <index> [--html|--md|--json]`

```powershell
caliblood chapter book.epub 1 --json
caliblood chapter book.epub 1 --html
caliblood chapter book.epub 1 --md
caliblood chapter book.kfx  1 --json
```

### JSON Response
```json
{
  "index": 1,
  "href": "OEBPS/Text/002.html",
  "format": "epub",
  "content": "..."
}
```
With `--html` (EPUB) you get raw XHTML for WebView rendering; with `--md` you get Markdown; default is plain text.

---

## 4. Full-Text Search — `search <file> <query> --json [--limit N]`

```powershell
caliblood search book.epub "rabbit" --json --limit 20
caliblood search book.kfx  "cheshire" --json
caliblood search book.azw3 "queen" --json
```

### Response
```json
[
  {
    "chapter": 3,
    "offset": 142,
    "snippet": "...watching the White Rabbit hurry by..."
  }
]
```
Case-insensitive ASCII substring search with UTF-8-safe snippet boundaries.

---

## 5. Library Backend — `calibredb`

All commands accept `--with-library <PATH>` (defaults to `CALIBRE_LIBRARY`, then `$USERPROFILE\Calibre Library` / `$HOME/Calibre Library`). Uses the embedded pure-Blood `bsqlite` engine — no external `sqlite3` binary is required.

```powershell
# Machine-readable book list
caliblood calibredb list --with-library "C:\Users\you\Calibre Library" --for-machine

# Search (returns comma-separated book IDs)
caliblood calibredb search "King" --with-library "C:\Users\you\Calibre Library"

# Show / update / embed metadata
caliblood calibredb show_metadata 3
caliblood calibredb set_metadata 3 --title "New Title" --series "Series" --index 1
caliblood calibredb embed_metadata 3

# Add / remove / formats / backup
caliblood calibredb add book.epub --title "Title"
caliblood calibredb add_format 3 book.azw3
caliblood calibredb remove_format 3 AZW3
caliblood calibredb remove 3
caliblood calibredb backup_metadata --all

# Export & integrity
caliblood calibredb export 3 --to-dir "C:\tmp\out"
caliblood calibredb check_library
caliblood calibredb list_categories
```

### `list --for-machine` JSON Schema
```json
[
  {
    "id": 1,
    "title": "Quick Start Guide",
    "authors": "John Schember",
    "series": "",
    "formats": "EPUB",
    "tags": ""
  }
]
```

---

## 6. Format Conversion — `convert`

```powershell
caliblood convert book.kfx  book.epub
caliblood convert book.azw3 book.epub
caliblood convert book.mobi book.epub
caliblood convert book.epub book.txt
caliblood convert book.epub book.md
caliblood convert book.epub book.html
caliblood convert comic.cbz comic.epub --title "Comic"
```

---

## 7. Example Caller Snippets

### Python
```python
import json, subprocess

def get_meta(path: str) -> dict:
    out = subprocess.check_output(["caliblood", "meta", path, "--json"], text=True, encoding="utf-8")
    return json.loads(out)

def search_book(path: str, query: str, limit: int = 20) -> list[dict]:
    out = subprocess.check_output(
        ["caliblood", "search", path, query, "--json", "--limit", str(limit)],
        text=True, encoding="utf-8",
    )
    return json.loads(out)
```

### Node.js / TypeScript
```ts
import { execFileSync } from "node:child_process";

export function getMeta(file: string) {
  return JSON.parse(execFileSync("caliblood", ["meta", file, "--json"], { encoding: "utf8" }));
}

export function getChapter(file: string, index: number, mode: "--html" | "--md" | "--json" = "--json") {
  return execFileSync("caliblood", ["chapter", file, String(index), mode], { encoding: "utf8" });
}
```

---

## Notes & Error Handling
- Diagnostics and errors are written to **stderr**; structured data/JSON is written cleanly to **stdout**.
- DRM-protected `KFX`, `AZW3`, and `MOBI` files are rejected cleanly without crashing.
