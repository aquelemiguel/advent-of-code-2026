const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day05.in");

fn parse(op: []const u8, n: u32) !u32 {
    if (std.mem.eql(u8, op, "[oct]")) {
        var buf: [32]u8 = undefined;
        const s = try std.mem.print(&buf, "{o}", .{n});
        return try std.fmt.parseInt(u32, s, 10);
    }
    if (std.mem.eql(u8, op, "[bksp]")) {
        return n / 10;
    }
    if (std.mem.findScalar(u8, op, '/') != null) {
        const a = try std.fmt.parseInt(u32, op[2 .. op.len - 1], 10);
        return n / a;
    }
    if (std.mem.findScalar(u8, op, '*') != null) {
        const a = try std.fmt.parseInt(u32, op[2 .. op.len - 1], 10);
        return n * a;
    }
    if (std.mem.findAny(u8, op, "->") != null) {
        const sep = std.mem.findAny(u8, op, "->").?;

        var buf: [32]u8 = undefined;
        const s = try std.mem.print(&buf, "{d}", .{n});

        const allocator = std.heap.page_allocator;
        const replaced = try std.mem.replaceOwned(u8, allocator, s, op[1..sep], op[sep + 2 .. op.len - 1]);
        defer allocator.free(replaced);

        return try std.fmt.parseInt(u32, replaced, 10);
    }

    const a = try std.fmt.parseInt(u32, op[1 .. op.len - 1], 10);
    return n * 10 + a;
}

fn visit(retries: usize, items: [][]const u8) !u32 {
    var arena: std.heap.ArenaAllocator = .init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    var total: u32 = 0;
    var visited: std.AutoHashMap(u32, void) = .init(allocator);
    try visited.put(0, {});

    for (0..retries) |_| {
        var temp: std.ArrayList(u32) = .empty;
        var it2 = visited.keyIterator();

        while (it2.next()) |val| {
            try temp.append(allocator, val.*);
        }

        var retry = false;
        for (temp.items) |val| {
            for (items) |op| {
                const new = std.math.clamp(try parse(op, val), 0, 9999);
                const res = try visited.getOrPut(new);

                if (!res.found_existing) {
                    total += res.key_ptr.*;
                    retry = true;
                }
            }
        }
        if (!retry) {
            break;
        }
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var it = std.mem.tokenizeScalar(u8, input, ' ');

    var btns: std.ArrayList([]const u8) = .empty;

    while (it.next()) |op| {
        try btns.append(arena, op);
    }

    print("p1: {d}\n", .{try visit(3, btns.items)});
    print("p2: {d}\n", .{try visit(std.math.maxInt(usize), btns.items)});
}
