const std = @import("std");
const c = @import("c.zig");
// @cImport, @cInclude e @cDefine foram descontinuados

const User = extern struct {
    id: u64,
    name: [*c]const u8,
};
// antes de executar/buildar
// gere o c.zig
// zig translate-c /usr/include/stdio.h -lc -I/usr/include D_NO_CRT_STDIO_INLINE=1 > c.zig
pub fn main() !void {
    const val: f32 = 2326.253;
    _ = c.printf("%.3f\n", val);

    var gpa = std.heap.DebugAllocator(.{}){};
    const allocator = gpa.allocator();

    var new_user: User = undefined;
    var user_name = try allocator.alloc(u8, 12);
    defer allocator.free(user_name);

    @memcpy(user_name[0..(user_name.len-1)], "matheusinho");
    user_name[user_name.len - 1] = 0;
    new_user.id = 1;
    new_user.name = user_name.ptr;

    std.debug.print("user from c\nid: {d}\nname: {s}\n", .{new_user.id, new_user.name});
}
