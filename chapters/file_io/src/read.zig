const std = @import("std");
const IO = std.Io;

const write_code = @import("./write.zig").writer_on_stdout;

pub fn read_from_stdin(init: std.process.Init) !void {
    var stdin_buff: [1024]u8 = undefined;
    var stdin_read = IO.File.stdin().reader(init.io, &stdin_buff);
    const stdin = &stdin_read.interface;

    std.debug.print("your name: ", .{});
    const name = try stdin.takeDelimiterExclusive('\n');

    std.debug.print("hi ", .{});
    try write_code(init, name);
    std.debug.print("\n", .{});
}