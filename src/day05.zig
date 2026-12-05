const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day05.in");

const Set = std.AutoHashMap(u32, void);

const Calc = struct {
    total: u32 = 0,

    fn digit(this: *@This(), n: u32) void {
        const res = this.total * 10 + n;
        print("before: {d}, after: {d}\n", .{ this.total, res });
        this.total = res;
    }
    fn mul(this: *@This(), n: u32) void {
        this.total *= n;
    }
    fn div(this: *@This(), n: u32) void {
        this.total /= n;
    }
    fn replace(this: *@This(), a: []const u8, b: []const u8) !void {
        var buf: [32]u8 = undefined;
        const s = try std.mem.print(&buf, "{d}", .{this.total});

        const allocator = std.heap.page_allocator;
        const replaced = try std.mem.replaceOwned(u8, allocator, s, a, b);
        defer allocator.free(replaced);

        this.total = try std.fmt.parseInt(u8, replaced, 10);
    }
    fn octal(this: *@This()) !void {
        var buf: [32]u8 = undefined;
        const s = try std.mem.print(&buf, "{o}", .{this.total});
        this.total = try std.fmt.parseInt(u8, s, 10);
    }
    fn backspace(this: *@This()) void {
        this.total /= 10;
    }
};

fn dfs(op: ?[]const u8, calc: Calc, level: u32, items: [][]const u8, set: *Set) !void {
    if (level > 3) return;
    var next = calc;

    if (op) |o| {
        if (std.mem.eql(u8, o, "[oct]")) {
            try next.octal();
        } else if (std.mem.eql(u8, o, "[bksp]")) {
            next.backspace();
        } else if (std.mem.findAny(u8, o, "->") != null) {
            const sep = std.mem.findAny(u8, o, "->").?;
            try next.replace(o[1..sep], o[sep + 2 .. o.len - 1]);
        } else if (std.mem.findScalar(u8, o, '/') != null) {
            const n = try std.fmt.parseInt(u8, o[2 .. o.len - 1], 10);
            next.div(n);
        } else if (std.mem.findScalar(u8, o, '*') != null) {
            const n = try std.fmt.parseInt(u8, o[2 .. o.len - 1], 10);
            next.mul(n);
        } else {
            const n = try std.fmt.parseInt(u8, o[1 .. o.len - 1], 10);
            next.digit(n);
        }
    }

    try set.put(next.total, {});

    for (0..items.len) |i| {
        try dfs(items[i], next, level + 1, items, set);
    }
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var it = std.mem.tokenizeScalar(u8, input, ' ');

    var btns: std.ArrayList([]const u8) = .empty;

    while (it.next()) |op| {
        try btns.append(arena, op);
    }

    var set: Set = .init(arena);
    try dfs(null, Calc{}, 0, btns.items, &set);

    var it2 = set.keyIterator();
    var total: u32 = 0;
    while (it2.next()) |num| {
        print("{d}\n", .{num.*});
        total += num.*;
    }

    print("p1: {d}\n", .{total});
}
