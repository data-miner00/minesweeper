const std = @import("std");
const TestCase = @import("zig/TestCase.zig");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const sharedLibrary = configureSharedMod(b, target, optimize);

    configureTui(b, target, optimize, sharedLibrary);
    configureCli(b, target, optimize, sharedLibrary);
    configureTesting(b);
    configureFormatting(b);

    std.debug.print("this line run regardless, before the actual build even runs\n", .{});
}

pub fn configureSharedMod(b: *std.Build, target: std.Build.ResolvedTarget, optimize: std.builtin.OptimizeMode) *std.Build.Step.Compile {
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

    return sharedLibrary;
}

pub fn configureTui(b: *std.Build, target: std.Build.ResolvedTarget, optimize: std.builtin.OptimizeMode, sharedLibrary: *std.Build.Step.Compile) void {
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
}

pub fn configureCli(b: *std.Build, target: std.Build.ResolvedTarget, optimize: std.builtin.OptimizeMode, sharedLibrary: *std.Build.Step.Compile) void {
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
}

pub fn configureTesting(b: *std.Build) void {
    // Compile with gcc as zig does not support ASAN yet
    const testFiles = [_][]const u8{
        "tests/test_args.c",
        "tests/test_board.c",
        "tests/test_flood_fill_variants.c",
    };

    const testStep = b.step("test", "Run tests");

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

        const testCases = TestCase.testCases();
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
}

pub fn configureFormatting(b: *std.Build) void {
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
}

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

const zigFiles = [_][]const u8{ "build.zig", "zig/TestCase.zig" };

const cFlags = [_][]const u8{
    "-std=gnu17",
    "-Wall",
    "-Wextra",
    "-Wpedantic",
};
