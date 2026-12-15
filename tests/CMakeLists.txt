add_executable(
  test_args

  test_args.c
  ${CMAKE_SOURCE_DIR}/src/args.c
)

target_include_directories(
  test_args
  PRIVATE ${CMAKE_SOURCE_DIR}/src
)

add_test(NAME args_missing_value COMMAND test_args --size)
set_tests_properties(
  args_missing_value PROPERTIES
  PASS_REGULAR_EXPRESSION "Missing value for --size"
)

add_test(NAME args_garbage_value COMMAND test_args --size abc)
set_tests_properties(
  args_garbage_value PROPERTIES
  PASS_REGULAR_EXPRESSION "Invalid value for --size: abc"
)

add_test(NAME args_trailing_junk COMMAND test_args --size 12abc)
set_tests_properties(
  args_trailing_junk PROPERTIES
  PASS_REGULAR_EXPRESSION "Invalid value for --size: 12abc"
)

add_test(NAME args_valid_value COMMAND test_args --size 12 -m 5)
set_tests_properties(
  args_valid_value PROPERTIES
  PASS_REGULAR_EXPRESSION "size=12 mines=5"
)

add_test(NAME args_invalid_size COMMAND test_args --size -5)
set_tests_properties(
  args_invalid_size PROPERTIES
  PASS_REGULAR_EXPRESSION "Invalid size: -5 \\(must be positive\\)"
)

add_test(NAME args_negative_mines COMMAND test_args -m -3)
set_tests_properties(
  args_negative_mines PROPERTIES
  PASS_REGULAR_EXPRESSION "Invalid mines: -3 \\(must be non-negative\\)"
)

add_test(NAME args_too_many_mines COMMAND test_args --size 3 -m 9)
set_tests_properties(
  args_too_many_mines PROPERTIES
  PASS_REGULAR_EXPRESSION "Too many mines: 9 for a 3x3 board \\(must be less than 9\\)"
)

add_test(NAME args_mines_at_capacity_boundary COMMAND test_args --size 3 -m 8)
set_tests_properties(
  args_mines_at_capacity_boundary PROPERTIES
  PASS_REGULAR_EXPRESSION "size=3 mines=8"
)

add_test(NAME args_unknown_error COMMAND test_args --blah 8)
set_tests_properties(
  args_unknown_error PROPERTIES
  PASS_REGULAR_EXPRESSION "Unknown argument: --blah"
)


# Test board.c
add_executable(
  test_board

  test_board.c
  ${CMAKE_SOURCE_DIR}/src/board.c
)

target_include_directories(
  test_board
  PRIVATE ${CMAKE_SOURCE_DIR}/src
)

add_test(NAME board_init_board COMMAND test_board init_board)
add_test(NAME board_place_mine COMMAND test_board place_mine)
add_test(NAME board_place_mine_excludes_safe_cell COMMAND test_board place_mine_excludes_safe_cell)
add_test(NAME board_compute_counts COMMAND test_board compute_counts)
add_test(NAME board_flood_fill COMMAND test_board flood_fill)
add_test(NAME board_is_win COMMAND test_board is_win)
add_test(NAME board_is_lose COMMAND test_board is_lose)


# Test the educational stack/queue-based flood fill variants against the
# same expected result as board_flood_fill above.
add_executable(
  test_flood_fill_variants

  test_flood_fill_variants.c
  ${CMAKE_SOURCE_DIR}/src/board.c
)

target_include_directories(
  test_flood_fill_variants
  PRIVATE ${CMAKE_SOURCE_DIR}/src
)

add_test(NAME board_flood_fill_stack COMMAND test_flood_fill_variants flood_fill_stack)
add_test(NAME board_flood_fill_queue COMMAND test_flood_fill_variants flood_fill_queue)
