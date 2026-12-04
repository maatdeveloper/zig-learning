const std = @import("std");
const IO = std.Io;

pub fn create_any_file(init: std.process.Init) !void {
    const cwd = IO.Dir.cwd();
    const file = try cwd.createFile(init.io, "any.txt", .{ .read = true });
    defer file.close(init.io);

    _ = try file.writePositionalAll(init.io, "Writing this file to the file\n", 0);

    var buffer: [256]u8 = undefined;
    @memset(buffer[0..], 0);

    var read_buffer: [1024]u8 = undefined;
    var fr = file.reader(init.io, &read_buffer);
    var reader = &fr.interface;

    _ = reader.readSliceAll(buffer[0..]) catch 0;
    std.debug.print("What we read from the file: {s}\n", .{buffer});
}

pub fn open_any_file(init: std.process.Init) !void {
    const cwd = IO.Dir.cwd();
    const file = try cwd.openFile(init.io, "any.txt", .{ .mode = .read_write });
    defer file.close(init.io);

    const length = try file.length(init.io);
    _ = try file.writePositionalAll(init.io, "Some random text to write\n", length);
}

pub fn copy_any_file(init: std.process.Init) !void {
    const cwd = IO.Dir.cwd();
    try cwd.copyFile(
        "any.txt",
        cwd,
        "./src/any.txt",
        init.io,
        .{},
    );
}

pub fn delete_any_file(init: std.process.Init) !void {
    const cwd = IO.Dir.cwd();
    try cwd.deleteFile(init.io, "any.txt");
}