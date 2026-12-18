const std = @import("std");
const Thread = std.Thread;
const clock: std.Io.Clock = .awake;

fn print_id(id: *const u8) !void {
    std.debug.print("Thread ID: {d}\n", .{id.*});
}

pub fn join_example(io: std.Io) !void {
    const id1: u8 = 1;
    const id2: u8 = 2;
    const thr1 = try Thread.spawn(.{}, print_id, .{&id1});
    const thr2 = try Thread.spawn(.{}, print_id, .{&id2});

    std.debug.print("Joining thread 1\n", .{});
    thr1.join();

    const duration = std.Io.Duration.fromNanoseconds(1000);
    try std.Io.sleep(io, duration, clock);

    std.debug.print("Joining thread 2\n", .{});
    thr2.join();
}