#!/usr/bin/env bash
# Create and enter clean Claude Code sandbox runs for the notebook 00 demo.
#
#   scripts/sandbox.sh reset [--fallback]   fresh run directory from sandbox/template/
#   scripts/sandbox.sh shell                clean interactive shell in the latest run
#
# Runs live outside the repo so Claude Code does not pick up any CLAUDE.md or .claude/
# from a parent directory.
# SANDBOX_ENV_BIN and SANDBOX_CLAUDE override where python and claude are found.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUNS_ROOT="${TMPDIR:?TMPDIR is not set}"
RUNS_ROOT="${RUNS_ROOT%/}/agent-seminar-sandbox"
LATEST="$RUNS_ROOT/latest"

die() { echo "sandbox.sh: $*" >&2; exit 1; }

reset() {
    local fallback="$1"
    local run="$RUNS_ROOT/$(date +%Y%m%d-%H%M%S)"
    [[ ! -e "$run" ]] || die "$run already exists; wait a second and retry"
    mkdir -p "$run"
    cp -R "$REPO/sandbox/template/." "$run/"

    export GIT_CONFIG_GLOBAL="$REPO/sandbox/gitconfig"
    git -C "$run" init -q
    git -C "$run" add -A
    git -C "$run" commit -q -m "Initial sandbox"

    # Copied after the commit so git status shows the skill as new, as in the live demo.
    if [[ "$fallback" == "yes" ]]; then
        compgen -G "$REPO/sandbox/fallback/*/SKILL.md" > /dev/null \
            || die "no saved skill in sandbox/fallback/<skill-name>/SKILL.md"
        cp -R "$REPO/sandbox/fallback/." "$run/.claude/skills/"
    fi

    ln -sfn "$run" "$LATEST"
    echo "$run"
}

shell() {
    [[ -L "$LATEST" ]] || die "no sandbox run yet; run: scripts/sandbox.sh reset"
    local run
    run="$(readlink "$LATEST")"
    [[ -d "$run" ]] || die "latest run $run is gone; run: scripts/sandbox.sh reset"

    local env_bin="${SANDBOX_ENV_BIN:-$(dirname "$(command -v python)")}"
    [[ -x "$env_bin/python" ]] \
        || die "no python in $env_bin; activate the agent-seminar env or set SANDBOX_ENV_BIN"
    # Kernels started from a GUI app often lack the login PATH, so check the native installer's location too.
    local claude_path="${SANDBOX_CLAUDE:-}"
    if [[ -z "$claude_path" ]]; then
        claude_path="$(command -v claude || true)"
    fi
    if [[ -z "$claude_path" && -x "$HOME/.local/bin/claude" ]]; then
        claude_path="$HOME/.local/bin/claude"
    fi
    [[ -n "$claude_path" && -x "$claude_path" ]] \
        || die "claude not found (checked SANDBOX_CLAUDE, PATH, ~/.local/bin/claude); set SANDBOX_CLAUDE=/path/to/claude"
    # A directory holding only claude, so the rest of the presenter's ~/.local/bin stays off PATH.
    mkdir -p "$RUNS_ROOT/bin"
    ln -sfn "$claude_path" "$RUNS_ROOT/bin/claude"

    cd "$run"
    # env -i drops the caller's environment (keys, this machine's Claude session variables).
    # Only the variables below, and proxy settings if present, reach the sandbox.
    local passthrough=()
    local var
    for var in HTTPS_PROXY HTTP_PROXY NO_PROXY https_proxy http_proxy no_proxy NODE_EXTRA_CA_CERTS SSL_CERT_FILE; do
        if [[ -n "${!var:-}" ]]; then passthrough+=("$var=${!var}"); fi
    done
    exec env -i \
        HOME="$HOME" USER="$USER" LOGNAME="${LOGNAME:-$USER}" TMPDIR="$TMPDIR" \
        TERM="${TERM:-xterm-256color}" LANG="${LANG:-en_US.UTF-8}" BASH_SILENCE_DEPRECATION_WARNING=1 \
        SANDBOX_REPO="$REPO" SANDBOX_ENV_BIN="$env_bin" SANDBOX_CLAUDE_BIN="$RUNS_ROOT/bin" \
        ${passthrough[@]+"${passthrough[@]}"} \
        bash --noprofile --rcfile "$REPO/sandbox/bashrc" -i
}

case "${1:-}" in
    reset)
        case "${2:-}" in
            "") reset no ;;
            --fallback) reset yes ;;
            *) die "unknown option ${2}; usage: sandbox.sh reset [--fallback]" ;;
        esac ;;
    shell) shell ;;
    *) die "usage: sandbox.sh reset [--fallback] | shell" ;;
esac
