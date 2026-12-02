const std = @import("std");
const utils = @import("../utils/utils.zig");

pub fn part1(allocator: std.mem.Allocator, lines: [][]const u8) !i64 {
    _ = allocator;

    const colorToValue = std.StaticStringMap(i64).initComptime(.{ .{ "r", 0 }, .{ "o", 1 }, .{ "y", 2 }, .{ "g", 3 }, .{ "b", 4 }, .{ "v", 5 } });

    const program = lines[0];

    var cur: i64 = 0;
    var answer: i64 = 0;

    for (program) |instruction| {
        const next = colorToValue.get(&.{instruction}).?;

        answer += switch (std.math.order(cur, next)) {
            .eq => 6,
            .lt => next - cur,
            .gt => 6 - (cur - next),
        };

        cur = next;
    }

    return answer;
}

pub fn part2(allocator: std.mem.Allocator, lines: [][]const u8) !i64 {
    _ = allocator;

    const program = lines[0];

    const full_steps = @as(i64, @intCast(program.len)) - 5;

    return full_steps * 6 + 25;
}

test "day01 part1 example" {
    const allocator = std.testing.allocator;
    _ = allocator;
}

test "day01 part2 example" {
    const allocator = std.testing.allocator;
    _ = allocator;
}
