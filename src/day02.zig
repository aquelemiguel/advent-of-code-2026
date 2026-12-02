const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day02.in");

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var map: std.AutoHashMap(u8, usize) = .init(arena);

    const colors = [_]u8{ 'r', 'o', 'y', 'g', 'b', 'v' };
    for (colors, 0..) |color, i| {
        try map.put(color, i);
    }

    var it: i32 = 0;

    for (input) |token| {
        const next: i32 = @as(i32, @intCast(map.get(token).?)) - @mod(it, 6);
        it += if (next <= 0) 6 + next else next;
    }

    print("p1: {d}\n", .{it});
}
