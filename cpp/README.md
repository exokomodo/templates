# template-cpp

A minimal C++20 library template built with Bazel 9 (Bzlmod).

## Structure

```text
include/template_cpp/   # Public headers
src/template_cpp/       # Library sources
tests/                  # Unit tests (GoogleTest via Bzlmod)
examples/               # Usage examples
```

## Usage

```cpp
#include <template_cpp/identity.hpp>

template_cpp::identity id;
auto x = id(42); // 42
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
