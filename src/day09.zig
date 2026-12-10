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

fn maskOf(c: u8) u4 {
    for (tiles) |t| if (t.char == c) return t.mask;
    return 0;
}

fn isBadLoop(items: []const u8, n: usize, start: usize, total: usize) bool {
    var curr = start;
    var from: u4 = 0;
    var len: usize = 0;

    while (true) {
        const m = maskOf(items[curr]) & ~from;
        switch (m & (~m +% 1)) {
            L => {
                curr -= 1;
                from = R;
            },
            R => {
                curr += 1;
                from = L;
            },
            U => {
                curr -= n;
                from = D;
            },
            D => {
                curr += n;
                from = U;
            },
            else => return false,
        }
        len += 1;

        if (items[curr] == '.') {
            return false;
        }
        if (curr == start) {
            return len != total;
        }
    }
}

fn walk(arena: std.mem.Allocator, items: []u8, n: usize) !bool {
    var prev: usize = 0;
    var i: usize = 0;

    const visited = try arena.alloc(bool, n * n);
    defer arena.free(visited);
    @memset(visited, false);

    var start: usize = 0;
    var total: usize = 0;

    for (0..n * n) |k| {
        if (items[k] == '#') {
            visited[k] = true;
        } else {
            total += 1;
            start = k;
        }
    }

    i = start;

    var steps: usize = 0;
    while (true) {
        if (steps == total) break;
        if (visited[i]) return false;
        visited[i] = true;
        steps += 1;

        const i_row = i / n;
        const i_col = i % n;

        const p_row = prev / n;
        const p_col = prev % n;
        const cloned = i;

        switch (items[i]) {
            '|' => {
                if (p_row < i_row) i += n else i -= n;
            },
            '-' => {
                if (p_col < i_col) i += 1 else i -= 1;
            },
            'F' => {
                if (p_row == i_row) i += n else i += 1;
            },
            '7' => {
                if (p_row == i_row) i += n else i -= 1;
            },
            'L' => {
                if (p_row == i_row) i -= n else i += 1;
            },
            'J' => {
                if (p_row == i_row) i -= n else i -= 1;
            },
            else => unreachable,
        }
        prev = cloned;
    }
    return true;
}

fn search(arena: std.mem.Allocator, items: []u8, n: usize, total: usize) !bool {
    for (0..n * n) |i| {
        if (items[i] != '.') continue;

        const mask = getEmptyMask(items, n, i);
        const obs_mask = ~getObstacleMask(items, n, i);

        var options: [6]u8 = undefined;
        var len: usize = 0;

        for (tiles) |tile| {
            if (tile.mask & obs_mask == 0 and tile.mask & mask == mask) {
                options[len] = tile.char;
                len += 1;
            }
        }

        if (len == 0) {
            return false;
        }
        if (len == 1) {
            items[i] = options[0];
            if (isBadLoop(items, n, i, total)) {
                return false;
            }
            continue;
        }

        for (options[0..len]) |option| {
            const attempt = try arena.dupe(u8, items);
            defer arena.free(attempt);
            attempt[i] = option;
            if (isBadLoop(attempt, n, i, total)) continue;

            if (try search(arena, attempt, n, total)) {
                @memcpy(items, attempt);
                return true;
            }
        }
        return false;
    }
    return try walk(arena, items, n);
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

    var total: usize = 0;
    for (items) |c| {
        if (c != '#') total += 1;
    }

    _ = try search(arena, items, n, total);
    print("p2: {d}\n", .{getCost(items, n)});
}
