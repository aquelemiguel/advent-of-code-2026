const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day04.in");

fn fix(alloc: std.mem.Allocator, bar: []const u8) !usize {
    var step: usize = 0;
    var fixed: bool = false;

    while (!fixed) {
        fixed = true;
        step += 1;

        for (0..step) |start| {
            var it2 = std.mem.window(u8, bar[start..], 1, step);
            var set: std.StringHashMap(void) = .init(alloc);

            while (it2.next()) |color| {
                if (color[0] == '?') continue;
                try set.put(color, {});
            }

            if (set.count() > 1) {
                fixed = false;
                break;
            }
        }
    }
    return step;
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var it = std.mem.tokenizeScalar(u8, input, '\n');

    var total: usize = 0;
    while (it.next()) |bar| {
        total += try fix(arena, bar);
    }

    const cleaned = try std.mem.replaceOwned(u8, arena, input, "\n", "");
    const giant = try fix(arena, cleaned);

    print("p1: {d}\np2: {d}\n", .{ total, giant });
}
