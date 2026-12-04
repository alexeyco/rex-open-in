LUA_IMAGE := akorn/lua:5.1-alpine
DOCKER_RUN = docker run --rm -v "$(CURDIR):/work" -w /work --entrypoint sh $(LUA_IMAGE) -c

.PHONY: help
help:
	@printf '%s\n' 'Targets:' '  help  Show this help.' '  check Check Lua syntax with Lua 5.1.' '  test  Run tests with Lua 5.1.'

.PHONY: check
check:
	$(DOCKER_RUN) 'luac -p lua/rex_open_in.lua tests/test_rex_open_in.lua'

.PHONY: test
test:
	$(DOCKER_RUN) 'lua tests/test_rex_open_in.lua'
