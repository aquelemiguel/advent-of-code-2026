const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day04.in");

fn fix(bar: []const u8) !usize {
    var step: usize = 0;
    var fixed: bool = false;

    while (!fixed) {
        fixed = true;
        step += 1;

        for (0..step) |start| {
            var i = start;
            var color: ?u8 = null;

            while (i < bar.len) : (i += step) {
                if (bar[i] == '?') continue;

                if (color) |c| {
                    if (c != bar[i]) {
                        fixed = false;
                        break;
                    }
                } else {
                    color = bar[i];
                }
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
        total += try fix(bar);
    }

    const cleaned = try std.mem.replaceOwned(u8, arena, input, "\n", "");
    const giant = try fix(cleaned);

    print("p1: {d}\np2: {d}\n", .{ total, giant });
}
