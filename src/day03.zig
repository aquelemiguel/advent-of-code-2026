const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day03.in");
const MAX_LINES = 256;

const Vec2 = struct {
    x: i32,
    y: i32,
};

const Point = struct {
    x: i32,
    y: i32,
};

fn isTree(grid: []const []const u8, row: i32, col: i32) bool {
    if (row < 0 or col < 0) return false;

    const r: usize = @intCast(row);
    const c: usize = @intCast(col);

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
    var p1: usize = 0;
    var p2: usize = 0;

    for (grid, 0..) |line, i| {
        for (line, 0..) |fst, j| {
            if (fst != '#') continue;
            // print("found tree: {d} {d}\n", .{ i, j });

            for (grid[i..], i..) |line2, k| {
                for (line2[j + 1 ..], j + 1..) |snd, l| {
                    if (snd != '#') continue;
                    // print("second tree: {d} {d}\n", .{ k, l });

                    const ii: i32 = @intCast(i);
                    const jj: i32 = @intCast(j);
                    const kk: i32 = @intCast(k);
                    const ll: i32 = @intCast(l);

                    const v = Vec2{ .x = ll - jj, .y = kk - ii };
                    const p3 = Point{ .x = ii + v.x, .y = jj - v.y };
                    const p4 = Point{ .x = kk + v.x, .y = ll - v.y };

                    if (!isTree(grid, p3.x, p3.y) or !isTree(grid, p4.x, p4.y)) {
                        continue;
                    }

                    if (v.y == 0) {
                        p1 += 1;
                    }
                    p2 += 1;

                    print("p1: {d} {d}\n", .{ i, j });
                    print("p2: {d} {d}\n", .{ k, l });
                    print("p3: {d} {d}\n", .{ p3.x, p3.y });
                    print("p4: {d} {d}\n", .{ p4.x, p4.y });
                }
            }
        }
    }

    print("p1: {d}\np2: {d}\n", .{ p1, p2 });
}
