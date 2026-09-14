#!/usr/bin/env bash
# macos-tune.sh - settings tuned for this specific machine:
# dev workstation + Ableton rig + travel laptop. Safe to re-run.
set -uo pipefail
echo "Applying macOS settings..."

# ---------------------------------------------------------------- keyboard
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3   # full keyboard access

# ---------------------------------------------------------------- UI speed
# The single biggest "this feels faster" change: kill the window animations.
defaults write NSGlobalDomain NSWindowResizeTime -float 0.001
defaults write NSGlobalDomain NSAutomaticWindowAnimationsEnabled -bool false
defaults write NSGlobalDomain NSScrollAnimationEnabled -bool true
defaults write NSGlobalDomain NSUseAnimatedFocusRing -bool false
defaults write com.apple.dock expose-animation-duration -float 0.12
defaults write com.apple.dock springboard-show-duration -float 0.1
defaults write com.apple.dock springboard-hide-duration -float 0.1
defaults write com.apple.dock autohide-time-modifier -float 0.15
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.finder DisableAllAnimations -bool true

# ---------------------------------------------------------------- text entry
# Smart quotes and dashes corrupt code and terminal paste. Off.
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false

# ---------------------------------------------------------------- Finder
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"     # list view
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"     # search current folder
defaults write com.apple.finder _FXSortFoldersFirst -bool true
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.finder QuitMenuItem -bool true
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true
defaults write com.apple.frameworks.diskimages skip-verify -bool true

# ---------------------------------------------------------------- Dock
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock minimize-to-application -bool true
defaults write com.apple.dock mru-spaces -bool false    # REQUIRED for AeroSpace:
                                                        # stops macOS reordering Spaces
defaults write com.apple.dock tilesize -int 44
defaults write com.apple.dock magnification -bool false
defaults write com.apple.dock show-process-indicators -bool true

# Hot corners: bottom-right = lock screen (travel laptop), top-right = Mission Control
defaults write com.apple.dock wvous-br-corner -int 13
defaults write com.apple.dock wvous-br-modifier -int 0
defaults write com.apple.dock wvous-tr-corner -int 2
defaults write com.apple.dock wvous-tr-modifier -int 0

# ---------------------------------------------------------------- screenshots
mkdir -p "$HOME/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Screenshots"
defaults write com.apple.screencapture type -string "png"
defaults write com.apple.screencapture disable-shadow -bool true
defaults write com.apple.screencapture show-thumbnail -bool false

# ---------------------------------------------------------------- security (travel laptop)
defaults write com.apple.screensaver askForPassword -int 1
defaults write com.apple.screensaver askForPasswordDelay -int 0
defaults write com.apple.LaunchServices LSQuarantine -bool false   # no "downloaded from internet" nag

# ---------------------------------------------------------------- audio production
# App Nap throttles background processes. On a DAW that means dropouts and
# stalled plugin scans. Turn it off globally.
defaults write NSGlobalDomain NSAppSleepDisabled -bool true

# Keep the sample library out of Spotlight. 175 GB of WAVs is the single
# largest thing mds indexes on this machine and you never search it by content.
for d in "$HOME/Music/Samples" "$HOME/Music/Projects" "$HOME/Library/Developer" "$HOME/workspace"; do
  [ -d "$d" ] && touch "$d/.metadata_never_index" 2>/dev/null && echo "  spotlight: excluded $d"
done

# Pre-register Time Machine exclusions so the first backup does not copy 100 GB
# of caches. These are inert until a destination exists.
for d in "$HOME/Library/Caches" "$HOME/.gradle" "$HOME/.npm" "$HOME/.nvm" \
         "$HOME/.pub-cache" "$HOME/Library/Developer/Xcode/DerivedData" \
         "$HOME/Library/Developer/CoreSimulator" "$HOME/.android/avd" \
         "$HOME/.cache" "$HOME/OrbStack"; do
  [ -e "$d" ] && tmutil addexclusion "$d" 2>/dev/null && echo "  timemachine: excluded $d"
done

# ---------------------------------------------------------------- misc
defaults write com.apple.CrashReporter DialogType -string "none"
defaults write com.apple.print.PrintingPrefs "Quit When Finished" -bool true
defaults write com.apple.helpviewer DevMode -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false
defaults write com.apple.TextEdit RichText -int 0

killall Finder Dock SystemUIServer 2>/dev/null || true
echo "Done. Log out and back in for everything to take effect."
