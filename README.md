# Tabuleiro de Cartas (Demo)

A single-window desktop card-board application written in **Odin + raylib**. Pick a board
layout, draw cards from shuffled decks into slots by typing a position number, zoom, clear,
swap cards between slots, and manage up to ten simultaneous board instances.

> **Demo notice:** This public repository is a runnable demonstration using custom
> placeholder boards and cards. The original proprietary deck artwork used in production
> sessions is omitted for licensing and trademark reasons; the application code and
> behavior are otherwise identical.

---

## Screenshots

| Board selection | 3-card board (drawing card + multi-board strip) |
|---|---|
| ![Board selection](docs/screenshots/01-selecao-tabuleiro.png) | ![3-card board](docs/screenshots/02-tabuleiro-3-cartas.png) |

| Dual-deck board (*Perguntas e Palavras*) | Card zoom |
|---|---|
| ![Dual-deck board](docs/screenshots/03-perguntas-palavras.png) | ![Card zoom](docs/screenshots/04-zoom-carta.png) |

## Try it without building (Windows)

Download `tabuleiro-de-cartas-demo.exe` from the **Releases** page on the right — it is a
single self-contained executable with all assets embedded (no Odin installation or extra
DLLs/files required).

## What it does

- **Single-window state machine** with full keyboard and mouse parity and event-driven
  rendering (`EnableEventWaiting`) for near-zero idle CPU usage.
- **Image-driven slot detection:** board layouts are not hardcoded — slot positions are
  detected at load time from magenta marker pixels painted directly onto each board PNG.
- **Multi-deck & multi-board support:** boards can own one or multiple independent decks,
  and up to 10 board instances can be open at once.
- **Self-contained single binary:** all assets are embedded at compile time via `#load` and
  `#load_directory`, with card JPEGs decoded and uploaded to the GPU lazily on placement.
- The UI is in Portuguese.

## Requirements & building

Odin `dev-2026-09` or newer, with the vendored raylib (raylib 6.0). No other dependencies.

```
make build     # odin build src/ -vet
make run       # odin run src/ -vet
```

The `-vet` flags are baked into the Makefile rather than remembered per invocation; they
catch shadowing plus unused locals and imports.

To type-check the Windows-only code paths while developing on Linux or macOS:

```
odin check src -target:windows_amd64 -vet
```

Note that cross-*linking* is not supported, so producing the Windows `.exe` requires a
Windows machine.

**If linking fails with `file format not recognized`,** the Odin package was built
without Git LFS and `vendor/raylib/` contains ~130-byte pointer files instead of
libraries. Check with `file /usr/lib/odin/vendor/raylib/linux/*` and replace them with
the real files from the Odin repository at your compiler's commit.

## Controls

Keyboard and mouse are equivalent throughout. Hovering moves a cursor, clicking confirms.
`ESC` never closes the window directly.

**Board selection** — `UP`/`DOWN` or hover to choose, `ENTER` or click to confirm. `ESC`
quits when no board is open yet, otherwise returns to the current board.

**Board** — `LEFT`/`RIGHT` or hover to move between slots.

| Action | Key | Mouse |
|---|---|---|
| Fill an empty slot | `ENTER` | left-click |
| Zoom a filled slot | `ENTER` | left-click |
| Start a swap | `SPACE` | — |
| Clear a slot | `BACKSPACE` | — |
| Quit (asks first) | `ESC` | window close button |

**Choosing a card** — type a number between 1 and the cards remaining, `BACKSPACE` to
correct. `ENTER` or left-click confirms, `ESC` or right-click cancels.

**Swapping** — `LEFT`/`RIGHT` or hover to pick the destination, `SPACE` or left-click to
swap, `ESC` to cancel. Disabled on multi-deck boards (such as *Perguntas e Palavras*),
whose slots draw from different decks.

**Zoom** — `ENTER`, `ESC`, or click anywhere to close.

**Multiple boards** — up to ten at once, shown as a numbered strip along the top.

| Action | Key | Mouse |
|---|---|---|
| Switch board | `1`–`9`, `0` | click its number |
| Add a board | `T` | click `+` |
| Remove current board | `R` | click `−` |

The last remaining board cannot be removed.

## How cards are drawn

Each deck is a shuffled list of card positions that shrinks as it is used. You type a
**position**, not a card number, and that position is removed once drawn. Typing `1`
twice therefore yields two different cards, and the valid range shrinks with every draw.
The counter in the bottom-left shows what is left in each deck.

## Adding a board

Slot positions are read from the image itself, so no coordinates appear in the code.

1. Paint **two single magenta pixels** (`255, 0, 255, 255`) on the board PNG for each
   slot: one at the top-left corner of the card area, one at the bottom-right. The
   loader removes them from the uploaded texture, so they never show. The count must be
   exactly twice the slot count or startup fails with a message saying what it expected.
2. Save it to `assets/background/<Name>.png`.
3. Add the name to the `boardName` enum in `src/typeBoard.odin`, then add its row to each
   of the three tables below it: `boardNameType` (which decides the slot count),
   `boardNameDeckType` (which deck loadout it uses), and `boardDisplayName` (the label
   shown in the menu).
4. Add a `#load` entry for the PNG to `backgroundPaths` in `src/assets.odin`.

Because the tables are indexed by the enum, the compiler will point at each one you
forget. Irregular slot spacing needs no extra work.

## Adding a deck

1. Put the card images in a folder under `assets/cards/`. They must be **baseline** 3-channel
   RGB JPEG, not progressive; re-save with `-interlace none` if needed.
2. Add a `#load_directory` entry in `src/assets.odin`.
3. Add a value to the `DeckType` enum in `src/typeDeck.odin` and a matching case in
   `createDecks`, which names the deck and pairs it with its folder. A board may own more
   than one deck, as the *Perguntas e Palavras* board does.
4. Point a board at it through `boardNameDeckType`.

## Demo assets

```
assets/background/<Name>.png     3 demo boards (2, 3, and 5 slots), with magenta slot markers
assets/cards/Principal/          15 placeholder cards for single-deck boards
assets/cards/Duplo/Perguntas/    10 placeholder question cards
assets/cards/Duplo/Palavras/     10 placeholder word cards
assets/CardBack.jpg              shown in empty slots
assets/CardBackSlim.jpg          the same, for the 2-slot board
assets/fonts/Poppins/            the menu font (SIL OFL)
```

`#load` paths are relative to the source file, so from `src/` they begin with `../assets/`.

## If something goes wrong

A failure to decode a card is fatal and reported rather than ignored. The program writes
`Tabuleiro-Cartas-Error.txt` beside the executable, falling back to the per-user log
directory when that location is not writable, then shows the error on screen with the
path it used and waits for `ENTER`. The message is drawn with raylib's built-in font so
that it works even when loading the bundled assets is what failed.

## Repository layout

Source lives in `src/` as a single package, organised by topic rather than by type.
`type*.odin` files hold a struct together with the free procedures that operate on it.
