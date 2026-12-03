const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day03.in");
const MAX_LINES = 256;

const Pos = struct {
    x: i32,
    y: i32,
};

fn isTree(grid: []const []const u8, x: i32, y: i32) bool {
    if (x < 0 or y < 0) return false;

    const xx: usize = @intCast(x);
    const yy: usize = @intCast(y);

    if (xx >= grid.len or yy >= grid.len) return false;
    return grid[xx][yy] == '#';
}

pub fn main() !void {
    var it = std.mem.tokenizeScalar(u8, input, '\n');

    var raw: [MAX_LINES][]const u8 = undefined;
    var size: usize = 0;

    while (it.next()) |line| : (size += 1) {
        raw[size] = line;
    }

    const grid = raw[0..size];
    var straight: usize = 0;
    var rotated: usize = 0;

    for (grid, 0..) |line, i| {
        for (line, 0..) |fst, j| {
            if (fst != '#') continue;

            for (grid[i..], i..) |line2, k| {
                for (line2[j + 1 ..], j + 1..) |snd, l| {
                    if (snd != '#') continue;

                    const ii: i32 = @intCast(i);
                    const jj: i32 = @intCast(j);
                    const kk: i32 = @intCast(k);
                    const ll: i32 = @intCast(l);

                    const v = Pos{ .x = ll - jj, .y = kk - ii };
                    const p3 = Pos{ .x = ii + v.x, .y = jj - v.y };
                    const p4 = Pos{ .x = kk + v.x, .y = ll - v.y };

                    if (!isTree(grid, p3.x, p3.y) or !isTree(grid, p4.x, p4.y)) {
                        continue;
                    }
                    if (v.y == 0) straight += 1;
                    rotated += 1;
                }
            }
        }
    }

    print("p1: {d}\np2: {d}\n", .{ straight, rotated });
}
