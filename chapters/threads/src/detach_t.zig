const std = @import("std");
const Thread = std.Thread;

fn print_id(id: *const u8) !void {
    std.debug.print("Thread ID: {d}\n", .{id.*});
}

pub fn detach_example() !void {
    const id1: u8 = 1;
    const thr1 = try Thread.spawn(.{}, print_id, .{&id1});
    thr1.detach();
    std.debug.print("Finish main\n", .{});
}