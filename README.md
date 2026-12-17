# ExoKomodo Project Templates

Unified multi-language project templates and scaffolding for ExoKomodo, consolidating the legacy `exokomodo/template-*` repositories into a single monorepo.

## Available Templates

| Language | Directory | Highlights | License (Subdirectory) |
| --- | --- | --- | --- |
| C23 | [`c/`](./c) | Bazel 9 (Bzlmod), `-std=c2x` (`-Wall -Wextra -Wpedantic -Werror`), `asan`/`release` configs, `clang-format`, examples & tests | MIT-0 |
| C++20 | [`cpp/`](./cpp) | Bazel 9 (Bzlmod), GoogleTest via Bzlmod, `-std=c++20`, `asan`/`release` configs, `clang-format`, examples & tests | MIT-0 |
| Go | [`golang/`](./golang) | Go 1.25+, `cmd/` & `internal/` layout, Viper config, `golangci-lint`, `air` watch | MIT-0 |
| Lua (LÖVE2D) | [`lua/`](./lua) | LÖVE2D 11.x+, `luacheck`, `busted` specs, `.love` packaging | MIT-0 |
| Python | [`python/`](./python) | `pyproject.toml`, Typer + Uvicorn CLI, `pytest`, `mypy`, `flake8`, `black`, `isort` | MIT-0 |
| Rust | [`rust/`](./rust) | Rust 2024 edition, `Cargo.lock`, strict Clippy (`pedantic`), `rustfmt`, binary + library crate | MIT-0 |
| TypeScript | [`typescript/`](./typescript) | Node 22+, Express 5, SQLite, Vitest, ESLint, Prettier, systemd + nginx deploy targets | MIT-0 |

## Usage

List available templates:

```sh
make list
```

Scaffold a new project from a template:

```sh
make new LANG=<lang> NAME=<name> [DEST=<path>]
```

- `LANG` (required): one of `c`, `cpp`, `golang`, `lua`, `python`, `rust`, `typescript`.
- `NAME` (required): project name (alphanumeric, `.`, `_`, `-`).
- `DEST` (optional): target directory path; defaults to `../$(NAME)`. Fails if `DEST` already exists.

### Examples

```sh
# Scaffold a Rust project at ../my-cli
make new LANG=rust NAME=my-cli

# Scaffold a Python project at /tmp/my-service
make new LANG=python NAME=my-service DEST=/tmp/my-service
```

## Placeholder Renaming Behavior

`make new` copies the chosen template directory cleanly (including `.github/`, `.gitignore`, `.vscode/`, and formatter/linter configs), and safely rewrites text placeholders without modifying binary files:

- **`c`**: Renames `include/template_c/` and `src/template_c/` to `<name_snake>/`; replaces `TEMPLATE_C` (`<NAME_UPPER>`), `template_c` (`<name_snake>`), and `template-c` (`<name_kebab>`).
- **`cpp`**: Renames `include/template_cpp/` and `src/template_cpp/` to `<name_snake>/`; replaces `TEMPLATE_CPP` (`<NAME_UPPER>`), `template_cpp` (`<name_snake>`), and `template-cpp` (`<name_kebab>`) while preserving C++ `template <...>` keywords.
- **`golang`**: Replaces `template-golang` (`<name_kebab>` in `go.mod` and Go imports), `template_golang` (`<name_snake>`), `Template Golang` (`<Name Title>`), and standalone `template` placeholders in community docs.
- **`lua`**: Replaces `template-lua` (`<name_kebab>`), `template_lua` (`<name_snake>`), and `Template Lua` (`<Name Title>` in `README.md` and `src/conf.lua`).
- **`python`**: Renames `src/template/`, `test/template/`, and `test_template.py` to `<name_snake>`; updates `pyproject.toml`, `Makefile`, `.vscode/launch.json`, module imports (`<name_snake>.lib`, `<name_snake>.cli`), CLI entrypoint, and test identifiers.
- **`rust`**: Updates `name` in `Cargo.toml` and `Cargo.lock`, `EXE` in `Makefile`, `--bin`/`--package` in `.vscode/launch.json`, crate path `<name_snake>::` in `src/main.rs`, and community docs.
- **`typescript`**: Updates `template-typescript` in `package.json`, `package-lock.json`, and `README.md`, plus community docs.

After scaffolding, initialize a fresh Git repository inside the new project directory (`git init`) and review `README.md` / `.github/workflows/` for any repository-specific URLs or secrets.

## License

The root repository tooling and all code templates are licensed under [MIT No Attribution (MIT-0)](./LICENSE) (`Copyright 2026 ExoKomodo`), so scaffolded code projects inherit `MIT-0`. Non-code material and data produced by ExoKomodo are dedicated to the public domain under `CC0-1.0` per ExoKomodo organization policy.
