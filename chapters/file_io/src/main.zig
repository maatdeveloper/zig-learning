const std = @import("std");
const Io = std.Io;

const write_code = @import("./write.zig");
const read_code = @import("./read.zig");
const file_code = @import("./file.zig");
const directory_code = @import("./directory.zig");

pub fn main(init: std.process.Init) !void {
    const cwd = Io.Dir.cwd();
    const file = try cwd.openFile(init.io, "foo.txt", .{.mode = .read_only});
    defer file.close(init.io);

    var read_buffer: [1024]u8 = undefined;
    var fr = file.reader(init.io, &read_buffer);
    var reader = &fr.interface;

    var buffer: [1024]u8 = undefined;
    @memset(buffer[0..], 0);
    _ = reader.readSliceAll(buffer[0..]) catch 0;

    std.debug.print("{s}\n", .{buffer});

    // default IO backends

    // threaded IO
    var threaded: Io.Threaded = .init_single_threaded;
    const iothr = threaded.io();
    _ = iothr;

    // init(process) IO
    var pout_buffer: [1024]u8 = undefined;
    var pout_writer = Io.File.stdout().writer(init.io, &pout_buffer);
    const pout = &pout_writer.interface;
    _ = pout;


    // write module
    try write_code.writer_on_stdout(init, "This message was written into stdout\n");

    // read module
    try read_code.read_from_stdin(init);
    
    // file module
    try file_code.create_any_file(init);
    try file_code.open_any_file(init);
    try file_code.copy_any_file(init);
    try file_code.delete_any_file(init);

    // directory module
    try directory_code.iterate_dir(init);
    try directory_code.new_dir(init);
    try directory_code.delete_dir(init);
}

test "default test IO" {
    // testing IO
    const iotest = std.testing.io;
    _ = iotest;
}
