#!/bin/bash
# Rebuilds this Mac setup. Safe to run again: finished steps are skipped.
#   ./setup.sh --dry-run   show what would happen, change nothing
#   ./setup.sh             do it
set -uo pipefail

REPO="$(cd "$(dirname "$0")" && pwd -P)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
DRY=0
FAILED=()

# ---------- lists: delete a line to drop that item ----------

# Skills linked into ~/.claude/skills
SKILLS=(
  caveman
  context7-mcp
  rstack
)

# plugin@marketplace | where the marketplace comes from (- = built in) | on or off
PLUGINS=(
  "caveman@caveman|JuliusBrussee/caveman|off"
  # "ponytail@ponytail|DietrichGebert/ponytail|on"   # undecided, not installed on the old Mac
  "claude-code-setup@anthropic-plugin-directory|-|on"
  "code-review-anthropics@anthropic-plugin-directory|-|on"
  "code-simplifier@anthropic-plugin-directory|-|on"
  "fast-ios@fast-ios|aaryanporwal/fast-ios|on"
  "frontend-design@anthropic-plugin-directory|-|on"
  "mattpocock-skills@claude-plugins-official|anthropics/claude-plugins-official|on"
  "skill-creator@anthropic-plugin-directory|-|on"
  "slack@anthropic-plugin-directory|-|on"
  "superpowers@anthropic-plugin-directory|-|on"
  "swift-lsp@claude-plugins-official|anthropics/claude-plugins-official|on"
  "typescript-lsp@claude-plugins-official|anthropics/claude-plugins-official|on"
)

NODE_VERSION=v26.13.0
NPM_GLOBALS=(
  @earendil-works/pi-coding-agent@1.8.0
  netlify-cli@27.32.1
  yarn@1.22.22
)
BSK_VERSION=0.7.1
CODEGRAPH_VERSION=1.6.3

# ---------- helpers ----------

say()  { printf '\n== %s\n' "$*"; }
note() { printf '   %s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

# Run a command, or only print it in a dry run. A failure is noted and the script goes on.
run() {
  if [ "$DRY" = 1 ]; then note "would run: $*"; return 0; fi
  "$@" </dev/null || { FAILED+=("$*"); note "FAILED: $*"; return 1; }
}

# Download an installer completely before running it. $1 = url, rest = command that reads it.
run_installer() {
  local url="$1" file; shift
  if [ "$DRY" = 1 ]; then note "would run installer: $url"; return 0; fi
  file="$(mktemp)"
  if curl -fsSL "$url" -o "$file"; then
    "$@" "$file" || { FAILED+=("installer $url"); note "FAILED: $url"; }
  else
    FAILED+=("download $url"); note "FAILED to download: $url"
  fi
  rm -f "$file"
}

# Move whatever is at $1 into the backup folder.
backup() {
  local to="$BACKUP/${1#"$HOME"/}"
  if [ "$DRY" = 1 ]; then note "would back up: $1"; return 0; fi
  mkdir -p "$(dirname "$to")" && mv "$1" "$to" && note "backed up $1 to $to"
}

# Link $HOME/<$1> to the same path in this repository.
link() {
  local src="$REPO/$1" dst="$HOME/$1"
  if [ ! -e "$src" ]; then note "skipped, not in the repository: $1"; return 0; fi
  if [ "$(readlink "$dst" 2>/dev/null)" = "$src" ]; then return 0; fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    backup "$dst" || { FAILED+=("back up $dst"); return 0; }
  fi
  run mkdir -p "$(dirname "$dst")"
  run ln -s "$src" "$dst"
}

# ---------- steps ----------

install_homebrew() {
  say "Homebrew and apps"
  if [ ! -x /opt/homebrew/bin/brew ]; then
    # Asks for the Mac password.
    run_installer https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh /bin/bash
  fi
  [ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
  run brew bundle --no-upgrade --file="$REPO/Brewfile"
}

link_configs() {
  say "Config files"
  local f
  link .config/nvim
  link .config/herdr/config.toml
  link .config/git/ignore
  # File by file, so what fish writes for itself stays out of the repository.
  while IFS= read -r f; do
    case "$f" in */fish_variables) ;; *) link "$f" ;; esac
  done < <(git -C "$REPO" ls-files .config/fish)
  # fish rewrites this file, so it is copied once instead of linked.
  [ -e "$HOME/.config/fish/fish_variables" ] ||
    run cp "$REPO/.config/fish/fish_variables" "$HOME/.config/fish/fish_variables"
}

install_tools() {
  say "Node, npm tools, Rust, Claude Code, CodeGraph, BrowserSkill"
  export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
  run fish -c "nvm install $NODE_VERSION; and npm install -g ${NPM_GLOBALS[*]}"
  have rustup || run_installer https://sh.rustup.rs sh_args -y --no-modify-path
  have claude || run_installer https://claude.ai/install.sh bash
  if [ "$(codegraph --version 2>/dev/null)" != "$CODEGRAPH_VERSION" ]; then
    run_installer https://raw.githubusercontent.com/colbymchenry/codegraph/main/install.sh \
      env CODEGRAPH_VERSION="v$CODEGRAPH_VERSION" sh
  fi
  if [ "$(bsk --version 2>/dev/null)" != "bsk $BSK_VERSION" ]; then
    run_installer https://raw.githubusercontent.com/Tencent/BrowserSkill/main/install.sh \
      env BSK_VERSION="$BSK_VERSION" sh
  fi
  [ -e "$HOME/.claude/skills/browser-skill" ] || run bsk install-skill --harness claude-code
}

# sh_args <flags...> <file>: run the file with the flags after it.
sh_args() {
  local n=$# file="${!#}"
  sh "$file" "${@:1:n-1}"
}

setup_claude() {
  say "Claude Code: instructions, settings, skills"
  local s target="$HOME/.claude/settings.json" merged
  if [ -f "$HOME/.claude/CLAUDE.md" ] && [ ! -L "$HOME/.claude/CLAUDE.md" ] && [ ! -e "$HOME/.claude/CLAUDE.private.md" ]; then
    note "kept your own CLAUDE.md: move its private rules to ~/.claude/CLAUDE.private.md, then run this again"
  else
    link .claude/CLAUDE.md
  fi
  link .claude/statusline.sh
  for s in "${SKILLS[@]}"; do link ".claude/skills/$s"; done

  # Settings are merged, not linked: Claude Code writes to this file, and private
  # values must not end up in the repository. What is already on the Mac wins.
  if [ -e "$target" ]; then
    if merged="$(jq -s '.[0] * .[1]' "$REPO/.claude/settings.global.json" "$target")"; then
      if [ "$(jq -S . "$target")" != "$(jq -S . <<<"$merged")" ]; then
        note "settings.json: adding the missing general settings"
        if [ "$DRY" = 0 ]; then
          backup "$target" && (umask 077; printf '%s\n' "$merged" >"$target")
        fi
      fi
    else
      FAILED+=("merge $target"); note "FAILED: $target is not valid JSON, left alone"
    fi
  else
    run mkdir -p "$HOME/.claude"
    run install -m 600 "$REPO/.claude/settings.global.json" "$target"
  fi

  say "Claude Code: plugins and MCP servers"
  local entry plugin source state installed markets
  installed="$(claude plugin list 2>/dev/null)"
  markets="$(claude plugin marketplace list 2>/dev/null)"
  for entry in "${PLUGINS[@]}"; do
    IFS='|' read -r plugin source state <<<"$entry"
    if [ "$source" != - ] && [[ "$markets" != *"$source"* ]]; then
      run claude plugin marketplace add "$source" && markets="$markets $source"
    fi
    # Installed plugins keep the on or off state they have.
    [[ "$installed" == *"$plugin"* ]] && continue
    run claude plugin install "$plugin" && [ "$state" = off ] && run claude plugin disable "$plugin"
  done
  add_mcp codegraph codegraph serve --mcp
  add_mcp fast-ios fast-ios mcp
  add_mcp adrafinil /Applications/Adrafinil.app/Contents/Helpers/adrafinil mcp --tool claude-code
}

add_mcp() {
  local name="$1"; shift
  jq -e --arg n "$name" '.mcpServers[$n]' "$HOME/.claude.json" >/dev/null 2>&1 ||
    run claude mcp add --scope user "$name" -- "$@"
}

rex_look() {
  say "Rex look"
  local pair
  for pair in darkThemeID=ink-meridian lightThemeID=merino-light interfaceStyle=blendTheme \
    paneDensity=comfortable animationStyle=snappy appIcon=spook; do
    defaults read com.superlogical.rex "Workspace.${pair%%=*}" >/dev/null 2>&1 ||
      run defaults write com.superlogical.rex "Workspace.${pair%%=*}" "${pair#*=}"
  done
}

manual_steps() {
  say "Left for you to do by hand"
  sed -n '/^## Manual steps/,/^## /p' "$REPO/README.md" | sed '/^## /d'
  if [ -d "$BACKUP" ]; then note "Replaced files are in $BACKUP"; fi
  if [ "${#FAILED[@]}" -gt 0 ]; then
    say "These failed. Fix them and run setup.sh again:"
    printf '   - %s\n' "${FAILED[@]}"
    return 1
  fi
}

main() {
  case "${1:-}" in
    --dry-run) DRY=1; say "Dry run: nothing will be changed" ;;
    "") ;;
    *) echo "usage: $0 [--dry-run]" >&2; exit 2 ;;
  esac
  [ "$(uname -s)-$(uname -m)" = Darwin-arm64 ] || { echo "This is for a Mac with Apple silicon." >&2; exit 1; }
  install_homebrew
  link_configs
  install_tools
  setup_claude
  rex_look
  manual_steps
}

main "$@"
