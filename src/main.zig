const std = @import("std");
const days = @import("days/days.zig");
const expect = std.testing.expect;
const debug = std.debug;
const utils = @import("utils/utils.zig");

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);

    if (args.len < 2) {
        debug.print("Usage: {s} <day> [part]\n", .{args[0]});
        debug.print("Example: {s} 1 1\n", .{args[0]});
        return;
    }

    const day = std.fmt.parseInt(u8, args[1], 10) catch {
        debug.print("Invalid day number: {s}\n", .{args[1]});
        return;
    };

    const part: ?u8 = if (args.len >= 3)
        std.fmt.parseInt(u8, args[2], 10) catch {
            debug.print("Invalid part number: {s}\n", .{args[2]});
            return;
        }
    else
        null;

    if (day < 1 or day > 12) {
        debug.print("Day must be between 1 and 12, got: {}\n", .{day});
        return;
    }

    if (part) |p| if (p != 1 and p != 2) {
        debug.print("Part must be 1 or 2, got: {}\n", .{p});
        return;
    };

    var buf: [32]u8 = undefined;
    const input_path = try std.fmt.bufPrint(&buf, "inputs/day{:0>2}.txt", .{day});

    const lines_data = utils.readLines(init.io, arena, input_path) catch |err| {
        debug.print("error reading input file: {}\n", .{err});
        return err;
    };
    debug.print("read {} lines from input file: {s}\n\n", .{ lines_data.lines.len, input_path });

    for ([_]u8{ 1, 2 }) |p| {
        if (part != null and part.? != p) continue;
        const run = try runPart(init.io, arena, day, p, lines_data.lines);
        debug.print("day {} part {}: {}\n", .{ day, p, run.result });
        debug.print("took {}ms\n", .{run.ms});
    }
}

fn runPart(io: std.Io, arena: std.mem.Allocator, day: u8, part: u8, lines: [][]const u8) !struct { result: i64, ms: i64 } {
    const start = std.Io.Timestamp.now(io, .awake);
    const result = try switch (day) {
        1 => if (part == 1) days.day01.part1(arena, lines) else days.day01.part2(arena, lines),
        2 => if (part == 1) days.day02.part1(arena, lines) else days.day02.part2(arena, lines),
        3 => if (part == 1) days.day03.part1(arena, lines) else days.day03.part2(arena, lines),
        4 => if (part == 1) days.day04.part1(arena, lines) else days.day04.part2(arena, lines),
        5 => if (part == 1) days.day05.part1(arena, lines) else days.day05.part2(arena, lines),
        6 => if (part == 1) days.day06.part1(arena, lines) else days.day06.part2(arena, lines),
        7 => if (part == 1) days.day07.part1(arena, lines) else days.day07.part2(arena, lines),
        8 => if (part == 1) days.day08.part1(arena, lines) else days.day08.part2(arena, lines),
        9 => if (part == 1) days.day09.part1(arena, lines) else days.day09.part2(arena, lines),
        10 => if (part == 1) days.day10.part1(arena, lines) else days.day10.part2(arena, lines),
        11 => if (part == 1) days.day11.part1(arena, lines) else days.day11.part2(arena, lines),
        12 => if (part == 1) days.day12.part1(arena, lines) else days.day12.part2(arena, lines),
        else => unreachable,
    };
    const elapsed = start.durationTo(std.Io.Timestamp.now(io, .awake));
    return .{ .result = result, .ms = elapsed.toMilliseconds() };
}

test "run all unit tests" {
    std.testing.refAllDecls(days);
}
