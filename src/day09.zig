const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day09.in");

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

fn getObstacleMask(items: []u8, n: usize, idx: usize) u4 {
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

fn getEmptyMask(items: []u8, n: usize, idx: usize) u4 {
    const row = idx / n;
    const col = idx % n;

    const left: u4 = if (col == 0) 0 else switch (items[idx - 1]) {
        '-', 'F', 'L' => L,
        else => 0,
    };
    const right: u4 = if (col + 1 >= n) 0 else switch (items[idx + 1]) {
        '-', '7', 'J' => R,
        else => 0,
    };
    const up: u4 = if (row == 0) 0 else switch (items[idx - n]) {
        '|', 'F', '7' => U,
        else => 0,
    };
    const down: u4 = if (row + 1 >= n) 0 else switch (items[idx + n]) {
        '|', 'L', 'J' => D,
        else => 0,
    };
    return left | right | up | down;
}

fn getCost(items: []u8, n: usize) u64 {
    var cost: u64 = 0;
    for (0..n * n) |i| {
        if (items[i] == '.') continue;

        const base = for (tiles) |tile| {
            if (tile.char == items[i]) break tile.cost;
        } else 0;

        cost += base * (1 + (i / n) + 1000 * (i % n));
    }
    return cost;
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

    retry: while (true) {
        for (0..n * n) |i| {
            if (items[i] != '.') continue;

            const empty_mask = getEmptyMask(items, n, i);
            const obs_mask = getObstacleMask(items, n, i);

            var replaced = false;

            if (@popCount(empty_mask) == 2) {
                items[i] = for (tiles) |tile| {
                    if (tile.mask == empty_mask) {
                        replaced = true;
                        break tile.char;
                    }
                } else '.';
            }
            if (@popCount(obs_mask) == 2) {
                items[i] = for (tiles) |tile| {
                    if (tile.mask == obs_mask) {
                        replaced = true;
                        break tile.char;
                    }
                } else '.';
            }
            if (replaced) continue :retry;
        }
        break;
    }

    print("p1: {d}\n", .{getCost(items, n)});
}
