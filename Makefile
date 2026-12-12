.DEFAULT_GOAL := help

# The Lua checks run in Docker through akorn/lua:5.1-alpine. The format
# targets require the prettier CLI (3.x) on PATH; printWidth and proseWrap
# come from .prettierrc.
LUA_IMAGE := akorn/lua:5.1-alpine
DOCKER_RUN = docker run --rm -v "$(CURDIR):/work" -w /work --entrypoint sh $(LUA_IMAGE) -c

.PHONY: help
help: ## Show available targets
	@awk 'BEGIN { FS = "## " } /^[a-zA-Z0-9_-]+:.* ##/ \
	{ sub(/:.*/, "", $$1); printf "  %-16s %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

.PHONY: lint
lint: ## Check the Lua 5.1 syntax
	$(DOCKER_RUN) 'luac -p lua/rex_open_in.lua tests/test_rex_open_in.lua'

.PHONY: test
test: ## Run the editor picker scenarios with Lua 5.1
	$(DOCKER_RUN) 'lua tests/test_rex_open_in.lua'

.PHONY: format
format: ## Rewrite every Markdown file with Prettier
	prettier --write "**/*.md"

.PHONY: format-check
format-check: ## Verify Markdown formatting without changing files
	prettier --check "**/*.md"

# scripts/spec-check.mjs states every rule it enforces; it needs only Node
# built-ins.
.PHONY: spec-check
spec-check: ## Verify the specification format
	node scripts/spec-check.mjs

.PHONY: check
check: lint test format-check spec-check ## Run every gate: lint, test, format-check, spec-check
