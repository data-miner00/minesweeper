#ifndef ARGS_H
#define ARGS_H
#include <stdbool.h>

typedef struct {
    int size;
    int numMines;
    bool fullscreen;
} MinesweeperArgs;

MinesweeperArgs parse_minesweeper_args(int argc, char *argv[]);

#endif // ARGS_H
