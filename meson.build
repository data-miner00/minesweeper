project('minesweeper', 'c',
  version: '1.0.0',
  default_options: [
    'warning_level=3', # default is 1 (-Wall), 2 (-Wall -Wextra), 3 (-Wall -Wextra -Wpedantic)
    'buildtype=release',
    'c_std=gnu17'
  ]
)

curses_dep = dependency('curses')

executable('minesweeper',
  'src/main_ncurses.c',
  'src/board.c',
  'src/args.c',
  dependencies: curses_dep,
  install: true)

# CLI
executable('minesweeper-cli',
  'src/main.c',
  'src/board.c',
  'src/args.c',
  install: true)
