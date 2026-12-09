const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day09.in");

// const base_print_times = [_]struct { char: u8, cost: u64 }{
//     .{ .char = '|', .cost = 2 },
//     .{ .char = '-', .cost = 3 },
//     .{ .char = 'F', .cost = 5 },
//     .{ .char = '7', .cost = 7 },
//     .{ .char = 'L', .cost = 11 },
//     .{ .char = 'J', .cost = 13 },
// };

const L: u4 = 0b0001;
const R: u4 = 0b0010;
const U: u4 = 0b0100;
const D: u4 = 0b1000;

const Tile = struct { char: u8, mask: u4, cost: u64 };
const tiles = [_]Tile{
    .{ .char = '|', .mask = U | D, .cost = 2 },
    .{ .char = '-', .mask = L | R, .cost = 3 },
    .{ .char = 'F', .mask = R | D, .cost = 5 },
    .{ .char = '7', .mask = L | D, .cost = 7 },
    .{ .char = 'L', .mask = U | R, .cost = 11 },
    .{ .char = 'J', .mask = U | L, .cost = 13 },
};

fn getMask(items: []u8, n: usize, idx: usize) u4 {
    const row = idx / n;
    const col = idx % n;

    const left: u4 = if (col == 0) 0 else switch (items[idx - 1]) {
        '#', '|', '7', 'J' => 0,
        else => L,
    };
    const right: u4 = if (col + 1 >= n) 0 else switch (items[idx + 1]) {
        '#', '|', 'F', 'L' => 0,
        else => R,
    };
    const up: u4 = if (row == 0) 0 else switch (items[idx - n]) {
        '#', '-', 'L', 'J' => 0,
        else => U,
    };
    const down: u4 = if (row + 1 >= n) 0 else switch (items[idx + n]) {
        '#', '-', 'F', '7' => 0,
        else => D,
    };
    return left | right | up | down;
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var it = std.mem.tokenizeScalar(u8, input, '\n');
    const n = it.peek().?.len;

    const items = try arena.alloc(u8, n * n);
    @memset(items, '.');

    var row_i: usize = 0;
    while (it.next()) |row| : (row_i += 1) {
        @memcpy(items[row_i * n .. row_i * n + n], row);
    }

    for (0..n * n) |i| {
        if (items[i] != '.') continue;

        const mask = getMask(items, n, i);
        print("for i: {d}, mask: {b}\n", .{ i, mask });

        if (@popCount(mask) == 2) {
            items[i] = for (tiles) |tile| {
                if (tile.mask == mask) break tile.char;
            } else '.';
        }
    }

    print("grid: {s}\n", .{items});
}
