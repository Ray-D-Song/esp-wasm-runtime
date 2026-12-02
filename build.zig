const std = @import("std");

pub fn build(b: *std.Build) void {
    const wasm_target = b.resolveTargetQuery(.{
        .cpu_arch = .wasm32,
        .os_tag = .freestanding,
    });

    const sdk_mod = b.createModule(.{
        .root_source_file = b.path("sdk/zig/wasmkit.zig"),
        .target = wasm_target,
        .optimize = .small,
    });

    const guest_examples = [_]struct { name: []const u8, src: []const u8 }{
        .{ .name = "hw_demo", .src = "examples/hw_demo_zig/main.zig" },
        .{ .name = "lvgl_demo", .src = "examples/lvgl_demo_zig/main.zig" },
    };

    const guests_step = b.step("guests", "Build Zig guest .wasm examples into zig-out/esp32s3/");
    for (guest_examples) |ex| {
        const guest_exe = b.addExecutable(.{
            .name = ex.name,
            .root_module = b.createModule(.{
                .root_source_file = b.path(ex.src),
                .target = wasm_target,
                .optimize = .small,
                .single_threaded = true,
                .strip = true,
                .imports = &.{
                    .{ .name = "wasmkit", .module = sdk_mod },
                },
            }),
        });
        guest_exe.rdynamic = true;
        guest_exe.entry = .disabled;

        const install_guest = b.addInstallArtifact(guest_exe, .{
            .dest_dir = .{ .override = .{ .custom = "esp32s3" } },
        });
        guests_step.dependOn(&install_guest.step);
    }

    b.default_step.dependOn(guests_step);
}
