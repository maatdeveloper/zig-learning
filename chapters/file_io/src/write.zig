const std = @import("std");
const IO = std.Io;

pub fn writer_on_stdout(init: std.process.Init, message: []const u8) !void {
    var stdout_buff: [1024]u8 = undefined;
    var stdout_writer = IO.File.stdout().writer(init.io, &stdout_buff);
    const stdout = &stdout_writer.interface;

    try stdout.writeAll(
        message
    );
    try stdout.flush();
}