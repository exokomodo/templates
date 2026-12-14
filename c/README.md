# template-c

A minimal C23 library template built with Bazel 9 (Bzlmod) and zero external test dependencies.

## Structure

```text
include/template_c/   # Public headers
src/template_c/       # Library sources
tests/                # Unit tests
examples/             # Usage examples
```

## Usage

```c
#include <template_c/add.h>

int x = template_c_add(20, 22); // 42
```

## Building

```sh
make setup      # Install dependencies (bazelisk, clang-format) and git hooks
make build      # Build library, tests, and examples (CONFIG=asan or release)
make test       # Run tests
bazel run //examples:hello
```

## License

MIT No Attribution
