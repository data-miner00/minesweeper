const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const logicFiles = [_][]const u8{
        "src/args.c",
        "src/board.c",
    };

    const frontendFiles = [_][]const u8{
        "src/main.c",
        "src/main_ncurses.c",
    };

    const cHeaderFiles = [_][]const u8{
        "src/args.h",
        "src/board.h",
        "src/cell.h",
        "src/coord.h",
    };

    const zigFiles = [_][]const u8{"build.zig"};

    const cFlags = [_][]const u8{
        "-std=gnu17",
        "-Wall",
        "-Wextra",
        "-Wpedantic",
    };

    const sharedMod = b.createModule(.{
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });

    sharedMod.addCSourceFiles(.{
        .files = &logicFiles,
        .flags = &cFlags,
    });

    const sharedLibrary = b.addLibrary(.{
        .name = "shared",
        .root_module = sharedMod,
    });

    // ncurses
    const mod = b.createModule(.{
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });

    const exe = b.addExecutable(.{
        .name = "minesweeper",
        .root_module = mod,
    });

    mod.linkLibrary(sharedLibrary);

    mod.addCSourceFile(.{ .file = b.path("src/main_ncurses.c"), .flags = &cFlags });

    mod.linkSystemLibrary("ncurses", .{});

    b.installArtifact(exe);

    const runCmd = b.addRunArtifact(exe);

    runCmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        runCmd.addArgs(args);
    }

    const runStep = b.step("run", "Run the app");
    runStep.dependOn(&runCmd.step);

    const hello = b.addSystemCommand(&.{ "echo", "hello", "world" });
    const helloStep = b.step("hello", "Print hello world");
    helloStep.dependOn(&hello.step);

    // Cli
    const cliMod = b.createModule(.{
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });

    const cliExe = b.addExecutable(.{
        .name = "minesweeper-cli",
        .root_module = cliMod,
    });

    cliMod.linkLibrary(sharedLibrary);

    cliMod.addCSourceFile(.{ .file = b.path("src/main.c"), .flags = &cFlags });

    b.installArtifact(cliExe);

    const runCliCmd = b.addRunArtifact(cliExe);

    runCliCmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        runCliCmd.addArgs(args);
    }

    const runCliStep = b.step("run-cli", "Run the app");
    runCliStep.dependOn(&runCliCmd.step);

    // Testing, compile with gcc as zig does not support ASAN yet
    const testFiles = [_][]const u8{
        "tests/test_args.c",
        "tests/test_board.c",
        "tests/test_flood_fill_variants.c",
    };

    const testStep = b.step("test", "Run tests");

    const TestCase = struct {
        name: []const u8,
        exe: []const u8,
        args: []const []const u8 = &.{},
        stdout: ?[]const u8 = null,
        stderr: ?[]const u8 = null,
    };

    const testCases = [_]TestCase{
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

    for (testFiles) |testFile| {
        const name = std.fs.path.stem(testFile);
        const compileTest = b.addSystemCommand(&.{
            "gcc",
            "-std=gnu17",
            "-Wall",
            "-Wextra",
            "-Wpedantic",
            "-g",
            "-fsanitize=address,undefined",
            "-fno-sanitize-recover=all",
        });
        compileTest.setName(b.fmt("compile {s}", .{name}));
        compileTest.addPrefixedDirectoryArg("-I", b.path("src"));
        compileTest.addFileArg(b.path(testFile));
        for (logicFiles) |logicFile| {
            compileTest.addFileArg(b.path(logicFile));
        }

        for (cHeaderFiles) |headerFile| {
            compileTest.addFileInput(b.path(headerFile));
        }
        compileTest.addArg("-o");

        const testExe = compileTest.addOutputFileArg(name);

        for (testCases) |testCase| {
            if (!std.mem.eql(u8, testCase.exe, name)) continue;

            const runTest = std.Build.Step.Run.create(b, b.fmt("run {s}", .{testCase.name}));
            runTest.addFileArg(testExe);
            runTest.addArgs(testCase.args);

            if (testCase.stdout) |expected| {
                runTest.expectStdOutMatch(expected);
            } else if (testCase.stderr) |expected| {
                runTest.expectStdErrMatch(expected);
            } else {
                runTest.expectExitCode(0);
            }

            // uncache like CTest
            runTest.has_side_effects = true;

            testStep.dependOn(&runTest.step);
        }
    }

    // Format
    const cSourceFiles = logicFiles ++ frontendFiles;

    const formatZig = b.addFmt(.{
        .paths = &zigFiles,
        .check = false, // we want inplace format
    });

    const formatC = b.addSystemCommand(&.{ "clang-format", "-i" });
    formatC.addArgs(&cSourceFiles);
    formatC.addArgs(&cHeaderFiles);
    const formatStep = b.step("format", "Format the source code");
    formatStep.dependOn(&formatZig.step);
    formatStep.dependOn(&formatC.step);

    const formatZigCheck = b.addFmt(.{
        .paths = &zigFiles,
        .check = true, // we want to check format
    });

    const formatCCheck = b.addSystemCommand(&.{ "clang-format", "--dry-run", "--Werror" });
    formatCCheck.addArgs(&cSourceFiles);
    formatCCheck.addArgs(&cHeaderFiles);
    const formatCheckStep = b.step("format-check", "Check the source code format");
    formatCheckStep.dependOn(&formatZigCheck.step);
    formatCheckStep.dependOn(&formatCCheck.step);

    // std.debug.print("build complete\n", .{});
}
