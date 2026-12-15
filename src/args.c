#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "args.h"

static bool parse_int_arg(const char *str, int *out) {
    char *endptr;
    long value = strtol(str, &endptr, 10);

    if (endptr == str || *endptr != '\0') {
        return false;
    }

    *out = (int)value;
    return true;
}

MinesweeperArgs parse_minesweeper_args(int argc, char *argv[]) {
    MinesweeperArgs args = {.size = 9, .numMines = 10, .fullscreen = false};

    for (int i = 1; i < argc; ++i) {
        char *current = argv[i];

        if (strcmp(current, "--size") == 0 || strcmp(current, "-s") == 0) {
            if (argc <= i + 1) {
                fprintf(stderr, "Missing value for %s\n", current);
                exit(1);
            }
            if (!parse_int_arg(argv[i + 1], &args.size)) {
                fprintf(stderr, "Invalid value for %s: %s\n", current, argv[i + 1]);
                exit(1);
            }
            i++;
        } else if (strcmp(current, "--mines") == 0 || strcmp(current, "-m") == 0) {
            if (argc <= i + 1) {
                fprintf(stderr, "Missing value for %s\n", current);
                exit(1);
            }
            if (!parse_int_arg(argv[i + 1], &args.numMines)) {
                fprintf(stderr, "Invalid value for %s: %s\n", current, argv[i + 1]);
                exit(1);
            }
            i++;
        } else if (strcmp(current, "--fullscreen") == 0 || strcmp(current, "-f") == 0) {
            printf("Fullscreen mode enabled\n");
            args.fullscreen = true;
        } else {
            fprintf(stderr, "Unknown argument: %s\n", current);
            exit(1);
        }
    }

    if (args.size <= 0) {
        fprintf(stderr, "Invalid size: %d (must be positive)\n", args.size);
        exit(1);
    }
    if (args.numMines < 0) {
        fprintf(stderr, "Invalid mines: %d (must be non-negative)\n", args.numMines);
        exit(1);
    }
    if (args.numMines >= args.size * args.size) {
        fprintf(stderr, "Too many mines: %d for a %dx%d board (must be less than %d)\n",
                args.numMines, args.size, args.size, args.size * args.size);
        exit(1);
    }

    return args;
}
