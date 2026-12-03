const std = @import("std");

const waypoints = "roygbv";
const waypoints_rev = "rvbgyo";

pub fn main(init: std.process.Init) !void {
    var allocator: std.heap.DebugAllocator(.{}) = .init;
    defer _ = allocator.deinit();

    const alloc = allocator.allocator();

    const cwd = std.Io.Dir.cwd();
    const input = try cwd.readFileAlloc(
        init.io,
        "src/day02/input.txt",
        alloc,
        .unlimited,
    );
    defer alloc.free(input);

    const program = std.mem.trim(u8, input, " \n");
    const part1 = solve(program);
    std.debug.print("part1: {d}\n", .{part1});

    const rearranged = try rearrange(alloc, program);
    defer alloc.free(rearranged);

    const part2 = solve(rearranged);
    std.debug.print("part2: {d}\n", .{part2});
}

fn solve(program: []const u8) u64 {
    var dist: u64 = 0;
    var current: u64 = 0;
    for (program) |goal| {
        while (true) {
            dist += 1;
            current = @mod(current + 1, waypoints.len);
            if (waypoints[current] == goal) break;
        }
    }
    return dist;
}

fn rearrange(
    alloc: std.mem.Allocator,
    program: []const u8,
) ![]const u8 {
    var counts: std.AutoHashMap(u8, u64) = .init(alloc);
    defer counts.deinit();

    try counts.ensureTotalCapacity(@intCast(program.len));
    for (program) |goal| {
        const count = counts.get(goal) orelse 0;
        counts.putAssumeCapacity(goal, count + 1);
    }

    var result = try alloc.alloc(u8, program.len);
    var len: usize = 0;

    for (waypoints_rev) |goal| {
        const count = counts.get(goal) orelse 0;
        if (count > 0) {
            @memset(result[len..][0..count], goal);
            len += count;
        }
    }

    return result;
}

test "example1" {
    try std.testing.expectEqual(solve("roygbv"), 11);
    try std.testing.expectEqual(solve("vbgyor"), 30);
    try std.testing.expectEqual(solve("vvvvvv"), 35);
}

test "rearrange" {
    const alloc = std.testing.allocator;

    const result = try rearrange(alloc, "rybryb");
    defer alloc.free(result);

    try std.testing.expectEqualStrings(result, "rrbbyy");
}
