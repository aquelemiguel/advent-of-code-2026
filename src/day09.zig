const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day09.in");

const base_print_times = [_]struct { char: u8, cost: u64 }{
    .{ .char = '|', .cost = 2 },
    .{ .char = '-', .cost = 3 },
    .{ .char = 'F', .cost = 5 },
    .{ .char = '7', .cost = 7 },
    .{ .char = 'L', .cost = 11 },
    .{ .char = 'J', .cost = 13 },
};

const Grid = struct {
    n: usize,
    items: []u8,

    fn init(arena: std.mem.Allocator) !@This() {
        var it = std.mem.tokenizeScalar(u8, input, '\n');
        const n = it.peek().?.len;

        const items = try arena.alloc(u8, n * n);
        @memset(items, '.');

        var row_i: usize = 0;
        while (it.next()) |row| : (row_i += 1) {
            @memcpy(items[row_i * n .. row_i * n + n], row);
        }
        return .{ .n = n, .items = items };
    }
    fn at(this: @This(), row: usize, col: usize) ?*u8 {
        if (row >= this.n or col >= this.n) return null;
        return &this.items[row * this.n + col];
    }
    fn peek(this: @This(), row: usize, col: usize) u8 {
        return if (this.at(row, col)) |p| p.* else '#';
    }
    fn cost(this: @This()) u64 {
        var res: u64 = 0;
        for (0..this.n) |row| {
            for (0..this.n) |col| {
                const curr = this.at(row, col).?;

                for (base_print_times) |pt| {
                    if (pt.char == curr.*) {
                        res += @intCast(pt.cost * (1 + 1000 * col + row));
                    }
                }
            }
        }
        return res;
    }
    fn debug(this: @This()) void {
        print("\n", .{});
        for (0..this.n) |row| {
            print("{s}\n", .{this.items[row * this.n .. row * this.n + this.n]});
        }
        print("\n", .{});
    }
};

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();

    const grid = try Grid.init(arena);

    reset: while (true) {
        for (0..grid.n) |row| {
            for (0..grid.n) |col| {
                if (grid.peek(row, col) != '.') continue;

                const curr = grid.at(row, col).?;

                const obs_l = switch (grid.peek(row, col -% 1)) {
                    '#', '|', '7', 'J' => true,
                    else => false,
                };
                const obs_r = switch (grid.peek(row, col + 1)) {
                    '#', '|', 'F', 'L' => true,
                    else => false,
                };
                const obs_u = switch (grid.peek(row -% 1, col)) {
                    '#', '-', 'L', 'J' => true,
                    else => false,
                };
                const obs_d = switch (grid.peek(row + 1, col)) {
                    '#', '-', 'F', '7' => true,
                    else => false,
                };
                const can_l = switch (grid.peek(row, col -% 1)) {
                    '-', 'F', 'L' => true,
                    else => false,
                };
                const can_r = switch (grid.peek(row, col + 1)) {
                    '-', '7', 'J' => true,
                    else => false,
                };
                const can_u = switch (grid.peek(row -% 1, col)) {
                    '|', 'F', '7' => true,
                    else => false,
                };
                const can_d = switch (grid.peek(row + 1, col)) {
                    '|', 'L', 'J' => true,
                    else => false,
                };
                const empty_l = switch (grid.peek(row, col -% 1)) {
                    '.' => true,
                    else => false,
                };
                const empty_r = switch (grid.peek(row, col + 1)) {
                    '.' => true,
                    else => false,
                };
                const empty_u = switch (grid.peek(row -% 1, col)) {
                    '.' => true,
                    else => false,
                };
                const empty_d = switch (grid.peek(row + 1, col)) {
                    '.' => true,
                    else => false,
                };

                if (can_l and can_r) {
                    curr.* = '-';
                    continue :reset;
                }
                if (can_u and can_d) {
                    curr.* = '|';
                    continue :reset;
                }
                if (can_l and can_u) {
                    curr.* = 'J';
                    continue :reset;
                }
                if (can_l and can_d) {
                    curr.* = '7';
                    continue :reset;
                }
                if (can_r and can_u) {
                    curr.* = 'L';
                    continue :reset;
                }
                if (can_r and can_d) {
                    curr.* = 'F';
                    continue :reset;
                }

                if (obs_l and obs_u) {
                    curr.* = 'F';
                    continue :reset;
                }
                if (obs_r and obs_u) {
                    curr.* = '7';
                    continue :reset;
                }
                if (obs_l and obs_d) {
                    curr.* = 'L';
                    continue :reset;
                }
                if (obs_r and obs_d) {
                    curr.* = 'J';
                    continue :reset;
                }

                if (obs_u and obs_d and (empty_l or empty_r)) {
                    curr.* = '-';
                    continue :reset;
                }
                if (obs_l and obs_r and (empty_u or empty_d)) {
                    curr.* = '|';
                    continue :reset;
                }
            }
        }
        break;
    }

    grid.debug();

    print("p1: {d}\n", .{grid.cost()});
}
