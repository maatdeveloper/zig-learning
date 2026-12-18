const std = @import("std");
const joint = @import("join_t.zig");
const detacht = @import("detach_t.zig");
const mutext = @import("mutex_t.zig");
const rwlockst = @import("rwlocks_t.zig");

pub fn main(init: std.process.Init) !void {
    try joint.join_example(init.io);
    try detacht.detach_example();
    try mutext.mutex_example(init.io);
    try rwlockst.rwlocks_example(init.io);
}