#!/usr/bin/env bash
# Safe, idempotent installer for non-Nix Linux, macOS, and WSL hosts.
# Links Neovim, fallback Vim, and Git (via ~/.gitconfig [include]) without
# overwriting personal or employer Git identity/proxy settings.

set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
GIT_CONFIG_DIR="$XDG_CONFIG_HOME/git"
GIT_INCLUDE_MAIN="$GIT_CONFIG_DIR/dotfiles.gitconfig"
GIT_INCLUDE_DELTA="$GIT_CONFIG_DIR/dotfiles-delta.gitconfig"
NVIM_TARGET="$XDG_CONFIG_HOME/nvim"
VIM_TARGET="$HOME/.vimrc"

DO_GIT=0
DO_NVIM=0
DO_VIM=0
FORCE_DELTA=0
DRY_RUN=0
UNINSTALL=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Without target flags (--git / --nvim / --vim), installs all components.

Options:
  --all          Install Git, Neovim, and fallback Vim configs (default)
  --git          Install Git baseline via ~/.gitconfig [include]
  --with-delta   Also enable git-delta pager even if `delta` is not yet on PATH
  --nvim         Link ~/.config/nvim -> <repo>/nvim
  --vim          Link ~/.vimrc -> <repo>/vim/vimrc
  --uninstall    Remove symlinks and Git [include] entries created by this repo
  --dry-run      Print planned actions without making changes
  -h, --help     Show this help text
EOF
}

log() {
  printf '[dotfiles] %s\n' "$*"
}

run_cmd() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '[dry-run] '
    printf '%q ' "$@"
    printf '\n'
  else
    "$@"
  fi
}

same_link_target() {
  local link_path="$1"
  local expected="$2"
  [ -L "$link_path" ] && [ "$(readlink "$link_path")" = "$expected" ]
}

link_with_backup() {
  local src="$1"
  local dst="$2"
  local parent
  parent="$(dirname "$dst")"

  if same_link_target "$dst" "$src"; then
    log "OK (already linked): $dst -> $src"
    return 0
  fi

  run_cmd mkdir -p "$parent"

  if [ -e "$dst" ] || [ -L "$dst" ]; then
    local backup
    backup="${dst}.bak.$(date +%Y%m%d-%H%M%S)"
    log "Backing up existing $dst -> $backup"
    run_cmd mv "$dst" "$backup"
  fi

  log "Linking $dst -> $src"
  run_cmd ln -s "$src" "$dst"
}

unlink_if_owned() {
  local src="$1"
  local dst="$2"
  if same_link_target "$dst" "$src"; then
    log "Removing symlink $dst"
    run_cmd rm "$dst"
  elif [ -L "$dst" ]; then
    log "Skipping $dst (points to $(readlink "$dst"), not this repo)"
  fi
}

git_include_present() {
  local include_path="$1"
  git config --global --get-all include.path 2>/dev/null | grep -Fxq "$include_path"
}

ensure_git_include() {
  local include_path="$1"
  if git_include_present "$include_path"; then
    log "OK (already included in ~/.gitconfig): $include_path"
  else
    log "Adding include.path = $include_path to global Git config"
    run_cmd git config --global --add include.path "$include_path"
  fi
}

remove_git_include() {
  local include_path="$1"
  if git_include_present "$include_path"; then
    log "Removing include.path = $include_path from global Git config"
    run_cmd git config --global --unset-all include.path "^${include_path//./\\.}$"
  fi
}

install_git() {
  if ! command -v git >/dev/null 2>&1; then
    log "ERROR: git is not installed; cannot configure Git includes" >&2
    return 1
  fi
  link_with_backup "$REPO_DIR/git/config" "$GIT_INCLUDE_MAIN"
  ensure_git_include "$GIT_INCLUDE_MAIN"

  if [ "$FORCE_DELTA" -eq 1 ] || command -v delta >/dev/null 2>&1; then
    link_with_backup "$REPO_DIR/git/delta.gitconfig" "$GIT_INCLUDE_DELTA"
    ensure_git_include "$GIT_INCLUDE_DELTA"
  else
    log "Note: 'delta' not found on PATH; skipped enabling delta pager (install git-delta and re-run ./install.sh --git)."
  fi
}

uninstall_git() {
  if command -v git >/dev/null 2>&1; then
    remove_git_include "$GIT_INCLUDE_MAIN"
    remove_git_include "$GIT_INCLUDE_DELTA"
  fi
  unlink_if_owned "$REPO_DIR/git/config" "$GIT_INCLUDE_MAIN"
  unlink_if_owned "$REPO_DIR/git/delta.gitconfig" "$GIT_INCLUDE_DELTA"
}

check_tool() {
  local bin="$1"
  local purpose="$2"
  if command -v "$bin" >/dev/null 2>&1; then
    printf '  [ok]      %-22s %s\n' "$bin" "$purpose"
  else
    printf '  [missing] %-22s %s\n' "$bin" "$purpose"
  fi
}

print_toolchain_summary() {
  printf '\n[dotfiles] Optional companion tools check:\n'
  check_tool nvim "Primary editor (requires Neovim >= 0.11)"
  check_tool git "Version control"
  check_tool delta "Syntax-highlighted git diffs"
  check_tool rg "Live grep and grug-far search/replace"
  check_tool fd "Fast file finder in snacks.picker"
  check_tool lazygit "Git TUI (<Space>gg)"
  check_tool clangd "C/C++ language server"
  check_tool clang-format "C/C++ manual formatting (<Space>cf)"
  check_tool xxd "Binary hex view (hex.nvim)"
  check_tool bear "Generate compile_commands.json for Makefiles"
  check_tool gdb "Native DAP debugging (gdb >= 14, Linux)"

  if command -v nvim >/dev/null 2>&1; then
    local nvim_ver
    nvim_ver="$(nvim --version | head -n 1)"
    printf '[dotfiles] Detected Neovim: %s\n' "$nvim_ver"
  fi
}

main() {
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --all)
        DO_GIT=1
        DO_NVIM=1
        DO_VIM=1
        ;;
      --git)
        DO_GIT=1
        ;;
      --with-delta)
        DO_GIT=1
        FORCE_DELTA=1
        ;;
      --nvim)
        DO_NVIM=1
        ;;
      --vim)
        DO_VIM=1
        ;;
      --uninstall)
        UNINSTALL=1
        ;;
      --dry-run)
        DRY_RUN=1
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        printf 'Unknown option: %s\n\n' "$1" >&2
        usage >&2
        exit 2
        ;;
    esac
    shift
  done

  if [ "$DO_GIT" -eq 0 ] && [ "$DO_NVIM" -eq 0 ] && [ "$DO_VIM" -eq 0 ]; then
    DO_GIT=1
    DO_NVIM=1
    DO_VIM=1
  fi

  if [ "$UNINSTALL" -eq 1 ]; then
    [ "$DO_GIT" -eq 1 ] && uninstall_git
    [ "$DO_NVIM" -eq 1 ] && unlink_if_owned "$REPO_DIR/nvim" "$NVIM_TARGET"
    [ "$DO_VIM" -eq 1 ] && unlink_if_owned "$REPO_DIR/vim/vimrc" "$VIM_TARGET"
    log "Uninstall finished."
    exit 0
  fi

  [ "$DO_GIT" -eq 1 ] && install_git
  [ "$DO_NVIM" -eq 1 ] && link_with_backup "$REPO_DIR/nvim" "$NVIM_TARGET"
  [ "$DO_VIM" -eq 1 ] && link_with_backup "$REPO_DIR/vim/vimrc" "$VIM_TARGET"

  if [ "$DRY_RUN" -eq 0 ]; then
    print_toolchain_summary
  fi
}

main "$@"
