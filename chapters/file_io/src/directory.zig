const std = @import("std");
const IO = std.Io;

pub fn iterate_dir(init: std.process.Init) !void {
    const cwd = IO.Dir.cwd();
    const dir = try cwd.openDir(init.io, "src", .{ .iterate = true });
    var it = dir.iterate();

    while (try it.next(init.io)) |entry| {
        std.debug.print("File name: {s}\n", .{entry.name});
    }
}

pub fn new_dir(init: std.process.Init) !void {
    const cwd = IO.Dir.cwd();
    try cwd.createDir(init.io, "code", .default_dir);
    try cwd.createDirPath(init.io, "src/newer/again/");
}

pub fn delete_dir(init: std.process.Init) !void {
    const cwd = IO.Dir.cwd();
    try cwd.deleteDir(init.io, "code");
}