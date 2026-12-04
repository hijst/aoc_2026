const std = @import("std");
const utils = @import("../utils/utils.zig");

pub fn part1(allocator: std.mem.Allocator, lines: [][]const u8) !i64 {
    var answer: i64 = 0;

    for (lines) |barcode| {
        const shortestPattern: usize = try findShortestPattern(allocator, barcode);
        answer += @intCast(shortestPattern);
    }

    return answer;
}

pub fn part2(allocator: std.mem.Allocator, lines: [][]const u8) !i64 {
    const barcode: []const u8 = try std.mem.concat(allocator, u8, lines);
    const shortestPattern = try findShortestPattern(allocator, barcode);

    return @intCast(shortestPattern);
}

fn findShortestPattern(allocator: std.mem.Allocator, barcode: []const u8) !usize {
    var shortest: usize = 1;

    outer: while (true) {
        var pattern = try allocator.alloc(u8, shortest);
        @memset(pattern, '?');

        for (barcode, 0..) |char, i| {
            const pos = i % shortest;
            if (char == '?') continue;
            if (pattern[pos] == '?' or pattern[pos] == char) {
                pattern[pos] = char;
            } else { // pattern impossible: try longer pattern
                shortest += 1;
                continue :outer;
            }
        }
        break; // last checked pattern was valid: exit
    }
    return shortest;
}
