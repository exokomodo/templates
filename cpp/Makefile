SHELL := /bin/bash
.SHELLFLAGS = -e -c
.DEFAULT_GOAL := help
.ONESHELL:
.SILENT:
MAKEFLAGS += --no-print-directory

ifneq (,$(wildcard ./.env))
    include .env
    export
endif

UNAME_S := $(shell uname -s)

# asan (debug + ASan/UBSan, the default) or release. See .bazelrc.
CONFIG ?= asan

.PHONY: setup
setup: setup/hooks setup/tools ## Install all dependencies and development tools

.PHONY: setup/hooks
setup/hooks: ## Install git hooks
	ln -sf "$(PWD)/git/hooks/pre-commit" .git/hooks/pre-commit
	echo "✅ Git hooks installed"

.PHONY: setup/tools
setup/tools: ## Install development tools
ifeq ($(UNAME_S),Linux)
	sudo apt-get update
	sudo apt-get install -y \
		build-essential \
		gdb \
		clang-format
	sudo curl -fsSL -o /usr/local/bin/bazel \
		"https://github.com/bazelbuild/bazelisk/releases/latest/download/bazelisk-linux-$$(dpkg --print-architecture)"
	sudo chmod +x /usr/local/bin/bazel
else ifeq ($(UNAME_S),Darwin)
	xcode-select -p >/dev/null 2>&1 || xcode-select --install
	brew install \
		bazelisk \
		clang-format
else
	echo "Unsupported OS: $(UNAME_S)"
	exit 1
endif

.PHONY: build
build: ## Build all targets
	bazel build --config=$(CONFIG) //...

.PHONY: check
check: ## Check formatting (dry-run)
	$(MAKE) format/common CLANG_FORMAT_OPTIONS="--dry-run --Werror"

.PHONY: clean
clean: ## Remove build artifacts
	bazel clean

.PHONY: format
format: ## Format all source files
	$(MAKE) format/common CLANG_FORMAT_OPTIONS="-i"

.PHONY: format/common
format/common:
	find . \( -path "./bazel-*" -o -path "./.git" \) -prune -o \
		-type f \( -name "*.h" -o -name "*.hpp" -o -name "*.cpp" \) \
		-print0 | xargs -0 clang-format $(CLANG_FORMAT_OPTIONS)

.PHONY: test
test: ## Build and run all tests
	bazel test --config=$(CONFIG) //...

env-%: ## Verify a required environment variable is set
	if [ -z "$($*)" ]; then \
		echo "Error: Environment variable '$*' is not set."; \
		exit 1; \
	fi

.PHONY: help
help: ## Display this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m\033[0m\n"} /^[a-zA-Z_\/-]+:.*?##/ { printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)
