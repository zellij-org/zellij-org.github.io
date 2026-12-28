# zellij.dev
The website for zellij

Requires [Hugo](https://gohugo.io/installation/), [mdBook](https://rust-lang.github.io/mdBook/guide/installation.html) 0.5, and the [mdbook-llms](https://github.com/ttdonovan/mdbook-llms) v0.4.1 renderer (which also provides `mdbook-strip-frontmatter`). CI uses the versions pinned in `.github/workflows/gh-pages.yml`; `Containerfile` pins the same versions.

To build the docs (mdBook HTML plus `llms.txt`, `llms-full.txt`, and per-page Markdown):

```sh
./scripts/build-docs.sh
```

This builds in a temporary directory and merges mdBook's `html/` output into `static/documentation/`, keeping the published URLs at `/documentation/`. The generated `.md` and `llms*.txt` files under `static/documentation/` are ignored by git; tracked HTML files remain tracked.

To run only Hugo: `hugo server`

To watch-build the documentation only: `./scripts/build-docs.sh --watch`

For both documentation watch-build and Hugo server, run: `./watch-serve.sh` (it uses local tools when available, or falls back to Nix, Podman, or Docker via `Containerfile`). The Nix dev shells provide `mdbook-llms` on `x86_64-linux` and `aarch64-linux`; on other platforms use the container or install it with Cargo.
