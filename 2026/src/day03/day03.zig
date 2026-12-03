const std = @import("std");

const Map = std.ArrayList([]const u8);

pub fn main(init: std.process.Init) !void {
    const alloc = init.gpa;
    const io = init.io;

    var map: Map = .empty;
    defer map.deinit(alloc);

    const input = try std.Io.Dir.cwd().readFileAlloc(
        io,
        "src/day03/input.txt",
        alloc,
        .unlimited,
    );
    defer alloc.free(input);

    try parse_input(alloc, input, &map);

    const num_squares = count_squares(&map);
    std.debug.print("part1: {d}\n", .{num_squares});
}

fn parse_input(
    alloc: std.mem.Allocator,
    input: []const u8,
    map: *Map,
) !void {
    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |line| {
        if (line.len == 0) continue;
        try map.append(alloc, line);
    }
}

fn count_squares(grid: *Map) u64 {
    const width = grid.items[0].len;
    const height = grid.items.len;
    const max_size = @min(width, height);
    std.debug.print("max_size: {d}\n", .{max_size});

    if (max_size < 2) return 0;

    var num_squares: u64 = 0;
    for (2..max_size + 1) |size| {
        num_squares += count_squares_with_size(grid, size);
    }

    return num_squares;
}

fn count_squares_with_size(grid: *Map, size: u64) u64 {
    const width = grid.items[0].len;
    const height = grid.items.len;

    var num_squares: u64 = 0;
    for (0..(height - size + 1)) |j| {
        for (0..(width - size + 1)) |i| {
            if (is_square(grid, i, j, size)) {
                num_squares += 1;
            }
        }
    }
    return num_squares;
}

fn is_square(
    grid: *Map,
    i: usize,
    j: usize,
    size: u64,
) bool {
    const I = i + size - 1;
    const J = j + size - 1;

    if (I >= grid.items[0].len) return false;
    if (J >= grid.items.len) return false;

    return (grid.items[j][i] == '#' and
        grid.items[j][I] == '#' and
        grid.items[J][I] == '#' and
        grid.items[J][i] == '#');
}

test "parse" {
    const input =
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
    ;
    var map: Map = .empty;
    defer {
        // QUESTION: Why don't I need to free this?
        // for (map.items) |line| {
        //     std.testing.allocator.free(line);
        // }
        map.deinit(std.testing.allocator);
    }

    try parse_input(std.testing.allocator, input, &map);

    for (map.items) |line| {
        std.debug.print("{s}\n", .{line});
    }
}

test "example_dense" {
    const input =
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
    ;
    var map: Map = .empty;
    defer map.deinit(std.testing.allocator);

    try parse_input(std.testing.allocator, input, &map);

    const num_squares = count_squares(&map);
    try std.testing.expectEqual(num_squares, 30);
    std.debug.print("num_squares: {d}\n", .{num_squares});
}

test "example_4small1large" {
    const input =
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ;
    var map: Map = .empty;
    defer map.deinit(std.testing.allocator);

    try parse_input(std.testing.allocator, input, &map);

    const num_squares = count_squares(&map);
    try std.testing.expectEqual(num_squares, 5);
    std.debug.print("num_squares: {d}\n", .{num_squares});
}
