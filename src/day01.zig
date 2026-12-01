const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day01.txt");

fn product(items: []u64) u64 {
    var total: u64 = 1;
    for (items) |item| {
        total *= item;
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var it = std.mem.tokenizeScalar(u8, input, '\n');

    var map: std.array_hash_map.Auto(u64, usize) = .empty;

    while (it.next()) |token| {
        const key = try std.fmt.parseInt(u64, token, 10);
        const entry = try map.getOrPutValue(arena, key, 0);
        entry.value_ptr.* += 1;
    }

    const ByCountDesc = struct {
        values: []const usize,
        pub fn lessThan(ctx: @This(), a: usize, b: usize) bool {
            return ctx.values[a] > ctx.values[b];
        }
    };

    map.sort(ByCountDesc{ .values = map.values() });

    const ids = map.keys();
    print("p1: {}\n", .{product(ids[0..3])});
    print("p2: {}\n", .{product(ids[ids.len - 3 ..])});
}
