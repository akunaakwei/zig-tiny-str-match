const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const linkage = b.option(std.builtin.LinkMode, "linkage", "Linkage type for the library") orelse .static;
    const dot_matches_newline = b.option(bool, "RE_DOT_MATCHES_NEWLINE", "Whether '.' matches '\r' + '\n'") orelse true;

    const tiny_str_match_dep = b.dependency("tiny_str_match", .{});

    const tiny_str_match_mod = b.createModule(.{
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    tiny_str_match_mod.addCMacro("RE_DOT_MATCHES_NEWLINE", if (dot_matches_newline) "1" else "0");

    const tiny_str_match = b.addLibrary(.{
        .name = "tiny_str_match",
        .root_module = tiny_str_match_mod,
        .linkage = linkage,
    });
    tiny_str_match.addIncludePath(tiny_str_match_dep.path("include"));
    tiny_str_match.addCSourceFiles(.{
        .root = tiny_str_match_dep.path("src"),
        .files = &sources,
        .flags = &.{},
    });
    tiny_str_match.installHeadersDirectory(tiny_str_match_dep.path("include"), ".", .{});
    b.installArtifact(tiny_str_match);
}

const sources = .{
    "re.c",
    "utf.c",
    "wildcard.c",
};
