const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day06.in");

const Graph = std.StringHashMap(std.StringHashMap(void));

const Node = struct {
    id: []const u8,
    depth: usize = 0,
};

pub fn bfs(graph: Graph, root: []const u8) !usize {
    var arena: std.heap.ArenaAllocator = .init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    var queue: std.Deque(Node) = .empty;
    try queue.pushBack(allocator, Node{ .id = root });

    var visited: std.StringHashMap(void) = .init(allocator);

    var height: usize = 0;
    while (queue.popFront()) |head| {
        if (visited.contains(head.id)) continue;

        height = head.depth;
        // print("visited: {s} with depth {d}\n", .{ head.id, head.depth });

        var it = graph.get(head.id).?.keyIterator();
        try visited.put(head.id, {});

        while (it.next()) |child| {
            if (visited.contains(child.*)) continue;
            try queue.pushBack(allocator, Node{ .id = child.*, .depth = head.depth + 1 });
            // print("added to queue: {s}\n", .{child.*});
        }
    }
    return height;
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var it = std.mem.tokenizeScalar(u8, input, '\n');

    var graph: Graph = .init(arena);

    while (it.next()) |instr| {
        const parts = std.mem.cutScalar(u8, instr, '-').?;
        const start_id = parts[0];
        // print("node with root: {s}\n", .{start_id});

        var it2 = std.mem.splitScalar(u8, parts[1], ',');
        while (it2.next()) |end_id| {
            // print("connected to: {s}\n", .{end_id});
            const start_node = try graph.getOrPutValue(start_id, .init(arena));
            try start_node.value_ptr.put(end_id, {});

            const end_node = try graph.getOrPutValue(end_id, .init(arena));
            try end_node.value_ptr.put(start_id, {});
        }
    }

    var it2 = graph.keyIterator();
    var closest_id: ?[]const u8 = undefined;
    var height: usize = 999;

    while (it2.next()) |root| {
        const h = try bfs(graph, root.*);
        if (h < height) {
            closest_id = root.*;
            height = h;
        }
    }
    print("p1: {s}\n", .{closest_id.?});
}
