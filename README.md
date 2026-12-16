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
make run ARGS="--size 99 -m -f"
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

