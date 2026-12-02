const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day02.in");
const colors = "roygbv";

fn rank(c: u8) usize {
    return std.mem.findScalar(u8, colors, c).?;
}

fn distance(sequence: []const u8) usize {
    var it: usize = 0;

    for (sequence) |token| {
        const step = (rank(token) + colors.len - it % colors.len) % colors.len;
        it += if (step == 0) colors.len else step;
    }
    return it;
}

fn lessThan(_: void, lhs: u8, rhs: u8) bool {
    if (lhs == rhs) return false;
    if (lhs == 'r') return true;
    if (rhs == 'r') return false;

    const rank_lhs = rank(lhs);
    const rank_rhs = rank(rhs);

    if (rank_lhs != rank_rhs) return rank_lhs > rank_rhs;
    return lhs > rhs;
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();

    const p1 = distance(input);
    print("p1: {d}\n", .{p1});

    const buf = try arena.dupe(u8, input);
    std.mem.sort(u8, buf, {}, lessThan);

    const p2 = distance(buf);
    print("p2: {d}\n", .{p2});
}
