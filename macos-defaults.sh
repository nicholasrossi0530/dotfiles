#!/usr/bin/env bash
#
# macos-defaults.sh - conservative macOS system preferences.
# Optional. Run once on a fresh Mac if you want these. Safe to re-run.
# Review before running and comment out anything you do not want.

set -uo pipefail

# Keyboard: fast key repeat, disable the press-and-hold accent popup
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

# Finder: show all extensions, path bar, status bar; no .DS_Store on network or USB
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# Screenshots: save to ~/Screenshots as PNG
mkdir -p "$HOME/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Screenshots"
defaults write com.apple.screencapture type -string "png"

# Dock: autohide, do not show recent apps
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock show-recents -bool false

killall Finder Dock SystemUIServer 2>/dev/null || true
echo "macOS defaults applied. Some changes need a logout and login to fully take effect."
