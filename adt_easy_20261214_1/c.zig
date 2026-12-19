const std = @import("std");

pub fn main() !void {
    var read_buf: [1024]u8 = undefined;
    var write_buf: [1024]u8 = undefined;

    var file_reader = std.fs.File.stdin().reader(&read_buf);
    var file_writer = std.fs.File.stdout().writer(&write_buf);

    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    const allocator = arena.allocator();

    const reader = &file_reader.interface;
    const writer = &file_writer.interface;

    const N = try iin(reader);

    var S: [][]const u8 = try allocator.alloc([]const u8, N);

    var status: u8 = 0;
    var count: u8 = 0;

    for (0..N) |i| {
        S[i] = try allocator.dupe(u8, try cin(reader));
        if (eql(u8, S[i], "login")) {
            status = 1;
        }
        if (eql(u8, S[i], "logout")) {
            status = 0;
        }
        if (eql(u8, S[i], "private") and status != 1) {
            count += 1;
        }
    }

    try writer.print("{d}", .{count});
    try writer.flush();

    defer arena.deinit();
}

pub fn eql(comptime T: type, a: []const T, b: []const T) bool {
    if (a.len != b.len) return false;
    if (a.ptr == b.ptr) return true;

    for (a, b) |a_elem, b_elem| {
        if (a_elem != b_elem) return false;
    }

    return true;
}

fn iin(reader: *std.Io.Reader) !u32 {
    var it = try readLineSeparated(reader) orelse return error.InvalidInput;

    return try std.fmt.parseInt(u32, (it.next() orelse return error.InvalidInput), 10);
}

fn iinm(reader: *std.Io.Reader, comptime num: u8) ![num]u32 {
    var result: [num]u32 = undefined;

    var it = try readLineSeparated(reader) orelse return error.InvalidInput;

    for (0..num) |i| {
        result[i] = try std.fmt.parseInt(u32, (it.next() orelse return error.InvalidInput), 10);
    }

    return result;
}

fn cin(reader: *std.Io.Reader) ![]const u8 {
    var it = try readLineSeparated(reader) orelse return error.InvalidInput;

    return it.next() orelse return error.InvalidInput;
}

fn cinm(reader: *std.Io.Reader, comptime num: u8) ![num][]const u8 {
    var result: [num][]const u8 = undefined;

    var it = try readLineSeparated(reader) orelse return error.InvalidInput;

    for (0..num) |i| {
        result[i] = it.next() orelse return error.InvalidInput;
    }

    return result;
}

fn readLineSeparated(reader: *std.Io.Reader) !?std.mem.TokenIterator(u8, .any) {
    const line = reader.takeDelimiterInclusive('\n') catch |err| switch (err) {
        error.EndOfStream => return null,
        else => return err,
    };

    return std.mem.tokenizeAny(u8, line, " \r\n");
}
