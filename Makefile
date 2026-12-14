SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := help
.SILENT:

TEMPLATES := c cpp golang lua python rust typescript
DEST ?= ../$(NAME)

define SCAFFOLD_PY
import os
import re
import shutil
import sys

lang, raw_name, dest = sys.argv[1], sys.argv[2], sys.argv[3]

if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]*", raw_name):
    print(
        f"Error: Invalid NAME '{raw_name}'. Use alphanumeric characters, '.', '_', or '-'.",
        file=sys.stderr,
    )
    sys.exit(1)

name_kebab = re.sub(r"([a-z0-9])([A-Z])", r"\1-\2", raw_name).replace("_", "-").replace(".", "-").lower()
name_snake = re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", raw_name).replace("-", "_").replace(".", "_").lower()
name_upper = name_snake.upper()
name_title = " ".join(w.capitalize() for w in re.split(r"[-_.\s]+", raw_name) if w)

def rename_path(rel_src: str, rel_dst: str) -> None:
    src = os.path.join(dest, rel_src)
    dst = os.path.join(dest, rel_dst)
    if os.path.exists(src) and src != dst:
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.move(src, dst)

if lang == "c":
    rename_path("include/template_c", f"include/{name_snake}")
    rename_path("src/template_c", f"src/{name_snake}")
    replacements = [
        ("TEMPLATE_C", name_upper),
        ("template_c", name_snake),
        ("template-c", name_kebab),
    ]
elif lang == "cpp":
    rename_path("include/template_cpp", f"include/{name_snake}")
    rename_path("src/template_cpp", f"src/{name_snake}")
    replacements = [
        ("TEMPLATE_CPP", name_upper),
        ("template_cpp", name_snake),
        ("template-cpp", name_kebab),
    ]
elif lang == "golang":
    replacements = [
        ("template-golang", name_kebab),
        ("template_golang", name_snake),
        ("Template Golang", name_title),
    ]
elif lang == "lua":
    replacements = [
        ("template-lua", name_kebab),
        ("template_lua", name_snake),
        ("Template Lua", name_title),
    ]
elif lang == "python":
    rename_path("src/template", f"src/{name_snake}")
    rename_path("test/template/test_template.py", f"test/template/test_{name_snake}.py")
    rename_path("test/template", f"test/{name_snake}")
    replacements = [
        ("template-python", name_kebab),
        ("template_python", name_snake),
        ("Template Python", name_title),
        ("template.lib", f"{name_snake}.lib"),
        ("template.cli", f"{name_snake}.cli"),
        ('name = "template"', f'name = "{name_kebab}"'),
        ('template = "', f'{name_kebab} = "'),
        ("template@example.com", f"{name_kebab}@example.com"),
        ('"template"', f'"{name_kebab}"'),
        ("failing_template_func", f"failing_{name_snake}_func"),
        ("template_func", f"{name_snake}_func"),
        ("test_template", f"test_{name_snake}"),
        ("\ttemplate\n", f"\t{name_kebab}\n"),
    ]
elif lang == "rust":
    replacements = [
        ("template-rust", name_kebab),
        ("template_rust", name_snake),
        ("Template Rust", name_title),
        ('name = "template"', f'name = "{name_kebab}"'),
        ("EXE ?= ./target/$$(PROFILE)/template", f"EXE ?= ./target/$$(PROFILE)/{name_kebab}"),
        ("--bin=template", f"--bin={name_kebab}"),
        ("--package=template", f"--package={name_kebab}"),
        ("template::", f"{name_snake}::"),
    ]
elif lang == "typescript":
    replacements = [
        ("template-typescript", name_kebab),
        ("template_typescript", name_snake),
        ("Template TypeScript", name_title),
        ("Template Typescript", name_title),
    ]
else:
    replacements = []

community_files = {"CODE_OF_CONDUCT.md", "CONTRIBUTING.md", "SECURITY.md"}

for root, dirs, files in os.walk(dest):
    dirs[:] = [d for d in dirs if d != ".git"]
    for fname in files:
        fpath = os.path.join(root, fname)
        if os.path.islink(fpath):
            continue
        with open(fpath, "rb") as f:
            raw = f.read()
        if b"\x00" in raw:
            continue
        try:
            text = raw.decode("utf-8")
        except UnicodeDecodeError:
            continue
        updated = text
        for old, new in replacements:
            updated = updated.replace(old, new)
        if fname in community_files:
            updated = re.sub(r"^template$$", name_kebab, updated, flags=re.MULTILINE)
        if updated != text:
            with open(fpath, "w", encoding="utf-8") as f:
                f.write(updated)
endef
export SCAFFOLD_PY

.PHONY: help
help: ## Show available targets and usage
	printf "ExoKomodo Project Templates\n\n"
	printf "Usage:\n"
	printf "  make list\n"
	printf "  make new LANG=<lang> NAME=<name> [DEST=<path>]\n\n"
	printf "Available templates:\n"
	for t in $(TEMPLATES); do printf "  - %s\n" "$$t"; done

.PHONY: list
list: ## List available project templates
	for t in $(TEMPLATES); do printf "%s\n" "$$t"; done

.PHONY: new
new: ## Scaffold a new project: make new LANG=<lang> NAME=<name> [DEST=<path>]
	if [ -z "$(strip $(LANG))" ] || [ "$(origin LANG)" = "environment" ]; then echo "Error: LANG is required (one of: $(TEMPLATES))." >&2; exit 1; fi
	if [ -z "$(strip $(NAME))" ]; then echo "Error: NAME is required (e.g. NAME=my-app)." >&2; exit 1; fi
	if [[ ! "$(NAME)" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$$ ]]; then echo "Error: Invalid NAME '$(NAME)'. Use alphanumeric characters, '.', '_', or '-'." >&2; exit 1; fi
	if [ ! -d "$(LANG)" ]; then echo "Error: Template '$(LANG)' not found. Available: $(TEMPLATES)." >&2; exit 1; fi
	case " $(TEMPLATES) " in *" $(LANG) "*) ;; *) echo "Error: Unsupported template '$(LANG)'. Available: $(TEMPLATES)." >&2; exit 1;; esac
	if [ -e "$(DEST)" ]; then echo "Error: Destination '$(DEST)' already exists." >&2; exit 1; fi
	mkdir -p "$(DEST)"
	cp -a "$(LANG)/." "$(DEST)/"
	rm -rf "$(DEST)/.git"
	python3 -c "$$SCAFFOLD_PY" "$(LANG)" "$(NAME)" "$(DEST)"
	echo "Created $(LANG) project '$(NAME)' at $(DEST)"
