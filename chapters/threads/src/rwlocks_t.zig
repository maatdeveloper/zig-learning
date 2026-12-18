const std = @import("std");
const Thread = std.Thread;
const RwLock = std.Io.RwLock;
const duration = std.Io.Duration.fromSeconds(2);
const clock: std.Io.Clock = .awake;
var counter: usize = 0;

fn reader(io: std.Io, id: u32, lock: *RwLock) !void {
    while (true) {
        if (lock.tryLockShared(io)) {
            std.debug.print("Thread {d}: {d}\n", .{id, counter});
            _ = lock.unlockShared(io);
            try std.Io.sleep(io, duration, clock);
        }
    }
}

fn writer(io: std.Io, lock: *RwLock) !void {
    while (true) {
        if (lock.tryLock(io)) {
            counter += 1;
            _ = lock.unlock(io);
            try std.Io.sleep(io, duration, clock);
        }
    }
}

pub fn rwlocks_example(io: std.Io) !void {
    var lock: RwLock  = .init;

    const thr1 = try Thread.spawn(.{}, reader, .{io, 1, &lock});
    const thr2 = try Thread.spawn(.{}, reader, .{io, 2, &lock});
    const thr3 = try Thread.spawn(.{}, reader, .{io, 3, &lock});
    const thrw = try Thread.spawn(.{}, writer, .{io, &lock});

    thr1.join();
    thr2.join();
    thr3.join();
    thrw.join();
}