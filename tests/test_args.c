#include <stdio.h>
#include "args.h"

int main(int argc, char *argv[]) {
    MinesweeperArgs args = parse_minesweeper_args(argc, argv);
    printf("size=%d mines=%d\n", args.size, args.numMines);
    return 0;
}
