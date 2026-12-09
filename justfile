# Compile Elm and generate the static site.
build:
    bash scripts/build.sh

# Build, then serve and watch Markdown and static assets.
dev: build
    bash scripts/site.sh watch

# Remove Hakyll's generated site and cache.
clean:
    bash scripts/site.sh clean

# Verify the generated pages and JSON contract.
check: lint build
    python3 scripts/check.py
    python3 scripts/check-compiler.py

check-python:
    pyright
    ruff check scripts typings tests
    ruff format --check scripts typings tests

# Recompile Elm after editing frontend/src.
ui:
    cd frontend && elm make src/Main.elm src/Startup.elm src/CodeBlock.elm --optimize --output=../static/assets/elm.js

# Format source and configuration files, excluding generated output.
format:
    bash scripts/format.sh

# Check source formatting without rewriting files.
check-format:
    bash scripts/format.sh check

# Lint source files; Elm and Haskell compiler checks also run in `just check`.
lint: check-format check-python
    pnpm exec eslint --max-warnings 0 static/assets *.js
    shellcheck scripts/*.sh .envrc

fonts noto cjk:
    python3 scripts/fonts.py {{ quote(noto) }} {{ quote(cjk) }}

# Build, check, and exercise the UI with pytest and Playwright.
test: check
    just test-browser

# Run browser tests against the current build, optionally selecting files or cases.
[positional-arguments]
test-browser *args:
    pytest "$@"

# Serve the build locally with Cloudflare Workers asset routing.
preview: build
    pnpm exec cf deploy _site --dry-run
    pnpm exec cf dev -- preview --host 127.0.0.1 --port 8788 --strictPort

# Check the site and publish it to the Worker in cloudflare.config.ts.
[positional-arguments]
deploy *args: check
    just deploy-built "$@"

# Publish the checked build from _site.
[positional-arguments]
deploy-built *args:
    pnpm exec cf deploy _site "$@"
