const TestCase = @This();

name: []const u8,
exe: []const u8,
args: []const []const u8 = &.{},
stdout: ?[]const u8 = null,
stderr: ?[]const u8 = null,

pub fn testCases() []const TestCase {
    return &[_]TestCase{
        .{
            .name = "args_missing_value",
            .exe = "test_args",
            .args = &.{"--size"},
            .stderr = "Missing value for --size",
        },
        .{
            .name = "args_garbage_value",
            .exe = "test_args",
            .args = &.{ "--size", "abc" },
            .stderr = "Invalid value for --size: abc",
        },
        .{
            .name = "args_trailing_junk",
            .exe = "test_args",
            .args = &.{ "--size", "12abc" },
            .stderr = "Invalid value for --size: 12abc",
        },
        .{
            .name = "args_valid_value",
            .exe = "test_args",
            .args = &.{ "--size", "12", "-m", "5" },
            .stdout = "size=12 mines=5",
        },
        .{
            .name = "args_invalid_size",
            .exe = "test_args",
            .args = &.{ "--size", "-5" },
            .stderr = "Invalid size: -5 (must be positive)",
        },
        .{
            .name = "args_negative_mines",
            .exe = "test_args",
            .args = &.{ "-m", "-3" },
            .stderr = "Invalid mines: -3 (must be non-negative)",
        },
        .{
            .name = "args_too_many_mines",
            .exe = "test_args",
            .args = &.{ "--size", "3", "-m", "9" },
            .stderr = "Too many mines: 9 for a 3x3 board (must be less than 9)",
        },
        .{
            .name = "args_mines_at_capacity_boundary",
            .exe = "test_args",
            .args = &.{ "--size", "3", "-m", "8" },
            .stdout = "size=3 mines=8",
        },
        .{
            .name = "args_unknown_error",
            .exe = "test_args",
            .args = &.{ "--blah", "8" },
            .stderr = "Unknown argument: --blah",
        },

        // Board
        .{
            .name = "board_init_board",
            .exe = "test_board",
            .args = &.{"init_board"},
        },
        .{
            .name = "board_place_mine",
            .exe = "test_board",
            .args = &.{"place_mine"},
        },
        .{
            .name = "board_place_mine_excludes_safe_cell",
            .exe = "test_board",
            .args = &.{"place_mine_excludes_safe_cell"},
        },
        .{
            .name = "board_compute_counts",
            .exe = "test_board",
            .args = &.{"compute_counts"},
        },
        .{
            .name = "board_flood_fill",
            .exe = "test_board",
            .args = &.{"flood_fill"},
        },
        .{
            .name = "board_is_win",
            .exe = "test_board",
            .args = &.{"is_win"},
        },
        .{
            .name = "board_is_lose",
            .exe = "test_board",
            .args = &.{"is_lose"},
        },

        // Flood Fill Variants
        .{
            .name = "board_flood_fill_stack",
            .exe = "test_flood_fill_variants",
            .args = &.{"flood_fill_stack"},
        },
        .{
            .name = "board_flood_fill_queue",
            .exe = "test_flood_fill_variants",
            .args = &.{"flood_fill_queue"},
        },
    };
}
