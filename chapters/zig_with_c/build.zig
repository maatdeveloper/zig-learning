const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const exe = b.addExecutable(.{
        .name = "zig_with_c",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .link_libc = true,      // linkar com a lib C por aqui
        }),
    });

    // adiciona include paths
    exe.root_module.addCSourceFiles(.{
        .files = &.{
            "src/user.c",
        },
        .flags = &.{
            "-std=c11",
        },
    });

    // tambem pode linkar com a lib C assim
    // exe.linkSystemLibrary("pthread");
    // exe.linkLibC();

    b.installArtifact(exe);

    const run_step = b.step("run", "Run the app");
    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);
    run_cmd.step.dependOn(b.getInstallStep());
}
