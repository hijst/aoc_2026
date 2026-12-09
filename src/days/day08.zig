const std = @import("std");
const utils = @import("../utils/utils.zig");
const dbg = std.debug.print;

const PasswordGenerator = struct {
    seed: []const u8,
    start: usize,
    length: usize,
    fn parse(allocator: std.mem.Allocator, lines: [][]const u8) !PasswordGenerator {
        var split_words = std.ArrayList([][]const u8).empty;
        for (lines) |line| {
            try split_words.append(allocator, try splitSpace(allocator, line));
        }

        const words = try split_words.toOwnedSlice(allocator);
        return .{ .seed = words[0][1], .start = try std.fmt.parseInt(usize, words[1][2], 10), .length = try std.fmt.parseInt(usize, words[2][2], 10) };
    }
};

pub fn part1(allocator: std.mem.Allocator, lines: [][]const u8) ![]const u8 {
    const pg = try PasswordGenerator.parse(allocator, lines);

    const grown = try grow(allocator, pg.seed, pg.start + pg.length);

    return grown[pg.start - 1 .. pg.start + pg.length - 1];
}

pub fn part2(allocator: std.mem.Allocator, lines: [][]const u8) ![]const u8 {
    const pg_safe = try PasswordGenerator.parse(allocator, lines);
    const start_base: i64 = @intCast(pg_safe.start);
    const length: i64 = @intCast(pg_safe.length);

    var pw: std.ArrayList(u8) = .empty;
    var i: i64 = start_base + 100000000000000 - 1; // 22
    const end: i64 = i + length;
    while (i < end) : (i += 1) {
        try pw.append(allocator, findCharAt(i, pg_safe.seed, @intCast(pg_safe.seed.len)));
    }

    return try pw.toOwnedSlice(allocator);
}

fn findCharAt(at: i64, seed: []const u8, offset: i64) u8 {
    if (at < seed.len) {
        return seed[@intCast(at)];
    }

    const i = at - offset; // 22 - 5 = 17
    var it: i64 = std.math.sqrt(@as(u64, @intCast(i * 2))); // 5
    if (it * (it + 1) <= i * 2) it += 1; // 5 * 6 <= 34 -> it == 6;
    const start = @divExact((it * (it - 1)), 2); // 15
    const j = i - start; // 2

    const n = it + it - 2 - j; // 10 - 2 = 8
    return findCharAt(n, seed, offset);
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
