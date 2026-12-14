"""Shared compiler options for first-party template_c targets."""

# c2x rather than c23 so GCC 13 accepts it as well as newer Clang/GCC toolchains.
TEMPLATE_C_COPTS = [
    "-std=c2x",
    "-Wall",
    "-Wextra",
    "-Wpedantic",
    "-Werror",
]
