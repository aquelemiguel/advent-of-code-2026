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

fn crack(arena: std.mem.Allocator, seed: []const u8, start: u64, len: u64) ![]const u8 {
    var buf: std.ArrayList(u8) = .empty;
    for (start..@intCast(start + len)) |i| {
        try buf.append(arena, charAt(seed, i));
    }
    return buf.items;
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var it = std.mem.tokenizeScalar(u8, input, '\n');

    const seed = std.mem.cutPrefix(u8, it.next().?, "Seed: ").?;
    print("{s}\n", .{seed});

    const raw_start = std.mem.cutPrefix(u8, it.next().?, "Password start: ").?;
    const start = try std.fmt.parseInt(u64, raw_start, 10) - 1;

    const raw_len = std.mem.cutPrefix(u8, it.next().?, "Password length: ").?;
    const len = try std.fmt.parseInt(u64, raw_len, 10);

    const p1 = try crack(arena, seed, start, len);
    const p2 = try crack(arena, seed, start + 100000000000000, len);
    print("p1: {s}\np2: {s}\n", .{ p1, p2 });
}
