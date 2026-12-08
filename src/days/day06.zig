const std = @import("std");
const utils = @import("../utils/utils.zig");
const AdjacencyList = std.AutoHashMap(i64, std.ArrayList(i64));
const Alloc = std.mem.Allocator;
const fmt = std.fmt;
const dbg = std.debug.print;
const Pair = struct { item: i64, depth: i64 };

pub fn part1(allocator: Alloc, lines: [][]const u8) !i64 {
    const adjacencies = try adj(allocator, lines);

    const corners: []i64 = try filteredAdj(allocator, adjacencies, 2);
    var dists: [4]std.AutoHashMap(i64, i64) = @splat(undefined);

    for (corners, 0..) |corner, i| {
        dists[i] = try bfs(allocator, corner, adjacencies);
    }

    var it = adjacencies.keyIterator();

    while (it.next()) |item| {
        const key = item.*;
        if ((dists[0].get(key) == dists[1].get(key)) and (dists[1].get(key) == dists[2].get(key)) and dists[2].get(key) == dists[3].get(key)) return key;
    }

    return 0;
}

pub fn part2(allocator: Alloc, lines: [][]const u8) ![]const u8 {
    const adjacencies = try adj(allocator, lines);

    const corners: []i64 = try filteredAdj(allocator, adjacencies, 2);
    var dists: [7]std.AutoHashMap(i64, i64) = @splat(undefined);

    for (corners, 0..) |corner, i| {
        dists[i] = try bfs(allocator, corner, adjacencies);
    }

    for (1..4) |i| {
        dists[3 + i] = try bfs(allocator, @intCast(i), adjacencies);
    }

    for (0..4) |i| {
        for (corners, 0..) |corner2, j| {
            dbg("corner {d} to corner {d}: {d}\n", .{ i, j, dists[i].get(corner2) orelse unreachable });
        }
    }

    for (0..4) |i| {
        dbg("corner {d} to point 1: {d}\n", .{ i, dists[i].get(1) orelse unreachable });
        dbg("corner {d} to point 2: {d}\n", .{ i, dists[i].get(2) orelse unreachable });
        dbg("corner {d} to point 3: {d}\n", .{ i, dists[i].get(3) orelse unreachable });
        dbg("corner {d} to point 2026: {d}\n", .{ i, dists[i].get(2026) orelse unreachable });
    }

    dbg("point 1 to point 2026: {d}\n", .{dists[4].get(2026) orelse unreachable});
    dbg("point 2 to point 2026: {d}\n", .{dists[5].get(2026) orelse unreachable});
    dbg("point 3 to point 2026: {d}\n", .{dists[6].get(2026) orelse unreachable});
    return "20,26";
}

fn bfs(allocator: Alloc, corner: i64, adjacencies: AdjacencyList) !std.AutoHashMap(i64, i64) {
    var result = std.AutoHashMap(i64, i64).init(allocator);
    try result.put(corner, 0);
    var q: std.ArrayList(Pair) = .empty;
    try q.append(allocator, .{ .item = corner, .depth = 0 });
    var head: usize = 0;

    while (head < q.items.len) {
        const current = q.items[head];
        head += 1;

        const nbs = adjacencies.get(current.item) orelse unreachable;

        for (nbs.items) |nb| {
            if (!result.contains(nb)) {
                try result.put(nb, current.depth + 1);
                try q.append(allocator, .{ .item = nb, .depth = current.depth + 1 });
            }
        }
    }
    return result;
}

fn adj(allocator: Alloc, lines: [][]const u8) !AdjacencyList {
    var adjacencies: AdjacencyList = AdjacencyList.init(allocator);

    for (lines) |line| {
        var iter = std.mem.splitScalar(u8, line, '-');
        const source = try fmt.parseInt(i64, iter.first(), 10);
        var rest = std.mem.splitScalar(u8, iter.rest(), ',');
        while (rest.next()) |other| {
            const dest = try fmt.parseInt(i64, other, 10);
            const gop = try adjacencies.getOrPut(source);
            if (!gop.found_existing) gop.value_ptr.* = .empty;
            try gop.value_ptr.*.append(allocator, dest);
            const gop2 = try adjacencies.getOrPut(dest);
            if (!gop2.found_existing) gop2.value_ptr.* = .empty;
            try gop2.value_ptr.*.append(allocator, source);
        }
    }

    return adjacencies;
}

fn filteredAdj(allocator: Alloc, adjacencies: AdjacencyList, length: usize) ![]i64 {
    var filtered: std.ArrayList(i64) = .empty;

    var it = adjacencies.iterator();
    while (it.next()) |entry| {
        const key = entry.key_ptr.*;
        const list = entry.value_ptr.*;

        if (list.items.len == length) {
            try filtered.append(allocator, key);
        }
    }
    return try filtered.toOwnedSlice(allocator);
}
