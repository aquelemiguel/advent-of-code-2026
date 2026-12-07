const std = @import("std");
const z3 = @import("utils/z3.zig");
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

    const pos = dfs(graph, "SHOVEL");
    print("p1: {},{}\n", .{ pos.x, pos.y });

    _ = c.Z3_mk_config();
}
