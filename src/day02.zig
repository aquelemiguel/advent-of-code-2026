const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day02.in");

fn distance(map: *const std.AutoHashMap(u8, usize), sequence: []const u8) i32 {
    var it: i32 = 0;

    for (sequence) |token| {
        const next: i32 = @as(i32, @intCast(map.get(token).?)) - @mod(it, 6);
        it += if (next <= 0) 6 + next else next;
    }
    return it;
}

const Context = struct {
    map: *const std.AutoHashMap(u8, usize),
};

fn lessThan(ctx: Context, lhs: u8, rhs: u8) bool {
    if (lhs == rhs) return false;
    if (lhs == 'r') return true;
    if (rhs == 'r') return false;

    const rank_lhs = ctx.map.get(lhs) orelse 0;
    const rank_rhs = ctx.map.get(rhs) orelse 0;

    if (rank_lhs != rank_rhs) return rank_lhs > rank_rhs;
    return lhs > rhs;
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var map: std.AutoHashMap(u8, usize) = .init(arena);

    const colors = [_]u8{ 'r', 'o', 'y', 'g', 'b', 'v' };
    for (colors, 0..) |color, i| {
        try map.put(color, i);
    }

    const p1 = distance(&map, input);
    print("p1: {d}\n", .{p1});

    const buf = try arena.dupe(u8, input);
    std.mem.sort(u8, buf, Context{ .map = &map }, lessThan);

    const p2 = distance(&map, buf);
    print("p2: {d}\n", .{p2});
}
