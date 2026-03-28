#!/bin/bash
# pull_repos.sh — Clone a curated set of commonly useful repositories into
# a target directory so they are immediately available inside the container.
#
# Usage:
#   ./pull_repos.sh [DEST_DIR]
#
# DEST_DIR defaults to /workspace/repos.  Each repository is placed in a
# sub-directory named after the repo (e.g. /workspace/repos/openai-python).
# Already-cloned repositories are updated with `git pull` instead.

set -euo pipefail

DEST_DIR="${1:-/workspace/repos}"
mkdir -p "${DEST_DIR}"

# ---------------------------------------------------------------------------
# Curated list of repositories
# Format: "<clone_url>  <optional_target_dir_name>"
# If target_dir_name is omitted the basename of the URL is used.
# ---------------------------------------------------------------------------
REPOS=(
    # ── OpenAI SDKs & tools ────────────────────────────────────────────────
    "https://github.com/openai/openai-python"
    "https://github.com/openai/openai-node"
    "https://github.com/openai/openai-go"
    "https://github.com/openai/codex"

    # ── Popular Python frameworks & tools ──────────────────────────────────
    "https://github.com/fastapi/fastapi"
    "https://github.com/django/django"
    "https://github.com/pallets/flask"
    "https://github.com/psf/requests"
    "https://github.com/pydantic/pydantic"
    "https://github.com/tiangolo/sqlmodel"

    # ── Popular Node / TypeScript tools ────────────────────────────────────
    "https://github.com/expressjs/express"
    "https://github.com/nestjs/nest"
    "https://github.com/prisma/prisma"
    "https://github.com/vercel/next.js"

    # ── Popular Go tools ───────────────────────────────────────────────────
    "https://github.com/gin-gonic/gin"
    "https://github.com/gofiber/fiber"

    # ── Popular Rust tools ─────────────────────────────────────────────────
    "https://github.com/tokio-rs/tokio"
    "https://github.com/actix/actix-web"

    # ── Developer utilities & reference ───────────────────────────────────
    "https://github.com/nickel-lang/nickel"
    "https://github.com/sharkdp/bat"
    "https://github.com/BurntSushi/ripgrep"
    "https://github.com/junegunn/fzf"
    "https://github.com/tldr-pages/tldr"
    "https://github.com/github/gitignore"

    # ── AI / ML ────────────────────────────────────────────────────────────
    "https://github.com/huggingface/transformers"
    "https://github.com/langchain-ai/langchain"
)

# ---------------------------------------------------------------------------

clone_or_pull() {
    local url="$1"
    local name="${2:-$(basename "${url}" .git)}"
    local dest="${DEST_DIR}/${name}"

    if [ -d "${dest}/.git" ]; then
        echo "  ↻  Updating  ${name}"
        git -C "${dest}" pull --ff-only --quiet 2>/dev/null || echo "    (skipped — not fast-forwardable)"
    else
        echo "  ↓  Cloning   ${name}"
        git clone --depth 1 --quiet "${url}" "${dest}"
    fi
}

echo "============================================"
echo " Pulling curated repositories"
echo " Destination: ${DEST_DIR}"
echo "============================================"

for entry in "${REPOS[@]}"; do
    # Allow optional "url  name" pairs
    url=$(echo "${entry}" | awk '{print $1}')
    name=$(echo "${entry}" | awk '{print $2}')
    clone_or_pull "${url}" "${name}"
done

echo "============================================"
echo " Done. Repositories are in ${DEST_DIR}"
echo "============================================"
