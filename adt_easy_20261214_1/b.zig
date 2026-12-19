const std = @import("std");

pub fn main() !void {
    var read_buf: [1024]u8 = undefined;
    var write_buf: [1024]u8 = undefined;

    var file_reader = std.fs.File.stdin().reader(&read_buf);
    var file_writer = std.fs.File.stdout().writer(&write_buf);

    const reader = &file_reader.interface;
    const writer = &file_writer.interface;

    const A, const B = try cin(reader, 2);

    if (A % 3 != 0 and A + 1 == B) {
        try writer.print("Yes", .{});
    } else {
        try writer.print("No", .{});
    }

    try writer.flush();
}

fn cin(reader: *std.Io.Reader, comptime num: u8) ![num]u32 {
    var result: [num]u32 = undefined;

    var it = try readLineSeparated(reader) orelse return error.InvalidInput;

    for (0..num) |i| {
        result[i] = try std.fmt.parseInt(u32, (it.next() orelse return error.InvalidInput), 10);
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
