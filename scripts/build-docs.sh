#!/usr/bin/env bash
# Build the mdBook docs and merge the rendered site (including mdbook-llms
# files) into static/documentation/ for Hugo.
#
# mdBook 0.5 places multi-renderer output under html/ (and llms/) inside the
# destination directory. Building into a temporary directory and copying
# html/. into static/documentation/ keeps the published URLs at /documentation/.
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
output_dir="${STATIC_DOCS_DIR:-$repo_root/static/documentation}"
tmp_dir="$(mktemp -d "${TMPDIR:-/tmp}/zellij-docs.XXXXXX")"
watch_pid=""

cleanup() {
  if [[ -n "$watch_pid" ]]; then
    kill "$watch_pid" 2>/dev/null || true
    wait "$watch_pid" 2>/dev/null || true
  fi
  rm -rf "$tmp_dir"
}
trap cleanup EXIT
trap 'exit 1' INT TERM

build_and_merge() {
  mdbook build "$repo_root/docs" -d "$tmp_dir"
  if [[ ! -d "$tmp_dir/html" ]]; then
    echo "error: mdBook 0.5+ is required (expected HTML output under html/)" >&2
    return 1
  fi
  mkdir -p "$output_dir"
  cp -a "$tmp_dir/html/." "$output_dir/"
}

case "${1:-}" in
  ""|--build)
    build_and_merge
    ;;
  --watch)
    build_and_merge
    marker="$tmp_dir/.last-sync"
    touch "$marker"
    mdbook watch "$repo_root/docs" -d "$tmp_dir" &
    watch_pid=$!
    while kill -0 "$watch_pid" 2>/dev/null; do
      sleep 1
      if [[ -n "$(find "$tmp_dir/html" -type f -newer "$marker" -print -quit 2>/dev/null || true)" ]]; then
        # Let a rebuild finish writing before mirroring it to Hugo's static dir.
        sleep 1
        cp -a "$tmp_dir/html/." "$output_dir/" 2>/dev/null || true
        touch "$marker"
      fi
    done
    wait "$watch_pid"
    ;;
  *)
    echo "Usage: $0 [--build|--watch]" >&2
    exit 2
    ;;
esac
