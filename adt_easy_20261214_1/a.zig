const std = @import("std");

pub fn main() !void {
    var read_buf: [1024]u8 = undefined;
    var write_buf: [1024]u8 = undefined;

    var file_reader = std.fs.File.stdin().reader(&read_buf);
    var file_writer = std.fs.File.stdout().writer(&write_buf);

    const reader = &file_reader.interface;
    const writer = &file_writer.interface;

    var it = try readLineSeparated(reader) orelse return;

    const N: u32 = try std.fmt.parseInt(u32, (it.next() orelse return error.InvalidInput), 10);
    const S: u32 = try std.fmt.parseInt(u32, (it.next() orelse return error.InvalidInput), 10);
    const K: u32 = try std.fmt.parseInt(u32, (it.next() orelse return error.InvalidInput), 10);

    const P: []u32 = try std.heap.page_allocator.alloc(u32, N);
    const Q: []u32 = try std.heap.page_allocator.alloc(u32, N);

    for (0..N) |i| {
        it = try readLineSeparated(reader) orelse return;
        P[i] = try std.fmt.parseInt(u32, (it.next() orelse return error.InvalidInput), 10);
        Q[i] = try std.fmt.parseInt(u32, (it.next() orelse return error.InvalidInput), 10);
    }

    var total: u32 = 0;
    for (P, Q) |p, q| {
        total += p * q;
    }

    const result: u32 = if (total < S) total + K else total;

    try writer.print("{any}", .{result});
    try writer.flush();
}

fn readLineSeparated(reader: *std.Io.Reader) !?std.mem.TokenIterator(u8, .any) {
    const line = reader.takeDelimiterInclusive('\n') catch |err| switch (err) {
        error.EndOfStream => return null,
        else => return err,
    };

    return std.mem.tokenizeAny(u8, line, " \r\n");
}
