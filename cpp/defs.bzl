"""Shared compiler options for first-party template_cpp targets."""

TEMPLATE_CPP_COPTS = [
    "-std=c++20",
    "-Wall",
    "-Wextra",
    "-Wpedantic",
    "-Werror",
]
