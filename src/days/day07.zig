const std = @import("std");
const utils = @import("../utils/utils.zig");

const Point = struct {
    x: i64,
    y: i64,
    pub fn parse(token: []const u8) Point {
        var split = std.mem.splitScalar(u8, token, ',');
        return .{
            .x = std.fmt.parseInt(i64, split.first(), 10) catch unreachable,
            .y = std.fmt.parseInt(i64, split.rest(), 10) catch unreachable,
        };
    }

    pub fn add(self: Point, other: Point) Point {
        return .{ .x = self.x + other.x, .y = self.y + other.y };
    }
};
const dbg = std.debug.print;
const StringWordsMap = std.StringHashMap([]const []const u8);
const PointMap = std.StringHashMap(Point);

pub fn part1(allocator: std.mem.Allocator, lines: [][]const u8) ![]const u8 {
    const instructions = try getInstructions(allocator, lines);
    var map = PointMap.init(allocator);

    const answer = try getPosition("SHOVEL", instructions, &map);

    return std.fmt.allocPrint(allocator, "{d},{d}", .{ answer.x, answer.y });
}

pub fn part2(allocator: std.mem.Allocator, lines: [][]const u8) ![]const u8 {
    const instructions = try getInstructions(allocator, lines);
    var map = PointMap.init(allocator);

    const answer = try getPosition("X", instructions, &map);

    return std.fmt.allocPrint(allocator, "{d},{d}", .{ answer.x, answer.y });
}

fn getPosition(name: []const u8, instructions: StringWordsMap, map: *PointMap) error{OutOfMemory}!Point {
    if (map.get(name)) |cached_point| {
        return cached_point;
    }

    const cur_ins = instructions.get(name) orelse unreachable;
    var point: Point = undefined;

    if (eql(cur_ins[1], "between")) {
        const p1: Point = try getPosition(cur_ins[2], instructions, map);
        const p2: Point = try getPosition(cur_ins[4], instructions, map);
        point = .{ .x = @divExact(p1.x + p2.x, 2), .y = @divExact(p1.y + p2.y, 2) };
    } else if (eql(cur_ins[1], "at")) {
        point = Point.parse(cur_ins[2]);
    } else {
        const move_by = Point.parse(cur_ins[1]);
        const from = try getPosition(cur_ins[3], instructions, map);
        point = from.add(move_by);
    }

    try map.put(name, point);

    return point;
}

fn eql(s1: []const u8, s2: []const u8) bool {
    return std.mem.eql(u8, s1, s2);
}

fn getInstructions(allocator: std.mem.Allocator, lines: [][]const u8) !StringWordsMap {
    var result = StringWordsMap.init(allocator);

    for (lines) |line| {
        var split = std.mem.splitScalar(u8, line, ' ');
        const id = split.first();
        var rest = std.ArrayList([]const u8).empty;
        while (split.next()) |word| {
            try rest.append(allocator, word);
        }
        try result.put(id, try rest.toOwnedSlice(allocator));
    }

    return result;
}
