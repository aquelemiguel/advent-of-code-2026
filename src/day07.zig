const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day07.in");

const Graph = std.StringHashMap(Instr);
const Instr = std.ArrayList([]const u8);

const Pos = struct {
    x: isize,
    y: isize,

    fn from(str: []const u8) ?@This() {
        const parts = std.mem.cutScalar(u8, str, ',') orelse return null;
        return Pos{
            .x = std.fmt.parseInt(isize, parts[0], 10) catch return null,
            .y = std.fmt.parseInt(isize, parts[1], 10) catch return null,
        };
    }
    fn add(a: @This(), b: @This()) @This() {
        return .{ .x = (a.x + b.x), .y = (a.y + b.y) };
    }
    fn between(a: @This(), b: @This()) @This() {
        const sum = add(a, b);
        return .{ .x = @divTrunc(sum.x, 2), .y = @divTrunc(sum.y, 2) };
    }
    fn toString(pos: @This(), arena: std.mem.Allocator) ![]const u8 {
        return try std.fmt.allocPrint(arena, "{d},{d}", .{ pos.x, pos.y });
    }
};

fn dfs(graph: Graph, curr: []const u8) Pos {
    if (Pos.from(curr)) |pos| return pos; // already coordinates

    const instr = graph.get(curr).?.items;
    // print("{s}\n", .{instr[2]});

    if (std.mem.eql(u8, instr[1], "at")) {
        const pos = Pos.from(instr[2]);
        // print("at: {d},{d}\n", .{ pos.x, pos.y });
        return pos.?;
    } else if (std.mem.eql(u8, instr[1], "between")) {
        // print("between: {s},{s}\n", .{ instr[2], instr[4] });

        const left = dfs(graph, instr[2]);
        const right = dfs(graph, instr[4]);
        return left.between(right);
    } else {
        const delta = Pos.from(instr[1]).?;
        const child = dfs(graph, instr[3]);
        return child.add(delta);
    }
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var it = std.mem.tokenizeScalar(u8, input, '\n');

    var graph: Graph = .init(arena);

    while (it.next()) |line| {
        var lit = std.mem.splitScalar(u8, line, ' ');
        const key = lit.next().?;

        var instr: std.ArrayList([]const u8) = .empty;

        while (lit.next()) |word| {
            try instr.append(arena, word);
        }
        try graph.put(key, instr);
    }

    // const pos = try dfs(graph, "SHOVEL");
    // print("p1: {},{}\n", .{ pos.x, pos.y });

    // loop replace here...

    for (0..1000000) |_| {
        var git = graph.iterator();
        while (git.next()) |line| {
            const instr = line.value_ptr.*.items;

            if (std.mem.eql(u8, instr[1], "between")) {
                // find scalar for instr[2] and instr[4]
                // print("find scalar for {s} and {s}\n", .{ instr[2], instr[4] });

                // if both are scalar we can calculate
                const left = Pos.from(instr[2]);
                const right = Pos.from(instr[4]);

                if (left != null and right != null) {
                    const res = left.?.between(right.?);

                    line.value_ptr.clearRetainingCapacity();
                    try line.value_ptr.append(arena, "is"); // todo: simplify this
                    try line.value_ptr.append(arena, "at");
                    try line.value_ptr.append(arena, try res.toString(arena));
                    continue;
                }

                if (Pos.from(instr[2]) == null) {
                    if (graph.get(instr[2])) |entry| {
                        if (std.mem.eql(u8, entry.items[1], "at")) {
                            // print("replaced {s} with {s}\n", .{ instr[2], entry.items[2] });
                            instr[2] = entry.items[2];
                        }
                    }
                }

                if (Pos.from(instr[4]) == null) {
                    if (graph.get(instr[4])) |entry| {
                        if (std.mem.eql(u8, entry.items[1], "at")) {
                            // print("replaced {s} with {s}\n", .{ instr[4], entry.items[2] });
                            instr[4] = entry.items[2];
                        }
                    }
                }
            }
            if (std.mem.eql(u8, instr[2], "from")) {
                // find scalar for instr[3]
                // print("find scalar for {s}\n", .{instr[3]});
                const right = Pos.from(instr[3]);
                if (right != null) {
                    const res = Pos.from(instr[1]).?.add(right.?);

                    line.value_ptr.clearRetainingCapacity();
                    try line.value_ptr.append(arena, "is"); // todo: simplify this
                    try line.value_ptr.append(arena, "at");
                    try line.value_ptr.append(arena, try res.toString(arena));
                    continue;
                } else {
                    if (graph.get(instr[3])) |entry| {
                        if (std.mem.eql(u8, entry.items[1], "at")) {
                            // print("replaced {s} with {s}\n", .{ instr[4], entry.items[2] });
                            instr[3] = entry.items[2];
                        }
                    }
                }
            }
        }
    }

    // print entire graph
    var git2 = graph.iterator();
    while (git2.next()) |line| {
        const instr = line.value_ptr.*.items;

        print("{s} ", .{line.key_ptr.*});
        for (instr) |t| {
            print("{s} ", .{t});
        }
        print("\n", .{});
    }

    const pos2 = dfs(graph, "X");
    print("p2: {},{}\n", .{ pos2.x, pos2.y });
}
