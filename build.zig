const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const day = b.option(u8, "day", "Day to run (default 1)") orelse 1;

    const root = b.fmt("src/day{d:0>2}/main.zig", .{day});
    const utils = b.createModule(.{ .root_source_file = b.path("src/utils/root.zig") });

    const mod = b.createModule(.{
        .root_source_file = b.path(root),
        .target = target,
        .optimize = optimize,
        .imports = &.{.{ .name = "utils", .module = utils }},
    });

    if (day == 7) {
        mod.link_libc = true;
        mod.addLibraryPath(.{ .cwd_relative = "/opt/homebrew/lib" });
        mod.linkSystemLibrary("z3", .{});
    }

    const exe = b.addExecutable(.{
        .name = b.fmt("day{d:0>2}", .{day}),
        .root_module = mod,
    });

    const run = b.addRunArtifact(exe);
    b.step("run", "Run the selected day").dependOn(&run.step);
}
