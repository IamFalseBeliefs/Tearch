# Tearch

**Tagline:** A terminal-native web search and browsing engine.

Written and developed by **Rose Development Technology Studio**.

Tearch is a Bash-only terminal UI for searching the web (via DuckDuckGo HTML — no API keys), opening results in a readable pager, following links, downloading files, and managing bookmarks and history — designed for **keyboard-only** use with optional **fzf** integration.

```
╭──────────────────────────────────────────────────────────────╮
║  TEARCH  ·  Terminal-native web search  ·  v1.x              ║
╰──────────────────────────────────────────────────────────────╯
```

## How to use Tearch

1. **Install** — From this folder:

   ```bash
   cd tearch
   chmod +x install.sh uninstall.sh
   ./install.sh
   ```

   The installer copies the `tearch` command to `~/.local/bin/tearch` and creates config and data files under XDG paths.

2. **Put it on your PATH** — If `tearch` is not found, add this to `~/.bashrc` or `~/.zshrc`, then open a new terminal:

   ```bash
   export PATH="$HOME/.local/bin:$PATH"
   ```

3. **Run a search** — Start interactive mode or pass a query on the command line:

   ```bash
   tearch                     # Prompts for a query
   tearch "your search query" # Runs the search immediately
   ```

4. **Pick a result** — Use ↑/↓ or type a number (or use **fzf** if installed). Confirm with **Enter** to open the **result card** for that hit.

5. **Result card** — From here you can:

   - **Enter** or **o** — Open the page in the **terminal reader** (HTML rendered as text; **no JavaScript**).
   - **O** — Open the same URL in your **system browser** (full web; JS works).
   - **d** — **Download** this result URL.
   - **c** — Copy URL · **s** — Bookmark · **/** — New search · **h** — History · **b** — Back · **q** — Quit · **?** — Help.

6. **Inside the reader** — After the text loads, you page through **less**. Press **q** to leave the pager **first**, then:

   - **w** — Download the **current page** URL (avoid **d** here — **less** uses **d** to scroll).
   - **k** — Pick a **link** on the page to download.
   - **o** or **Enter** — Pick a **link** to open again in the terminal reader.
   - **O** — Open the **current page** in your system browser.

7. **Bookmarks & history** — From the shell:

   ```bash
   tearch --bookmarks
   tearch --history
   tearch --clear-history
   ```

See **Configuration** and **Quick reference** below for flags and config keys.

## Features

- **Polished terminal UI:** ANSI colors (disable via config), banners, boxed result cards, shortcut hints.
- **Privacy-friendly search:** DuckDuckGo HTML / lite endpoints via `curl` — no paid APIs or keys.
- **Keyboard-first:** Arrow keys / numbers to choose; `fzf` when installed; numbered fallback menus.
- **Browse in-terminal:** Fetch HTML, convert with `lynx`, `w3m`, or `pandoc`, fall back to tag stripping; page through `less`; extract and follow links with history-friendly navigation.
- **Downloads:** `wget` or `curl`, redirects respected, filename preservation, overwrite confirmation, custom folder.
- **Bookmarks & history:** TSV storage under XDG paths; list, open, delete bookmarks; clear history with confirmation.
- **Graceful degradation:** Missing optional tools show warnings but do not crash the script.

## Quick install (Linux / macOS)

```bash
cd tearch
chmod +x install.sh uninstall.sh
./install.sh
```

The installer:

- Detects **Arch** (`pacman`), **Debian/Ubuntu** (`apt`), **Fedora** (`dnf`), or **macOS** (`brew`) where possible.
- Asks before installing missing packages.
- Installs the CLI to `~/.local/bin/tearch`.
- Creates `~/.config/tearch/config`, `~/.local/share/tearch/history.tsv`, `~/.local/share/tearch/bookmarks.tsv`, and `~/.local/share/tearch/downloads/`.
- Warns if `~/.local/bin` is not on `PATH`.
- Verifies with `tearch --version`.

## Uninstall

```bash
chmod +x uninstall.sh
./uninstall.sh
```

Removes `~/.local/bin/tearch` and optionally deletes config/data directories.

## CLI reference

```bash
tearch                       # Interactive — prompts for a query
tearch "your search query"   # Search immediately
tearch --help
tearch --version
tearch --bookmarks           # List bookmarks; optional open/delete flow
tearch --history             # Show recent history; optional open URL
tearch --clear-history       # Prompts before clearing
tearch --config              # Prints config path; optional $EDITOR
tearch --delete-bookmark     # Interactive removal
```

### Keyboard — search & result card

| Key | Action |
|-----|--------|
| ↑ / ↓ or digits | Move / choose (with `fzf` or numbered menus) |
| Enter | Confirm selection → opens **result card** for that hit |
| Esc or `b` | Back |
| `q` | Quit |
| `/` | New search (supported via `fzf --expect` on results) |
| `o` | Open in terminal reader |
| `O` | Open in system browser (`xdg-open` / `open`) |
| `d` | Download **this result** URL |
| `c` | Copy URL to clipboard (`wl-copy`, `xclip`, `xsel`, `pbcopy`) |
| `s` | Save bookmark |
| `h` | History viewer |
| `?` | Help screen |

When `fzf` is not installed, numbered menus include prompts for `/`, `h`, `?`, `b`, `q` where applicable.

### Keyboard — after leaving the reader pager (`q` from `less`)

| Key | Action |
|-----|--------|
| `w` | Download **current page** URL |
| `k` | Pick a **link** from the page to download |
| `o` / Enter | Pick a **link** to open in the terminal reader |
| `O` | Open **current page** in system browser |

Do not use **`d`** for download while still inside **less** — **less** binds **`d`** to scroll.

## Configuration

File: `~/.config/tearch/config` (shell-style `KEY=value` lines).

| Key | Meaning |
|-----|---------|
| `SEARCH_PROVIDER` | Currently informational (`duckduckgo`). |
| `USER_AGENT` | HTTP User-Agent string. |
| `RESULTS_LIMIT` | Max results (integer). |
| `DOWNLOAD_DIR` | Default download directory. |
| `DEFAULT_READER` | Prefer `lynx` or `w3m` for HTML→text. |
| `USE_FZF` | `true` / `false`. |
| `COLOR` | `true` / `false` — disable ANSI colors. |
| `OPEN_BROWSER_CMD` | `xdg-open` on Linux, often `open` on macOS. |

## Dependencies

**Strongly recommended**

- `bash`, `curl`, `jq`, `sed`, `awk`, `grep`, `less`, `fzf`, `wget`
- `lynx` **or** `w3m` for readable HTML rendering
- `xdg-utils` (`xdg-open`) on Linux; `open` on macOS
- Clipboard: `wl-clipboard`, `xclip`, or `xsel` (Linux); `pbcopy` (macOS)

**Optional**

- `pandoc` — richer HTML→text conversion when primary readers fail

The installer attempts to install these per distro; if installation fails, Tearch continues but related features may be limited.

## Troubleshooting

- **JavaScript / interactive pages don’t work:** The terminal reader uses `curl` + HTML-to-text (lynx/w3m/etc.). There is **no browser engine** — JavaScript does not execute. After you leave the pager (`q`), press **`O`** to open the same URL in your **system browser** where JS runs.
- **`~/.local/bin` not found:** Add `export PATH="$HOME/.local/bin:$PATH"` to `~/.bashrc` / `~/.zshrc`.
- **No search results:** DuckDuckGo occasionally changes HTML; the script falls back to the lite endpoint. Check connectivity and try another query.
- **Blank reader output:** Install `lynx` or `w3m`; verify `curl` can fetch the URL.
- **Clipboard copy fails:** Install a clipboard helper listed above.
- **Browser open fails on Linux:** Install `xdg-utils` or set `OPEN_BROWSER_CMD` to a valid launcher.

## Search provider notes

Tearch scrapes **DuckDuckGo’s public HTML endpoints**. This may break if their markup changes, may rate-limit aggressive use, and is intended for personal interactive use — not for bulk automated scraping. Respect DuckDuckGo’s terms of service and your local laws.

## License & credits

MIT (script comments refer to SPDX-License-Identifier: MIT).

Written and developed by **Rose Development Technology Studio**.
