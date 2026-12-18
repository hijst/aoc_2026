const std = @import("std");
const utils = @import("../utils/utils.zig");

const Operation = enum { subtract, add };
const Condition = enum { gt, lt };
const Predicate = struct { condition: Condition, value: i64 };
const Instruction = struct {
    operation: Operation,
    value: i64,
    predicate: ?Predicate,
    fn parse(allocator: std.mem.Allocator, line: []const u8) !Instruction {
        var split = std.mem.splitScalar(u8, line, ' ');
        var words_raw: std.ArrayList([]const u8) = .empty;
        while (split.next()) |word| {
            try words_raw.append(allocator, word);
        }
        const words = try words_raw.toOwnedSlice(allocator);
        const operation: Operation = if (words[3][0] == '+') .add else .subtract;
        const value_raw = if (operation == .add) words[4] else words[2];
        const value = try std.fmt.parseInt(i64, value_raw, 10);
        if (words.len < 6) return Instruction{ .operation = operation, .value = value, .predicate = null };

        const condition: Condition = if (words[7][0] == '<') .lt else .gt;
        const predicate_value = try std.fmt.parseInt(i64, words[8], 10);
        return Instruction{ .operation = operation, .value = value, .predicate = Predicate{ .condition = condition, .value = predicate_value } };
    }
};

pub fn part1(allocator: std.mem.Allocator, lines: [][]const u8) !i64 {
    const instructions = try parseInstructions(allocator, lines);

    var acc: i64 = 2026;

    for (instructions) |instruction| {
        acc = apply(instruction, acc);
    }

    return acc;
}

pub fn part2(allocator: std.mem.Allocator, lines: [][]const u8) !i64 {
    _ = allocator;
    _ = lines;

    return 0;
}

fn parseInstructions(allocator: std.mem.Allocator, lines: [][]const u8) ![]Instruction {
    var instructions: std.ArrayList(Instruction) = .empty;
    for (lines) |line| {
        try instructions.append(allocator, try Instruction.parse(allocator, line));
    }
    return try instructions.toOwnedSlice(allocator);
}

fn apply(instruction: Instruction, acc: i64) i64 {
    const p = instruction.predicate;
    if (p != null and p.?.condition == .gt and acc <= p.?.value) return acc;
    if (p != null and p.?.condition == .lt and acc >= p.?.value) return acc;

    if (instruction.operation == .add) return acc + instruction.value;
    return instruction.value - acc;
}
