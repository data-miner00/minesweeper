# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project context

This is a beginner's C learning project: a CLI Minesweeper game built incrementally, one small concept at a time (2D arrays → structs, `rand()`, recursion, `scanf`, `malloc`, etc.). The user is new to C.

When working in this repo, prefer explaining the relevant C concept and letting the user write the change themselves, then reviewing it, over writing large chunks of code unprompted. Keep changes scoped to the specific step being worked on rather than jumping ahead to later features; a feature that looks missing may be deliberately staged for a later step.

## Build & run

Three build systems build the same two programs from the same sources, and they name the programs differently:

| Build | Console (`main.c`) | ncurses (`main_ncurses.c`) | Output | Warning flags |
|---|---|---|---|---|
| CMake (`CMakeLists.txt`) | `Minesweeper` | `MinesweeperNcurses` | `build/` | none |
| Meson (`meson.build`) | `minesweeper-cli` | `minesweeper` | `builddir/` | `-Wall -Wextra -Wpedantic` |
| Zig (`build.zig`) | `minesweeper-cli` | `minesweeper` | `zig-out/bin/` | `-Wall -Wextra -Wpedantic` |

CMake is the primary build: CI runs only CMake. Because CMake sets no warning flags, compile with Meson or Zig to see warnings.

The repo-root `Makefile` is a command runner over CMake and Meson; run it from the repo root. Pass program arguments through `ARGS`, e.g. `make run ARGS="--size 12 -m 20"`. Zig has its own steps (`zig build --help` lists them: `run`, `run-cli`, `test`, `format`, `format-check`).

Tooling comes from Nix. `shell.nix` (`nix-shell`) provides every tool, including ncurses; `meson`, `ninja` and `zig` are typically only available inside it. `flake.nix` exposes the same shell as `nix develop` and packages the Meson build for `nix build`/`nix run`. Two flake gotchas:
- Flakes only see files git tracks: `git add` a new file before `nix build` can see it.
- The package's `src` fileset lists only `meson.build` and `src/`; add any new file the Meson build reads there too.

Formatting: `make format` / `make format-check` run `clang-format` (per `.clang-format`: LLVM base, 4-space indent, 100 columns) over every `.c`/`.h` outside `build/` and `builddir/`. `zig build format` also formats `build.zig`.

CI (`.github/workflows/ci.yml`, Ubuntu, every push/PR): `make format-check` → CMake configure → build → `ctest`. Formatting runs first, so a formatting violation fails CI before the build.

## Tests

Run the tests with `make test` (CTest) or `zig build test --summary all`. Zig compiles the tests with `gcc` plus ASan/UBSan, since Zig doesn't support ASan. Meson has no tests yet.

Each test executable takes the case name as `argv[1]` and dispatches on it with `strcmp`:
- `tests/test_args.c` is a thin wrapper around `parse_minesweeper_args` that prints `size=%d mines=%d`. Its cases run as subprocesses and pass by regex-matching stdout/stderr, because the parser calls `exit(1)` on bad input, which would kill an in-process test runner.
- `tests/test_board.c` and `tests/test_flood_fill_variants.c` test `board.c` in-process with `assert`; nothing in `board.c` calls `exit()`.

## Architecture

Two frontends share one engine, all under `src/`:
- `board.h`/`board.c`: the **UI-agnostic engine**. It has no I/O by design, so both frontends link it unchanged. New game logic (anything other than rendering or input) belongs here.
- `args.h`/`args.c`: `parse_minesweeper_args(argc, argv)` returns `MinesweeperArgs { int size; int numMines; bool fullscreen; }` (defaults 9, 10, false) from `--size`/`-s`, `--mines`/`-m`, `--fullscreen`/`-f`. On any invalid input (missing or non-numeric value, unknown argument, `size <= 0`, negative mines, `numMines >= size * size`) it prints an error to `stderr` and calls `exit(1)`. The last check exists because `place_mine`'s reroll loop would spin forever once the mines can't fit.
- `cell.h`: `Cell { bool is_mine; int adjacent_count; bool is_revealed; bool is_flagged; }`. Game state is a `size × size` grid of these.
- `coord.h`: `Coord { int row; int col; }`, the element type for the stack/queue flood fills.
- `main.c`: console frontend. It owns `print_board` (`printf`) and a line-based REPL that takes `r`/`f` + row + column, or `q`. `fgets` reads a whole line into `buf`, then `sscanf(buf, " %c %d %d")` parses it, so a bad line can't leave text behind for the next turn. The order of the checks matters: `fgets` returning `NULL` (end of input, e.g. Ctrl-D) must break first, because `buf` keeps the old line and that command would repeat forever; `q` comes before `count != 3`, because a bare `q` fills only one value.
- `main_ncurses.c`: ncurses frontend. It owns `draw_board` (`mvprintw`, with color pairs for counts 1–8, flags and mines) and a `getch()` loop: arrow keys or `hjkl` move, `r` or Enter reveals, `f` toggles a flag (and the "Total flagged" counter), `q` quits.

Design points that span files:
- **Dynamic board size.** Every board function takes `int size` first, then `Cell board[][size]`, because a VLA parameter's dimension can only refer to an earlier parameter. The frontends allocate the board differently on purpose, as a learning contrast: `main.c` uses the heap (`Cell (*board)[size] = malloc(...)`, `free`d at exit) and `main_ncurses.c` uses a stack VLA (`Cell board[size][size]`).
- **The first reveal is always safe.** Setup only calls `init_board`. On the first `r`, the frontend calls `place_mine(size, numMines, row, col, board)`, which never puts a mine on the clicked cell, then `compute_counts` (`adjacent_count` is `-1` on mines). An `isMaterialized`/`is_materialized` flag makes this happen only once.
- **Three flood fills.** `flood_fill` (recursive), `flood_fill_stack` and `flood_fill_queue` (iterative, over `Coord`) are learning variants that must reveal the same cells. The console uses the queue version, ncurses the stack version, and the recursive one is only called from tests. All of them skip revealed and flagged cells, which is what stops the recursion from looping.
- **`--fullscreen`.** ncurses sets `size = LINES`; the console uses a fixed 9. Both ignore `--size` in that mode, and `args.c`'s mine-count check still validates against `args.size`, not the real size.

ncurses frontend details:
- The real terminal cursor (`curs_set(1)` + `move(row, col * 2)`) is the only cursor indicator. The `A_REVERSE` cell highlight in `draw_board` is commented out because it looked worse; `draw_board`'s `cursorRow`/`cursorCol` parameters are left over from it. The loss screen passes `-1, -1` to mean "no cursor".
- The loop condition `is_running && !is_win(...) && !is_lose(...)` is checked before each redraw, so after the loop exits the screen is one reveal out of date. That's why both end screens redraw before printing their message at row `size + 2`: the win screen with a normal draw, the loss screen with `is_reveal_all = true`. The ncurses frontend catches a mine reveal through `is_lose` in that condition, while `main.c` checks `board[row][col].is_mine` right after revealing.
