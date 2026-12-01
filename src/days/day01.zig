const std = @import("std");
const utils = @import("../utils/utils.zig");

pub fn part1(allocator: std.mem.Allocator, lines: [][]const u8) !i64 {
    const ids = try allocator.alloc(i64, lines.len - 1);
    defer allocator.free(ids);

    for (lines, 0..) |line, i| {
        const t = std.mem.trim(u8, line, " \r\n");
        if (t.len == 0) continue;
        ids[i] = try std.fmt.parseInt(i64, t, 10);
    }

    var idCounts: std.array_hash_map.Auto(i64, i64) = .empty;
    defer idCounts.deinit(allocator);

    for (ids) |id| {
        const cur = idCounts.get(id) orelse 0;
        try idCounts.put(allocator, id, cur + 1);
    }

    const Ctx = struct {
        vals: []i64,
        pub fn lessThan(ctx: @This(), a: usize, b: usize) bool {
            return ctx.vals[a] > ctx.vals[b];
        }
    };

    idCounts.sort(Ctx{ .vals = idCounts.values() });

    const keysByFrequency = idCounts.keys();

    return keysByFrequency[0] * keysByFrequency[1] * keysByFrequency[2];
}

pub fn part2(allocator: std.mem.Allocator, lines: [][]const u8) !i64 {
    const ids = try allocator.alloc(i64, lines.len - 1);
    defer allocator.free(ids);

    for (lines, 0..) |line, i| {
        const t = std.mem.trim(u8, line, " \r\n");
        if (t.len == 0) continue;
        ids[i] = try std.fmt.parseInt(i64, t, 10);
    }

    var idCounts: std.array_hash_map.Auto(i64, i64) = .empty;
    defer idCounts.deinit(allocator);

    for (ids) |id| {
        const cur = idCounts.get(id) orelse 0;
        try idCounts.put(allocator, id, cur + 1);
    }

    const Ctx = struct {
        vals: []i64,
        pub fn lessThan(ctx: @This(), a: usize, b: usize) bool {
            return ctx.vals[a] < ctx.vals[b];
        }
    };

    idCounts.sort(Ctx{ .vals = idCounts.values() });

    const keysByFrequency = idCounts.keys();

    return keysByFrequency[0] * keysByFrequency[1] * keysByFrequency[2];
}

test "day01 part1 example" {
    const allocator = std.testing.allocator;
    // TODO: Add test with example input
    _ = allocator;
}

test "day01 part2 example" {
    const allocator = std.testing.allocator;
    // TODO: Add test with example input
    _ = allocator;
}
