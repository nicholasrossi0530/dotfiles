#!/usr/bin/env bash
#
# install.sh - finish setting up runtimes that Homebrew does not manage.
# Run this as the LAST bootstrap step, AFTER `brew bundle --global`.
# Safe to re-run; every step is guarded and idempotent.
#
# Fresh-Mac order:
#   1. install Homebrew
#   2. brew install chezmoi
#   3. chezmoi init --apply git@github.com:nicholasrossi0530/dotfiles.git
#   4. brew bundle --global
#   5. ~/.local/share/chezmoi/install.sh   (this script)

set -uo pipefail

# ---- versions you can pin ----
# Note: this machine ran Node 16.20.2 (now end of life). Default here is the
# current LTS. Change NODE_VERSION to a specific version if a project needs it.
NODE_VERSION="--lts"
PYENV_PYTHON="3.12"
FLUTTER_CHANNEL="stable"

log()  { printf '\033[1m==>\033[0m %s\n' "$*"; }
skip() { printf '    (skip) %s\n' "$*"; }

# npm globals. Moved out of the Brewfile because `brew bundle` runs them before
# any Node exists on a fresh Mac.
NPM_GLOBALS=(
  "yarn"
  "vercel"
  "ts-node"
  "ganache-cli"
  "solhint"
  "ic-mops"
  "corepack"
  "@lagunagames/abi-compiler"
)

# ---- Node via nvm + global npm packages ----
log "Node (nvm)"
export NVM_DIR="$HOME/.nvm"
if [ ! -s "$NVM_DIR/nvm.sh" ]; then
  log "installing nvm"
  curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
fi
# shellcheck disable=SC1091
. "$NVM_DIR/nvm.sh"
nvm install "$NODE_VERSION"
nvm alias default "$NODE_VERSION"
nvm use default
log "npm global packages"
npm install -g "${NPM_GLOBALS[@]}"

# ---- Python via pyenv (installed by brew bundle) ----
if command -v pyenv >/dev/null 2>&1; then
  log "Python (pyenv $PYENV_PYTHON)"
  pyenv install -s "$PYENV_PYTHON"
  pyenv global "$PYENV_PYTHON"
else
  skip "pyenv not found; run 'brew bundle --global' first, then re-run this script"
fi

# ---- Flutter via fvm (installed by brew bundle) ----
if command -v fvm >/dev/null 2>&1; then
  log "Flutter (fvm $FLUTTER_CHANNEL)"
  fvm install "$FLUTTER_CHANNEL"
  fvm global "$FLUTTER_CHANNEL"
else
  skip "fvm not found; run 'brew bundle --global' first, then re-run this script"
fi

# ---- tmux plugins (tpm is cloned by chezmoi via .chezmoiexternal.toml) ----
if [ -x "$HOME/.tmux/plugins/tpm/bin/install_plugins" ]; then
  log "tmux plugins (tpm)"
  "$HOME/.tmux/plugins/tpm/bin/install_plugins"
else
  skip "tpm not present; run 'chezmoi apply' to clone it, then re-run this script"
fi

# ---- Shorebird (Flutter code push), optional ----
if [ ! -d "$HOME/.shorebird" ]; then
  skip "Shorebird not installed. To add it, see https://docs.shorebird.dev/"
fi

# Antigravity is referenced in .zshrc but has no scripted installer here; install
# it manually if you use it.

log "Done. Open a new shell so PATH and version managers reload."
