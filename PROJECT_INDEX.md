# Asai Blog

`blog.sne.moe` — Obsidian Markdown → Hakyll/Pandoc → Elm → Cloudflare Workers Static Assets.

## Run

```sh
devenv shell
pnpm install --frozen-lockfile
just dev
```

Use the pinned pnpm 11 version. Run `just ui` after Elm edits; restart `just dev`
after Haskell/Clay edits. Devenv supplies compilers, linters, and Chromium.

Commands: `just build`, `just preview`, `just format`, `just lint`, `just check`,
`just test`. See `just --list` for details. Run selected tests with
`just test-browser tests/test_outline.py -n 0`; artifacts go to `test-results/`.

## Source map

| Area                            | Location                                                |
| ------------------------------- | ------------------------------------------------------- |
| Notes, templates, attachments   | `content/`                                              |
| Compiler, routes, feed          | `site.hs`                                               |
| Static views and Clay styles    | `src/Site/`                                             |
| Elm state, views, UI styles     | `frontend/src/`                                         |
| Browser adapters, colors, fonts | `static/assets/`                                        |
| Checks and Python browser tests | `scripts/`, `tests/`, `pyproject.toml`                  |
| Environment and commands        | `devenv.nix`, `justfile`                                |
| Deployment                      | `.github/workflows/deploy.yaml`, `cloudflare.config.ts` |

Write notes in `content/posts/<category>/`; publish with `status: published`.
All attachments are public. Obsidian manages formatting in `content/.obsidian/`.

## Deploy

GitHub Actions runs `just check` on pushes to `main` and manual runs on `main`.
After the checks pass, the job authenticates to Doppler with GitHub OIDC as
`asai-blog-prd`. The deploy step uses `CLOUDFLARE_ACCOUNT_ID` and
`CLOUDFLARE_API_TOKEN` from the `asai-blog` project's `prd` config. The token
needs Workers Scripts Write on the target account. The job publishes `_site` to
the `asai-blog` Worker and records the Git commit SHA in the Worker version message.

The devenv shell provides the Cloudflare CLI as `cf`. After `pnpm install`,
`cf --version` reports the version pinned by this project.
Run `just preview` to build and serve the site at `http://127.0.0.1:8788`.
After building, run `cf deploy _site --dry-run` to validate the Worker
without credentials. For an approved upload, `just deploy` checks and builds first.
`just deploy-built` uploads the existing `_site`.

Switching `blog.sne.moe` from Pages to the Worker requires separate deployment approval.
See [AGENTS.md](AGENTS.md).

Code: [AGPL-3.0](LICENSE). Original content: [CC BY-SA 4.0](content/LICENSE).
Font provenance/licenses: [SOURCES.md](static/assets/fonts/SOURCES.md).
