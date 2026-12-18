# Minesweeper

Simple Minesweeper.

## Build & Run

1. Build all

```
make build
```

2. Minesweeper CLI

```
make run
make run ARGS="--size 99 -m 20 -f"
```

3. Minesweeper TUI

```
make rn
make rn ARGS="--size 99 -m 20 -f"
```

4. Test

```
make test
```

5. Format

```
make format
```

### With Zig

```
nix-shell
zig build run
zig build format
zig build hello # for fun
zig build test --summary all
```

### With Meson

```
nix-shell
meson setup builddir
meson compile -C builddir
./builddir/minesweeper
./builddir/minesweeper-cli
```

Or

```
nix-shell
make clean && make run-meson
make clean && make run-meson-cli
```

### With Nix flakes

```
nix run       # build and start the game
nix build     # build only; the game lands in ./result/bin/minesweeper
nix develop   # dev shell, same tools as nix-shell
```

## References

- [Zig](https://ziglang.org/)
- [Meson](https://mesonbuild.com/index.html)

