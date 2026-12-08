const std = @import("std");
const days = @import("days/days.zig");
const debug = std.debug;
const utils = @import("utils/utils.zig");

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);

    if (args.len < 2) {
        debug.print("Usage: {s} <day> [part]\nExample: {s} 1 1\n", .{ args[0], args[0] });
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

    if (day < 1 or day > 12) return debug.print("Day must be between 1 and 12, got: {}\n", .{day});
    if (part) |p| if (p != 1 and p != 2) return debug.print("Part must be 1 or 2, got: {}\n", .{p});

    var buf: [32]u8 = undefined;
    const input_path = try std.fmt.bufPrint(&buf, "inputs/day{:0>2}.txt", .{day});

    const lines_data = utils.readLines(init.io, arena, input_path) catch |err| {
        debug.print("error reading input file: {}\n", .{err});
        return err;
    };
    const line_count = lines_data.lines.len;
    debug.print("read {} {s} from input file: {s}\n", .{ line_count, if (line_count == 1) "line" else "lines", input_path });

    for ([_]u8{ 1, 2 }) |p| {
        if (part != null and part.? != p) continue;
        const run = try runPart(init.io, arena, day, p, lines_data.lines);
        debug.print("--------------------------------\n", .{});
        debug.print("day {} part {}: {s}\n", .{ day, p, run.result });
        debug.print("took {f}\n", .{run.elapsed});
    }
}

fn runPart(io: std.Io, arena: std.mem.Allocator, day: u8, part: u8, lines: [][]const u8) !struct { result: []const u8, elapsed: std.Io.Duration } {
    const start = std.Io.Timestamp.now(io, .awake);
    var res_str: []const u8 = "";

    inline for (1..13) |d| {
        if (day == d) {
            const mod = @field(days, std.fmt.comptimePrint("day{d:0>2}", .{d}));
            inline for (.{ 1, 2 }) |p| {
                if (part == p) {
                    const raw = try if (p == 1) mod.part1(arena, lines) else mod.part2(arena, lines);
                    const fmt = if (@TypeOf(raw) == []const u8) "{s}" else "{any}";
                    res_str = try std.fmt.allocPrint(arena, fmt, .{raw});
                }
            }
        }
    }

    return .{
        .result = res_str,
        .elapsed = start.durationTo(std.Io.Timestamp.now(io, .awake)),
    };
}
