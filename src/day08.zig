const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day08.in");

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var it = std.mem.tokenizeScalar(u8, input, '\n');

    const seed = std.mem.cutPrefix(u8, it.next().?, "Seed: ").?;
    print("{s}\n", .{seed});

    const pw_start = try std.fmt.parseInt(
        usize,
        std.mem.cutPrefix(u8, it.next().?, "Password start: ").?,
        10,
    );
    print("{d}\n", .{pw_start});

    const pw_length = try std.fmt.parseInt(
        usize,
        std.mem.cutPrefix(u8, it.next().?, "Password length: ").?,
        10,
    );
    print("{d}\n", .{pw_length});

    var buf: std.ArrayList(u8) = .empty;
    try buf.appendSlice(arena, seed);

    var step: usize = 0;
    while (buf.items.len < pw_start + pw_length) : (step += 1) {
        const slice = buf.items[step .. step * 2 + 1];

        const reversed = try arena.dupe(u8, slice);
        std.mem.reverse(u8, reversed);

        try buf.appendSlice(arena, reversed);
    }

    const pw = buf.items[pw_start - 1 .. pw_start - 1 + pw_length];
    print("p1: {s}\n", .{pw});
}
