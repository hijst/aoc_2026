const std = @import("std");
const Io = std.Io;

pub fn readFile(io: Io, allocator: std.mem.Allocator, path: []const u8) ![]u8 {
    const file = Io.Dir.cwd().openFile(io, path, .{}) catch |err| switch (err) {
        error.FileNotFound => {
            std.debug.print("Input file not found: {s}\n", .{path});
            return err;
        },
        else => return err,
    };
    defer file.close(io);

    const file_size = try file.length(io);
    const contents = try allocator.alloc(u8, file_size);
    errdefer allocator.free(contents);
    const n = try file.readPositionalAll(io, contents, 0);
    if (n != contents.len) return error.EndOfStream;
    return contents;
}

pub const LinesData = struct {
    buffer: []u8,
    lines: [][]const u8,
};

pub fn readLines(io: Io, allocator: std.mem.Allocator, path: []const u8) !LinesData {
    // Limit file size to avoid OOM on massive files (100MB here).
    // Use .unlimited for no limit.
    const max_size = 100 * 1024 * 1024;
    const file_content = try Io.Dir.cwd().readFileAlloc(io, path, allocator, .limited(max_size));
    errdefer allocator.free(file_content);

    var lines = try std.ArrayList([]const u8).initCapacity(allocator, 1000);
    errdefer lines.deinit(allocator);

    // Strip trailing newline(s) so we don't get a phantom empty last line.
    const trimmed = std.mem.trimEnd(u8, file_content, "\r\n");
    var it = std.mem.splitScalar(u8, trimmed, '\n');
    while (it.next()) |line| {
        try lines.append(allocator, line);
    }

    const lines_slice = try lines.toOwnedSlice(allocator);

    return LinesData{
        .buffer = file_content,
        .lines = lines_slice,
    };
}

pub fn freeLines(allocator: std.mem.Allocator, lines_data: LinesData) void {
    allocator.free(lines_data.buffer);
    allocator.free(lines_data.lines);
}

// parseLines is unchanged

pub fn readNumbers(io: Io, allocator: std.mem.Allocator, path: []const u8) ![]i32 {
    const contents = try readFile(io, allocator, path);
    defer allocator.free(contents);
    // ... rest unchanged
}

test "input reading functions" {
    const testing = std.testing;
    const allocator = testing.allocator;
    const io = testing.io;

    const test_file = "test_input.txt";
    const test_content = "123\n456\n789\n";

    try Io.Dir.cwd().writeFile(io, .{ .sub_path = test_file, .data = test_content });
    defer Io.Dir.cwd().deleteFile(io, test_file) catch {};

    const numbers = try readNumbers(io, allocator, test_file);
    defer allocator.free(numbers);
    // ... expectations unchanged
}
