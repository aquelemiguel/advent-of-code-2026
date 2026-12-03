const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day03.in");
const MAX_LINES = 256;

const Pos = struct {
    row: i32,
    col: i32,

    fn init(row: usize, col: usize) Pos {
        return .{ .row = @intCast(row), .col = @intCast(col) };
    }
    fn add(a: Pos, b: Pos) Pos {
        return .{ .row = a.row + b.row, .col = a.col + b.col };
    }
    fn sub(a: Pos, b: Pos) Pos {
        return .{ .row = a.row - b.row, .col = a.col - b.col };
    }
    fn cross(a: Pos) Pos {
        return .{ .row = a.col, .col = -a.row };
    }
};

fn isTree(grid: []const []const u8, p: Pos) bool {
    if (p.row < 0 or p.col < 0) return false;

    const r: usize = @intCast(p.row);
    const c: usize = @intCast(p.col);

    if (r >= grid.len or c >= grid.len) return false;
    return grid[r][c] == '#';
}

pub fn main() !void {
    var it = std.mem.tokenizeScalar(u8, input, '\n');

    var raw: [MAX_LINES][]const u8 = undefined;
    var size: usize = 0;

    while (it.next()) |line| : (size += 1) {
        raw[size] = line;
    }

    const grid = raw[0..size];
    var aligned: usize = 0;
    var rotated: usize = 0;

    for (grid, 0..) |row_p1, r1| {
        for (row_p1, 0..) |cell_p1, c1| {
            if (cell_p1 != '#') continue;
            const p1 = Pos.init(r1, c1);

            for (grid[r1..], r1..) |row_p2, r2| {
                for (row_p2[c1 + 1 ..], c1 + 1..) |cell_p2, c2| {
                    if (cell_p2 != '#') continue;
                    const p2 = Pos.init(r2, c2);
                    const n = p2.sub(p1).cross();

                    const p3 = p1.add(n);
                    const p4 = p2.add(n);

                    if (!isTree(grid, p3) or !isTree(grid, p4)) continue;
                    if (p1.row == p2.row) aligned += 1;
                    rotated += 1;
                }
            }
        }
    }

    print("p1: {d}\np2: {d}\n", .{ aligned, rotated });
}
