const std = @import("std");
const stdio = @import("./transalate/stdio.zig");
const spng = @import("./transalate/spng.zig");

// zig run src/main.zig -lc -lspng
pub fn main() !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    const allocator = gpa.allocator();
    const path = "lagartoz.png";
    const fd = stdio.fopen(path, "rb");
    defer _ = gpa.deinit();
    defer {
        if (stdio.fclose(fd) != 0) {
            @panic("fuck!");
        }
    }

    if (fd == null) {
        @panic("Could not open file!");
    }

    const ctx = spng.spng_ctx_new(0) orelse unreachable;
    defer spng.spng_ctx_free(ctx);
    _ = spng.spng_set_png_file(ctx, @ptrCast(fd));

    var image_header = try get_image_header(ctx);

    const output_size = try calc_output_size(ctx);
    var buff = try allocator.alloc(u8, output_size);
    @memset(buff[0..], 0);

    try read_data_to_buffer(ctx, buff[0..]);
    std.debug.print("{any}\n", .{buff[0..12]});

    try apply_image_filter(buff[0..]);
    try save_png(&image_header, buff[0..]);
}

fn get_image_header(ctx: *spng.spng_ctx) !spng.spng_ihdr {
    var image_header: spng.spng_ihdr = undefined;
    if (spng.spng_get_ihdr(ctx, &image_header) != 0) {
        return error.CouldNotGetImageHeader;
    }

    return image_header;
}

fn calc_output_size(ctx: *spng.spng_ctx) !u64 {
    var output_size: u64 = 0;
    const status = spng.spng_decoded_image_size(
        ctx, spng.SPNG_FMT_RGBA8, &output_size
    );

    if (status != 0) {
        return error.CouldNotCalcOutputSize;
    }

    return output_size;
}

fn read_data_to_buffer(ctx: *spng.spng_ctx, buff: []u8) !void {
    const status = spng.spng_decode_image(
        ctx,
        buff.ptr,
        buff.len,
        spng.SPNG_FMT_RGBA8,
        0,
    );

    if (status != 0) {
        return error.CouldNotDecodeImage;
    }
}

fn apply_image_filter(buff: []u8) !void {
    const len = buff.len;
    
    const red_factor: f16 = 0.2126;
    const green_factor: f16 = 0.7152;
    const blue_factor: f16 = 0.0722;

    var index: u64 = 0;
    while (index < len) : (index += 4) {
        const rf: f16 = @floatFromInt(buff[index]);
        const gf: f16 = @floatFromInt(buff[index + 1]);
        const bf: f16 = @floatFromInt(buff[index + 2]);
        
        const y_linear: f16 = ( (rf * red_factor) + (gf * green_factor) + (bf * blue_factor) );
        buff[index] = @intFromFloat(y_linear);
        buff[index + 1] = @intFromFloat(y_linear);
        buff[index + 2] = @intFromFloat(y_linear);
    }
}

fn save_png(image_header: *spng.spng_ihdr, buff: []u8) !void {
    const path = "lagartoz-cinza.png";
    const fd = stdio.fopen(path.ptr, "wb");
    defer {
        if (stdio.fclose(fd) != 0) { @panic("fuck btw!"); }
    }

    if (fd == null) { return error.CouldNotOpenFile; }

    const ctx = spng.spng_ctx_new(spng.SPNG_CTX_ENCODER) orelse unreachable;
    defer spng.spng_ctx_free(ctx);
    _ = spng.spng_set_png_file(ctx, @ptrCast(fd));
    _ = spng.spng_set_ihdr(ctx, image_header);

    const encode_status = spng.spng_encode_image(
        ctx,
        buff.ptr,
        buff.len,
        spng.SPNG_FMT_PNG,
        spng.SPNG_ENCODE_FINALIZE,
    );

    if (encode_status != 0) {
        return error.CouldNotEncodeImage;
    }
}