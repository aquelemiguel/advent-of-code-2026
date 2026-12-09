const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day08.in");
const p2_offset = 100_000_000_000_000;

fn charAt(seed: []const u8, index: u64) u8 {
    var i = index;
    while (i >= seed.len) {
        const n = i - seed.len;
        const tn: u64 = (std.math.sqrt(n * 8 + 1) - 1) / 2;
        const offset = n - tn * (tn + 1) / 2;
        i = 2 * tn - offset;
    }
    return seed[i];
}

fn crack(arena: std.mem.Allocator, seed: []const u8, start: u64, len: u64) ![]u8 {
    const out = try arena.alloc(u8, len);
    for (out, 0..) |*c, i| c.* = charAt(seed, start + i);
    return out;
}

fn parse(it: *std.mem.TokenIterator(u8, .scalar), prefix: []const u8) []const u8 {
    const str = it.next().?;
    return std.mem.cutPrefix(u8, str, prefix).?;
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var it = std.mem.tokenizeScalar(u8, input, '\n');

    const seed = parse(&it, "Seed: ");
    const start = try std.fmt.parseInt(u64, parse(&it, "Password start: "), 10) - 1;
    const len = try std.fmt.parseInt(u64, parse(&it, "Password length: "), 10);

    print("p1: {s}\np2: {s}\n", .{
        try crack(arena, seed, start, len),
        try crack(arena, seed, start + p2_offset, len),
    });
}
