const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day08.in");

fn charAt(seed: []const u8, index: u64) u8 {
    var i = index;
    while (i >= seed.len) {
        const n = i - seed.len;
        const k: u64 = (std.math.sqrt(n * 8 + 1) - 1) / 2;
        const j = n - k * (k + 1) / 2;
        i = 2 * k - j;
    }
    return seed[i];
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var it = std.mem.tokenizeScalar(u8, input, '\n');

    const seed = std.mem.cutPrefix(u8, it.next().?, "Seed: ").?;
    print("{s}\n", .{seed});

    const pw_start = try std.fmt.parseInt(
        u64,
        std.mem.cutPrefix(u8, it.next().?, "Password start: ").?,
        10,
    ) - 1;

    const pw_length = try std.fmt.parseInt(
        u64,
        std.mem.cutPrefix(u8, it.next().?, "Password length: ").?,
        10,
    );

    var buf: std.ArrayList(u8) = .empty;
    for (pw_start..@intCast(pw_start + pw_length)) |i| {
        try buf.append(arena, charAt(seed, i));
    }

    print("p1: {s}\n", .{buf.items});
}
