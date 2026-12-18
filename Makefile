# basically a command runner
.PHONY: build run run-ncurses rn test format format-check build-meson run-meson run-meson-cli clean

build: build/Makefile
	cmake --build build

build/Makefile:
	cmake -S . -B build

run: build
	./build/Minesweeper $(ARGS)

run-ncurses: build
	./build/MinesweeperNcurses $(ARGS)

rn: run-ncurses

test: build
	cd build && ctest --output-on-failure

format:
	find . \( -path ./build -o -path ./builddir \) -prune -o \( -name '*.c' -o -name '*.h' \) -print | xargs clang-format -i

format-check:
	find . \( -path ./build -o -path ./builddir \) -prune -o \( -name '*.c' -o -name '*.h' \) -print | xargs clang-format --dry-run --Werror

clean:
	@rm -rf build builddir

builddir/build.ninja:
	meson setup builddir

build-meson: builddir/build.ninja
	meson compile -C builddir

run-meson: build-meson
	./builddir/minesweeper

run-meson-cli: build-meson
	./builddir/minesweeper-cli

