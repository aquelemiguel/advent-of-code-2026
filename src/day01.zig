const std = @import("std");
const print = std.debug.print;

const input = @embedFile("data/day01.txt");

const Occ = struct {
    id: u64,
    count: usize = 0,
};

fn greater(_: void, a: Occ, b: Occ) bool {
    return a.count > b.count;
}

fn getTotal(items: []Occ) u64 {
    var total: u64 = 1;
    for (items[0..3]) |item| {
        total *= item.id;
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    var it = std.mem.tokenizeScalar(u8, input, '\n');

    var map: std.AutoHashMap(u64, usize) = .init(init.gpa);
    defer map.deinit();

    while (it.next()) |token| {
        const key = try std.fmt.parseInt(u64, token, 10);
        const entry = try map.getOrPutValue(key, 0);
        entry.value_ptr.* += 1;
    }

    var entries: std.ArrayList(Occ) = .empty;
    defer entries.deinit(init.gpa);

    var map_it = map.iterator();
    while (map_it.next()) |entry| {
        try entries.append(init.gpa, .{
            .id = entry.key_ptr.*,
            .count = entry.value_ptr.*,
        });
    }

    std.mem.sort(Occ, entries.items, {}, greater);
    print("p1: {}\n", .{getTotal(entries.items)});

    std.mem.reverse(Occ, entries.items);
    print("p2: {}\n", .{getTotal(entries.items)});
}
