const std = @import("std");
const utils = @import("../utils/utils.zig");

const Combination = struct { first: usize, second: usize };
const Point = struct { x: usize, y: usize };

pub fn part1(allocator: std.mem.Allocator, lines: [][]const u8) !i64 {
    const h = lines.len;

    var answer: i64 = 0;
    for (lines, 0..) |line, row| {
        const combinations = try getCombinations(allocator, line);
        for (combinations) |c| {
            const dist_x: usize = c.second - c.first;
            const other = row + dist_x;
            if (other < h) {
                if (lines[other][c.first] == '#' and lines[other][c.second] == '#') {
                    answer += 1;
                }
            }
        }
    }

    return answer;
}

pub fn part2(allocator: std.mem.Allocator, lines: [][]const u8) !i64 {
    var answer: i64 = 0;
    const h = lines.len;

    var points: std.ArrayList(Point) = .empty;

    for (lines, 0..) |line, row| {
        for (line, 0..) |item, col| {
            if (item == '#') {
                try points.append(allocator, .{ .x = col, .y = row });
            }
        }
    }

    for (points.items, 0..) |f, i| {
        for (points.items[i + 1 ..]) |s| {
            if (s.x > f.x) {
                const x_diff = s.x - f.x;
                const y_diff = s.y - f.y;

                if (f.x >= y_diff and s.y + x_diff < h) {
                    if (lines[f.y + x_diff][f.x - y_diff] == '#' and lines[s.y + x_diff][s.x - y_diff] == '#') {
                        answer += 1;
                    }
                }
            }
        }
    }

    return answer;
}

fn getCombinations(allocator: std.mem.Allocator, row: []const u8) ![]Combination {
    var result: std.ArrayList(Combination) = .empty;
    for (row, 0..) |vertex, i| {
        if (vertex == '#') {
            for (row[i + 1 ..], i + 1..) |other, j| {
                if (other == '#') {
                    try result.append(allocator, Combination{ .first = i, .second = j });
                }
            }
        }
    }
    return result.toOwnedSlice(allocator);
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
