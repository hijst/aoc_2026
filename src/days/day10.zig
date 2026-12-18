const std = @import("std");
const utils = @import("../utils/utils.zig");
const Order = std.math.Order;

const Grid = struct { grid: [][]const u8 };

const Point = struct {
    row: usize,
    col: usize,
    fn hash(self: *const Point, allocator: std.mem.Allocator) ![]const u8 {
        return try std.fmt.allocPrint(allocator, "({d},{d})", .{ self.*.row, self.*.col });
    }
};

const Move = struct { row: i64, col: i64 };

const MultiPos = struct {
    points: []Point,
    goals: []Point,
    fn hash(self: *const MultiPos, allocator: std.mem.Allocator) ![]const u8 {
        var res: std.ArrayList(u8) = .empty;
        for (self.points) |point| {
            try res.appendSlice(allocator, try point.hash(allocator));
        }
        return try res.toOwnedSlice(allocator);
    }

    fn sum(self: *const MultiPos) i64 {
        var dist: usize = 0;
        for (self.points, 0..) |point, i| {
            dist += self.goals[i].col -| point.col + self.goals[i].row -| point.row;
        }
        return @intCast(dist / self.points.len);
    }

    fn isFinish(self: *const MultiPos, grid: Grid) bool {
        for (self.points) |point| {
            if (grid.grid[point.row][point.col] != 'S') return false;
        }
        return true;
    }
};

const QueueEntry = struct { point: Point, depth: i64 };
const QueueItem = struct { mp: MultiPos, depth: i64 };

pub fn part1(allocator: std.mem.Allocator, lines: [][]const u8) !i64 {
    const grids: []Grid = try parseGrids(allocator, lines);

    var answer: i64 = 1;
    for (grids) |grid| {
        const gridResult = try solveGrid(allocator, grid);
        answer *= gridResult;
    }

    return answer;
}

pub fn part2(allocator: std.mem.Allocator, lines: [][]const u8) !i64 {
    const grids: []Grid = try parseGrids(allocator, lines);

    var answer: i64 = 1;
    for (grids) |grid| {
        std.debug.print("------ NEXT GRID ------\n", .{});
        const gridResult = try solveGrid2(allocator, grid);
        answer *= gridResult;
    }
    return answer;
}

fn solveGrid2(allocator: std.mem.Allocator, grid: Grid) !i64 {
    var items: std.ArrayList(Point) = .empty;
    var goals: std.ArrayList(Point) = .empty;
    for (grid.grid, 0..) |row, r| {
        for (row, 0..) |col, c| {
            if (col == '@') {
                try items.append(allocator, .{ .row = r, .col = c });
            }
            if (col == 'S') {
                try goals.append(allocator, .{ .row = r, .col = c });
            }
        }
    }
    const mp: MultiPos = .{ .points = try items.toOwnedSlice(allocator), .goals = try goals.toOwnedSlice(allocator) };
    return try multiAStar(allocator, grid, mp);
}

fn multiAStar(allocator: std.mem.Allocator, grid: Grid, mp: MultiPos) !i64 {
    const moves = [4]Move{ .{ .row = -1, .col = 0 }, .{ .row = 1, .col = 0 }, .{ .row = 0, .col = -1 }, .{ .row = 0, .col = 1 } };

    var seen = std.StringHashMap(i64).init(allocator);
    var pq: std.PriorityQueue(QueueItem, void, ascItems) = .empty;
    const start = QueueItem{ .mp = mp, .depth = 0 };
    try pq.push(allocator, start);
    try seen.put(try start.mp.hash(allocator), 0);
    while (pq.count() > 0) {
        // std.debug.print("queue length: {d}\n", .{pq.count()});
        const curr = pq.pop() orelse unreachable;
        const hash = try curr.mp.hash(allocator);
        // std.debug.print("curr hash: {s}\n", .{hash});
        if (curr.mp.isFinish(grid)) return curr.depth;
        if (seen.get(hash)) |depth| {
            if (depth < curr.depth) continue;
        }
        for (moves) |move| {
            const next = try makeMove(allocator, move, curr.mp, grid);
            const nextHash = try next.hash(allocator);
            // std.debug.print("trying move {any}\n", .{move});
            // std.debug.print("nextHash: {s}\n", .{nextHash});
            if (!seen.contains(nextHash) or curr.depth + 1 < seen.get(nextHash) orelse unreachable) {
                // std.debug.print("MAKING move {any}\n", .{move});
                try seen.put(nextHash, curr.depth + 1);
                try pq.push(allocator, .{ .mp = next, .depth = curr.depth + 1 });
            }
        }
    }
    return -1;
}

fn makeMove(allocator: std.mem.Allocator, move: Move, mp: MultiPos, grid: Grid) !MultiPos {
    var np: std.ArrayList(Point) = .empty;
    for (mp.points) |point| {
        const nr: i64 = @as(i64, @intCast(point.row)) + move.row;
        const nc: i64 = @as(i64, @intCast(point.col)) + move.col;
        const r: usize = @intCast(nr);
        const c: usize = @intCast(nc);
        if (grid.grid[r][c] != '#') {
            try np.append(allocator, .{ .row = r, .col = c });
        } else {
            try np.append(allocator, point);
        }
    }

    return .{ .points = try np.toOwnedSlice(allocator), .goals = mp.goals };
}

fn bfs(allocator: std.mem.Allocator, point: Point, grid: Grid) !i64 {
    const g = grid.grid;
    const h = g.len;
    const w = g[0].len;
    var seen = std.AutoHashMap(Point, void).init(allocator);
    var pq: std.PriorityQueue(QueueEntry, void, asc) = .empty;
    try pq.push(allocator, QueueEntry{ .point = point, .depth = 0 });
    while (pq.count() > 0) {
        const curr = pq.pop() orelse unreachable;
        try seen.put(curr.point, {});
        const nbs = try getNeighbours(allocator, curr.point, h, w);
        for (nbs) |nb| {
            if (g[nb.row][nb.col] == '@') return curr.depth + 1;
            if (g[nb.row][nb.col] == '.' and !seen.contains(nb)) {
                try pq.push(allocator, QueueEntry{ .point = nb, .depth = curr.depth + 1 });
            }
        }
    }
    return -1;
}

fn getNeighbours(allocator: std.mem.Allocator, point: Point, h: usize, w: usize) ![]Point {
    var result: std.ArrayList(Point) = .empty;
    if (point.row > 0) try result.append(allocator, .{ .row = point.row -| 1, .col = point.col });
    if (point.col > 0) try result.append(allocator, .{ .row = point.row, .col = point.col -| 1 });
    if (point.row < h - 1) try result.append(allocator, .{ .row = point.row + 1, .col = point.col });
    if (point.col < w - 1) try result.append(allocator, .{ .row = point.row, .col = point.col + 1 });
    return result.toOwnedSlice(allocator);
}

fn solveGrid(allocator: std.mem.Allocator, grid: Grid) !i64 {
    var res: i64 = 0;
    for (grid.grid, 0..) |line, row| {
        for (line, 0..) |char, col| {
            if (char == 'S') {
                res += try bfs(allocator, .{ .row = row, .col = col }, grid);
            }
        }
    }
    return res;
}

fn parseGrids(allocator: std.mem.Allocator, lines: [][]const u8) ![]Grid {
    var curr: std.ArrayList([]const u8) = .empty;
    var res: std.ArrayList(Grid) = .empty;
    for (lines) |line| {
        if (line.len == 0) {
            const grid = try curr.toOwnedSlice(allocator);
            try res.append(allocator, Grid{ .grid = grid });
        } else {
            try curr.append(allocator, line);
        }
    }
    const lastGrid = try curr.toOwnedSlice(allocator);
    try res.append(allocator, Grid{ .grid = lastGrid });
    return try res.toOwnedSlice(allocator);
}

fn asc(_: void, a: QueueEntry, b: QueueEntry) Order {
    return std.math.order(a.depth, b.depth);
}

fn ascItems(_: void, a: QueueItem, b: QueueItem) Order {
    const wa = a.depth + a.mp.sum();
    const wb = b.depth + b.mp.sum();
    return std.math.order(wa, wb);
}
