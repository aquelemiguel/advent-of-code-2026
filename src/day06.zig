const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day06.in");

const L1 = Pos{ .x = 47, .y = 30 };
const L2 = Pos{ .x = 29, .y = 59 };
const L3 = Pos{ .x = 56, .y = 35 };
const TARGET = "2026";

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

    var graph: std.StringHashMap(std.StringHashMap(void)) = .init(arena);

    while (it.next()) |instr| {
        const parts = std.mem.cutScalar(u8, instr, '-').?;
        const start_id = parts[0];

        var it2 = std.mem.splitScalar(u8, parts[1], ',');
        while (it2.next()) |end_id| {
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
        const x = head.idx % n;
        const y = head.idx / n;

        if (head.idx % n >= n - 1) {
            continue;
        }

        if (x < n and y > 0) {
            const tr = grid[(y - 1) * n + (x + 1)].?;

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
            }
        } else {
            var currit = graph.get(head.id).?.keyIterator();
            const remaining = while (currit.next()) |k| {
                const connections = graph.get(k.*).?.count();
                if (!locked.contains(k.*) and connections != 4) break k.*;
            } else null;

            if (remaining) |r| {
                const pos = y * n + x + 1;
                grid[pos] = r;
                try locked.put(r, {});
                try queue.pushBack(arena, Entry{ .id = r, .idx = pos });
            }
        }
    }

    const center = grid[(n / 2 * n) + n / 2].?;
    print("p1: {s}\n", .{center});

    for (0..8) |i| {
        if (i == 4) transpose(grid, n);
        transpose(grid, n);
        mirror(grid, n);

        const pos1 = find2d(grid, n, "1").?;
        const pos2 = find2d(grid, n, "2").?;
        const pos3 = find2d(grid, n, "3").?;

        if (pos1.sub(pos2).eql(Pos{ .x = L1.x - L2.x, .y = L1.y - L2.y }) and pos2.sub(pos3).eql(Pos{ .x = L2.x - L3.x, .y = L2.y - L3.y }) and pos1.sub(pos3).eql(Pos{ .x = L1.x - L3.x, .y = L1.y - L3.y })) {
            const origin = L1.sub(pos1);

            const pos7 = find2d(grid, n, TARGET).?;

            const solution = origin.add(pos7);
            print("p2: {d},{d}\n", .{ solution.x, solution.y });
        }
    }
}
