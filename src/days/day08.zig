const std = @import("std");
const utils = @import("../utils/utils.zig");
const dbg = std.debug.print;

pub fn part1(allocator: std.mem.Allocator, lines: [][]const u8) ![]const u8 {
    var split_words = std.ArrayList([][]const u8).empty;
    for (lines) |line| {
        try split_words.append(allocator, try splitSpace(allocator, line));
    }

    const words = try split_words.toOwnedSlice(allocator);

    const seed = words[0][1];
    const start = try std.fmt.parseInt(usize, words[1][2], 10);
    const length = try std.fmt.parseInt(usize, words[2][2], 10);

    const base = try grow(allocator, seed, start + length);

    return base[start - 1 .. start + length - 1];
}

pub fn part2(allocator: std.mem.Allocator, lines: [][]const u8) !i64 {
    _ = allocator;
    _ = lines;

    // TODO: Implement part 2
    return 0;
}

fn grow(allocator: std.mem.Allocator, seed: []const u8, length: usize) ![]const u8 {
    var result = std.ArrayList(u8).empty;
    try result.appendSlice(allocator, seed);

    var i: usize = 1;

    while (result.items.len < length) {
        const ext = result.items[i - 1 .. 2 * i - 1];

        for (0..ext.len) |j| {
            try result.append(allocator, ext[ext.len - 1 - j]);
        }

        i += 1;
    }

    return result.toOwnedSlice(allocator);
}

fn splitSpace(allocator: std.mem.Allocator, line: []const u8) ![][]const u8 {
    var split = std.mem.splitScalar(u8, line, ' ');
    var result = std.ArrayList([]const u8).empty;
    while (split.next()) |word| {
        try result.append(allocator, word);
    }
    return result.toOwnedSlice(allocator);
}
