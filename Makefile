SHELL_FILES := $(wildcard $(shell git ls-files --cached --others --exclude-standard '*.sh')) shest
SHFMT_FLAGS := -i 2 -ci

.PHONY: check test lint syntax fmt fmt-check hooks

check: syntax lint fmt-check ## Run all static checks

test: ## Run shest's own tests with shest
	@./shest tests --parallel 4

syntax: ## bash -n parse check
	@for f in $(SHELL_FILES); do bash -n "$$f" || exit 1; done

lint: ## shellcheck
	@shellcheck $(SHELL_FILES)

fmt: ## Format with shfmt
	@shfmt $(SHFMT_FLAGS) -w $(SHELL_FILES)

fmt-check: ## Verify formatting with shfmt
	@shfmt $(SHFMT_FLAGS) -d $(SHELL_FILES)

hooks: ## Create .githooks/pre-commit if missing and enable the repo's git hooks
	@mkdir -p .githooks
	@[ -f .githooks/pre-commit ] || { \
	  printf '#!/bin/sh\n# Runs the static checks (syntax, shellcheck, shfmt) before every commit.\nexec make check\n' > .githooks/pre-commit; \
	  chmod +x .githooks/pre-commit; }
	@git config core.hooksPath .githooks
	@echo "git hooks enabled (.githooks)"
