# dotfiles

My macOS (Apple Silicon) development environment, managed with [chezmoi](https://chezmoi.io).
Cloning and applying this repo on a fresh Mac reproduces my shell, terminal, prompt,
multiplexer, editor config, and installed Homebrew packages.

## What is managed

| File | Target location | Notes |
|------|-----------------|-------|
| `.zshrc` | `~/.zshrc` | zsh shell config |
| `.gitconfig` | `~/.gitconfig` | git identity and LFS filters |
| `starship.toml` | `~/.config/starship.toml` | starship prompt |
| `ghostty/config` | `~/.config/ghostty/config` | Ghostty terminal (XDG path) |
| `.tmux.conf` | `~/.tmux.conf` | tmux multiplexer |
| `settings.json` | `~/Library/Application Support/Code/User/settings.json` | VS Code settings (chezmoi template, see Secrets) |
| `.Brewfile` | `~/.Brewfile` | Homebrew package manifest (`brew bundle dump --global`) |
| `git/ignore` | `~/.config/git/ignore` | global gitignore (macOS and editor junk) |

The repo also ships helper files that are not written into your home directory:
`install.sh` (runtime bootstrap, see below), `macos-defaults.sh` (optional system
preferences), and `.chezmoiexternal.toml` (auto-clones tmux's plugin manager, tpm, into
`~/.tmux/plugins/tpm` on apply).

Anything not listed here is intentionally not tracked. VS Code `keybindings.json` is not
tracked because it does not exist on this machine (no custom keybindings yet).

## Fresh-Mac bootstrap

**0. Prerequisite: SSH key for GitHub.** The apply command uses an SSH URL, and private
keys are never stored in this repo, so generate a fresh key and add it to GitHub first (or
use the HTTPS apply line instead).

```sh
ssh-keygen -t ed25519 -C "nrossi0530@gmail.com"
pbcopy < ~/.ssh/id_ed25519.pub   # paste into GitHub > Settings > SSH and GPG keys
```

**1. Install Homebrew:**

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
```

**2. Install chezmoi:**

```sh
brew install chezmoi
```

**3. Pull and apply this repo** (clones into `~/.local/share/chezmoi`, writes every managed
file, and clones tpm):

```sh
chezmoi init --apply git@github.com:nicholasrossi0530/dotfiles.git
# or, without an SSH key:
chezmoi init --apply https://github.com/nicholasrossi0530/dotfiles.git
```

**4. Install Homebrew packages:**

```sh
brew bundle --global
```

**5. Set up the runtimes Homebrew does not manage** (Node via nvm, the npm globals, pyenv
Python, fvm Flutter, tmux plugins). Idempotent and safe to re-run:

```sh
~/.local/share/chezmoi/install.sh
```

**6. (Optional) Apply macOS system preferences** (key repeat, Finder, screenshots, Dock):

```sh
~/.local/share/chezmoi/macos-defaults.sh
```

Open a new shell and the environment matches. See "Secrets" below for the one manual step
to populate the VS Code audit token.

## Day-to-day use

```sh
chezmoi edit ~/.zshrc      # edit a managed file (edits the source, not the live file)
chezmoi diff               # preview what would change before applying
chezmoi apply              # apply source changes to your home directory
chezmoi add ~/.newfile     # start managing a new file
chezmoi cd                 # drop into the source repo to git commit/push
chezmoi update             # pull latest from GitHub and apply
```

After committing changes in the source repo, push them:

```sh
chezmoi cd
git add -A && git commit -m "update" && git push
```

## Secrets

This repo is **private** and, by policy, contains **no secrets**. Two exclusions were made
when it was set up.

**1. VS Code OpenAPI audit token (templated).** `settings.json` contains an
`openapi.securityAuditToken` for the 42Crunch extension. In the repo it is a chezmoi
template placeholder, not the real value:

```jsonc
"openapi.securityAuditToken": "{{ .openapiSecurityAuditToken }}",
```

The real value lives in `~/.config/chezmoi/chezmoi.toml`, which is machine-local and never
committed:

```toml
[data]
    openapiSecurityAuditToken = "<the token>"
```

On a new machine, `chezmoi apply` will render this as an empty string until you add that
value to `~/.config/chezmoi/chezmoi.toml`. Pull the token from your password manager. As a
hardening upgrade you can read it from the macOS Keychain instead by changing the template
to `{{ keyring "openapi-audit-token" "vscode" }}` and storing it with
`security add-generic-password`.

**2. Old employer credentials in `.zshrc` (removed).** The previous `.zshrc` had a large
commented-out block of dead exports from a former job (nameless.io) containing real-looking
GitHub tokens, Firebase and Google API keys, LaunchDarkly and Mailgun keys, Recurly keys,
and a session password. All of it was commented out and inert. It was stripped before the
file was committed. Only the functional configuration was kept. If any of those credentials
were ever real, rotate them; they should be considered exposed on the old machine regardless.

If a future config file needs a secret, keep it out of the repo with one of:

1. A local unmanaged sidecar file (`~/.config/zsh/secrets.zsh`) sourced from `.zshrc`.
2. The macOS Keychain, read at runtime.
3. chezmoi templating from a password manager (1Password, Bitwarden, `pass`, Keychain).
   See https://chezmoi.io/user-guide/password-managers/.

## Notes

- Repo visibility: **private**. Do not make it public without re-auditing every file.
- The Brewfile is captured with `--global` so it lives at `~/.Brewfile` and is restored with
  `brew bundle --global`.
- The Ghostty config is managed at `~/.config/ghostty/config`, Ghostty's documented XDG
  path, so a fresh Mac loads it automatically. The original machine also had a stray
  `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty` (with a `.ghostty`
  extension) that Ghostty does not auto-load; it is not tracked here.
- npm global packages are installed by `install.sh` after Node exists, not by `brew bundle`
  (a fresh Mac has no Node at bundle time). Node defaults to the current LTS; this machine
  previously ran Node 16.20.2 (end of life). Pin exact versions at the top of `install.sh`.
- OrbStack is tracked as `cask "orbstack"` in the Brewfile (it had been installed manually).
- tmux: tpm is auto-cloned on `chezmoi apply`, and `install.sh` runs its plugin install step.
- Not captured, install manually if you still use them: Antigravity, Shorebird, and any
  erlang/openssl toolchains the old Intel `.zshrc` referenced (those PATH lines were removed).
