const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var allocator: std.heap.DebugAllocator(.{}) = .init;
    defer _ = allocator.deinit();

    const alloc = allocator.allocator();

    const cwd = std.Io.Dir.cwd();
    const input = try cwd.readFileAlloc(
        init.io,
        "src/day01/input.txt",
        alloc,
        .unlimited,
    );
    defer alloc.free(input);

    try part1(alloc, input);
    try part2(alloc, input);
}

fn part1(
    alloc: std.mem.Allocator,
    input: []const u8,
) !void {
    var counts: std.ArrayList(Entry) = .empty;
    defer counts.deinit(alloc);
    try get_ordered_counts(alloc, input, &counts);

    const top3 = counts.items[(counts.items.len - 3)..counts.items.len];
    const score = get_score(top3);

    std.debug.print("part1: {d}\n", .{score});
}

fn part2(
    alloc: std.mem.Allocator,
    input: []const u8,
) !void {
    var counts: std.ArrayList(Entry) = .empty;
    defer counts.deinit(alloc);
    try get_ordered_counts(alloc, input, &counts);

    const bottom3 = counts.items[0..3];
    const score = get_score(bottom3);

    std.debug.print("part2: {d}\n", .{score});
}

// ==== Helpers ====

const Entry = struct { id: u32, count: u32 };

fn get_ordered_counts(
    alloc: std.mem.Allocator,
    input: []const u8,
    counts: *std.ArrayList(Entry),
) !void {
    var ids: std.ArrayList(u32) = .empty;
    defer ids.deinit(alloc);
    try parse_input(alloc, input, &ids);

    var counter: std.AutoHashMap(u32, u32) = .init(alloc);
    defer counter.deinit();

    for (ids.items) |id| {
        const count = counter.get(id) orelse 0;
        try counter.put(id, count + 1);
    }

    try counts.ensureTotalCapacity(alloc, counter.count());
    var it = counter.iterator();
    while (it.next()) |entry| {
        counts.appendAssumeCapacity(.{
            .id = entry.key_ptr.*,
            .count = entry.value_ptr.*,
        });
    }

    std.mem.sortUnstable(Entry, counts.items, {}, struct {
        fn lessThan(_: void, a: Entry, b: Entry) bool {
            return a.count < b.count;
        }
    }.lessThan);
}

fn parse_input(
    alloc: std.mem.Allocator,
    input: []const u8,
    result: *std.ArrayList(u32),
) !void {
    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |line| {
        if (line.len == 0) continue;
        const value = try std.fmt.parseInt(u32, line, 10);
        try result.append(alloc, value);
    }
}

fn get_score(entries: []Entry) u32 {
    var score: u32 = 1;
    for (entries) |e| score *= e.id;
    return score;
}

const example: []const u8 =
    \\57
    \\57
    \\55
    \\57
    \\76
    \\78
    \\57
    \\45
    \\43
    \\78
    \\43
    \\76
    \\43
    \\78
    \\57
    \\45
    \\57
    \\76
    \\43
    \\43
    \\76
;
