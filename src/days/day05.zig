const std = @import("std");
const dbg = std.debug.print;
const fmt = std.fmt;
const utils = @import("../utils/utils.zig");

const IntSet = std.AutoHashMap(i64, void);

pub fn part1(allocator: std.mem.Allocator, lines: [][]const u8) !i64 {
    var arr: std.ArrayList([]const u8) = .empty;
    var it = std.mem.splitScalar(u8, lines[0], ' ');
    while (it.next()) |op| {
        try arr.append(allocator, op);
    }

    const ops = try arr.toOwnedSlice(allocator);
    var set = IntSet.init(allocator);

    for (ops) |op1| {
        for (ops) |op2| {
            for (ops) |op3| {
                var num: i64 = 0;
                num = apply(allocator, op1, num);
                num = apply(allocator, op2, num);
                num = apply(allocator, op3, num);
                try set.put(num, {});
            }
        }
    }

    return sumSet(set);
}

pub fn part2(allocator: std.mem.Allocator, lines: [][]const u8) !i64 {
    var arr: std.ArrayList([]const u8) = .empty;
    var it = std.mem.splitScalar(u8, lines[0], ' ');
    while (it.next()) |op| {
        try arr.append(allocator, op);
    }

    const ops = try arr.toOwnedSlice(allocator);
    var set = IntSet.init(allocator);
    var set2 = IntSet.init(allocator);
    try set2.put(0, {});
    var depth: i64 = 0;

    while (set.count() != set2.count()) {
        depth += 1;
        set = try set2.clone();
        var key_it = set.keyIterator();
        while (key_it.next()) |key_ptr| {
            for (ops) |op| {
                const base: i64 = key_ptr.*;
                const num = safeApply(allocator, op, base);
                try set2.put(num, {});
            }
        }
    }
    dbg("depth: {d}\n", .{depth});

    return sumSet(set2);
}

fn sumSet(set: IntSet) i64 {
    var answer: i64 = 0;
    var iter = set.keyIterator();
    while (iter.next()) |key_ptr| {
        answer += key_ptr.*;
    }

    return answer;
}

fn safeApply(allocator: std.mem.Allocator, op: []const u8, num: i64) i64 {
    const result = apply(allocator, op, num);
    return if (result > 9999) num else result;
}

fn apply(allocator: std.mem.Allocator, op: []const u8, num: i64) i64 {
    if (op[1] == '*') return num * toInt(op[2]);
    if (op[1] == '/') return @divFloor(num, toInt(op[2]));
    if (op[1] == 'o') return asOctal(allocator, num) catch unreachable;
    if (op[1] == 'b') return @divFloor(num, 10);
    if (op[2] == '-') return replaceDigits(allocator, op[1], op[4], num) catch unreachable;
    return num * 10 + toInt(op[1]);
}

fn toInt(char: u8) i64 {
    return fmt.parseInt(i64, &[_]u8{char}, 10) catch unreachable;
}

fn appendDigit(digit: i64, num: i64) i64 {
    return 10 * num + digit;
}

fn replaceDigits(allocator: std.mem.Allocator, from: u8, to: u8, num: i64) !i64 {
    const asString = try allocator.print("{d}", .{num});
    std.mem.replaceScalar(u8, asString, from, to);
    return fmt.parseInt(i64, asString, 10);
}

fn asOctal(allocator: std.mem.Allocator, num: i64) !i64 {
    const octalString = try allocator.print("{o}", .{num});
    return fmt.parseInt(i64, octalString, 10);
}
