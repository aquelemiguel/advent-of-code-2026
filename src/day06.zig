const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day06.in");

const Graph = std.StringHashMap(std.StringHashMap(void));

const Pos = struct {
    x: isize,
    y: isize,

    fn add(a: Pos, b: Pos) Pos {
        return Pos{ .x = a.x + b.x, .y = a.y + b.y };
    }
    fn sub(a: Pos, b: Pos) Pos {
        return Pos{ .x = a.x - b.x, .y = a.y - b.y };
    }
    fn eql(a: Pos, b: Pos) bool {
        return a.x == b.x and a.y == b.y;
    }
};

fn find2d(haystack: []?[]const u8, n: usize, needle: []const u8) ?Pos {
    return for (0..n * n) |i| {
        if (std.mem.eql(u8, haystack[i].?, needle)) {
            break Pos{ .x = @intCast(i % n), .y = @intCast(i / n) };
        }
    } else null;
}

fn mirror(m: []?[]const u8, n: usize) void {
    for (0..n) |y| {
        std.mem.reverse(?[]const u8, m[y * n ..][0..n]);
    }
}

fn transpose(m: []?[]const u8, n: usize) void {
    for (0..n) |y| {
        for (y + 1..n) |x| {
            std.mem.swap(?[]const u8, &m[y * n + x], &m[x * n + y]);
        }
    }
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

    const n = std.math.sqrt(graph.count());
    const grid = try arena.alloc(?[]const u8, n * n);
    @memset(grid, null);

    var git = graph.iterator();
    const start = while (git.next()) |entry| {
        if (entry.value_ptr.*.count() == 2) break entry.key_ptr.*;
    } else null;

    grid[0] = start.?;

    var kit = graph.get(start.?).?.keyIterator();
    grid[1] = kit.next().?.*;
    grid[n] = kit.next().?.*;

    const Entry = struct { id: []const u8, idx: usize };

    var queue: std.Deque(Entry) = .empty;
    try queue.pushBack(arena, Entry{ .id = grid[1].?, .idx = 1 });
    try queue.pushBack(arena, Entry{ .id = grid[n].?, .idx = n });

    var locked: std.StringHashMap(void) = .init(arena);
    try locked.put(grid[0].?, {});
    try locked.put(grid[1].?, {});
    try locked.put(grid[n].?, {});

    while (queue.popFront()) |head| {
        // print("now visiting {s}\n", .{head.id});

        // check top-right...
        const x = head.idx % n;
        const y = head.idx / n;

        if (head.idx % n >= n - 1) {
            // print("ignoring {s} because it's at an edge/corner\n", .{head.id});
            continue;
        }

        if (x < n and y > 0) {
            const tr = grid[(y - 1) * n + (x + 1)].?;
            // print("for head {s}, TL is {d} {d}, which is {s}\n", .{ head.id, x, y, tr });

            // check common between both
            var trit = graph.get(tr).?.keyIterator();
            const common = while (trit.next()) |k| {
                const curr = graph.get(head.id).?;
                if (curr.contains(k.*) and !locked.contains(k.*)) break k.*;
            } else null;

            if (common) |c| {
                const pos = y * n + x + 1;
                grid[pos] = c;
                try locked.put(c, {});
                try queue.pushBack(arena, Entry{ .id = c, .idx = pos });
                // print("the common is {s}, added it\n", .{common.?});
            }

            // put underneath, we already know
            var currit = graph.get(head.id).?.keyIterator();
            const remaining = while (currit.next()) |k| {
                if (!locked.contains(k.*)) break k.*;
            } else null;

            if (remaining) |r| {
                const pos2 = (y + 1) * n + x;
                grid[pos2] = r;
                try locked.put(r, {});
                try queue.pushBack(arena, Entry{ .id = r, .idx = pos2 });

                // print("the remaining is {s}, added it\n", .{r});
            }
        } else {
            // if top-right is out of bounds, this must be connected to an edge
            var currit = graph.get(head.id).?.keyIterator();
            const remaining = while (currit.next()) |k| {
                const connections = graph.get(k.*).?.count();
                // print("has {d} connections\n", .{connections});
                if (!locked.contains(k.*) and connections != 4) break k.*;
            } else null;

            if (remaining) |r| {
                const pos = y * n + x + 1;
                grid[pos] = r;
                try locked.put(r, {});
                try queue.pushBack(arena, Entry{ .id = r, .idx = pos });
                // print("out of bounds, must be then {s} to the right\n", .{r});
            }
        }
    }

    print("{any}\n", .{grid});

    const center = grid[(n / 2 * n) + n / 2].?;
    print("p1: {s}\n", .{center});

    for (0..4) |_| {
        transpose(grid, n);
        mirror(grid, n);
        // print("rotated: {any}\n", .{grid});

        const pos1 = find2d(grid, n, "1").?;
        // print("1: {any}\n", .{pos1});

        const pos2 = find2d(grid, n, "2").?;
        // print("2: {any}\n", .{pos2});

        const pos3 = find2d(grid, n, "3").?;
        // print("3: {any}\n", .{pos3});

        const m1 = Pos{ .x = 47, .y = 30 };
        const m2 = Pos{ .x = 29, .y = 59 };
        const m3 = Pos{ .x = 56, .y = 35 };

        if (pos1.sub(pos2).eql(Pos{ .x = m1.x - m2.x, .y = m1.y - m2.y }) and pos2.sub(pos3).eql(Pos{ .x = m2.x - m3.x, .y = m2.y - m3.y }) and pos1.sub(pos3).eql(Pos{ .x = m1.x - m3.x, .y = m1.y - m3.y })) {
            const origin = m1.sub(pos1);
            // print("origin is: {any}\n", .{origin});

            const pos7 = find2d(grid, n, "2026").?;
            // print("we're good: {any}\n", .{pos7});

            const solution = origin.add(pos7);
            print("p2: {any}\n", .{solution});
        }
    }
}
