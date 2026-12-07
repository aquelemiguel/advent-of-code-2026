const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day06.in");

const Graph = std.StringHashMap(std.StringHashMap(void));

const beacons = [_]struct { id: []const u8, at: Pos }{
    .{ .id = "1", .at = .{ .x = 47, .y = 30 } },
    .{ .id = "2", .at = .{ .x = 29, .y = 59 } },
    .{ .id = "3", .at = .{ .x = 56, .y = 35 } },
};
const target = "2026";

const Pos = struct {
    x: isize,
    y: isize,

    fn add(a: Pos, b: Pos) Pos {
        return Pos{ .x = a.x + b.x, .y = a.y + b.y };
    }
    fn sub(a: Pos, b: Pos) Pos {
        return Pos{ .x = a.x - b.x, .y = a.y - b.y };
    }
};

const Placer = struct {
    arena: std.mem.Allocator,
    cells: []?[]const u8,
    locked: std.StringHashMap(void),
    queue: std.Deque(usize) = .empty,

    fn place(this: *@This(), idx: usize, id: []const u8) !void {
        this.cells[idx] = id;
        try this.locked.put(id, {});
        try this.queue.pushBack(this.arena, idx);
    }
};

const Grid = struct {
    n: usize,
    cells: []?[]const u8,

    fn init(arena: std.mem.Allocator, graph: Graph) !Grid {
        const n: usize = std.math.sqrt(graph.count());
        var p: Placer = .{
            .arena = arena,
            .cells = try arena.alloc(?[]const u8, n * n),
            .locked = .init(arena),
        };
        @memset(p.cells, null);

        var git = graph.iterator();
        const start = while (git.next()) |entry| {
            if (entry.value_ptr.*.count() == 2) break entry.key_ptr.*;
        } else unreachable;

        var kit = graph.get(start).?.keyIterator();
        try p.place(0, start);
        try p.place(1, kit.next().?.*);
        try p.place(n, kit.next().?.*);

        while (p.queue.popFront()) |idx| {
            const x = idx % n;
            const y = idx / n;
            if (x == n - 1) continue;

            const curr = graph.get(p.cells[idx].?).?;

            if (y > 0) {
                const tr = p.cells[(y - 1) * n + (x + 1)].?;

                var trit = graph.get(tr).?.keyIterator();
                const common = while (trit.next()) |k| {
                    if (curr.contains(k.*) and !p.locked.contains(k.*)) break k.*;
                } else null;

                if (common) |c| try p.place(idx + 1, c);

                var currit = curr.keyIterator();
                const remaining = while (currit.next()) |k| {
                    if (!p.locked.contains(k.*)) break k.*;
                } else null;

                if (remaining) |r| try p.place(idx + n, r);
            } else {
                var currit = curr.keyIterator();
                const remaining = while (currit.next()) |k| {
                    const connections = graph.get(k.*).?.count();
                    if (!p.locked.contains(k.*) and connections != 4) break k.*;
                } else null;

                if (remaining) |r| try p.place(idx + 1, r);
            }
        }
        return .{ .n = n, .cells = p.cells };
    }

    fn find(this: @This(), needle: []const u8) ?Pos {
        return for (0..this.n * this.n) |i| {
            if (std.mem.eql(u8, this.cells[i].?, needle)) {
                break Pos{ .x = @intCast(i % this.n), .y = @intCast(i / this.n) };
            }
        } else null;
    }

    fn center(this: @This()) []const u8 {
        return this.cells[(this.n / 2 * this.n) + this.n / 2].?;
    }

    fn rotate(this: @This()) void {
        this.transpose();
        for (0..this.n) |y| {
            std.mem.reverse(?[]const u8, this.cells[y * this.n ..][0..this.n]);
        }
    }

    fn transpose(this: @This()) void {
        for (0..this.n) |y| {
            for (y + 1..this.n) |x| {
                std.mem.swap(?[]const u8, &this.cells[y * this.n + x], &this.cells[x * this.n + y]);
            }
        }
    }

    fn origin(this: @This()) ?Pos {
        const o = beacons[0].at.sub(this.find(beacons[0].id).?);
        return for (beacons) |b| {
            if (!std.meta.eql(o.add(this.find(b.id).?), b.at)) {
                break null;
            }
        } else o;
    }
};

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var it = std.mem.tokenizeScalar(u8, input, '\n');

    var graph: Graph = .init(arena);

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

    const grid = try Grid.init(arena, graph);
    print("p1: {s}\n", .{grid.center()});

    for (0..2) |_| {
        for (0..4) |_| {
            grid.rotate();
            if (grid.origin()) |o| {
                const t = o.add(grid.find(target).?);
                print("p2: {d},{d}\n", .{ t.x, t.y });
                return;
            }
        }
        grid.transpose();
    }
}
