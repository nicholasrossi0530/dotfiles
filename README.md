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

Anything not listed here is intentionally not tracked. VS Code `keybindings.json` is not
tracked because it does not exist on this machine (no custom keybindings yet).

## Fresh-Mac bootstrap

On a brand-new Mac, three steps.

**1. Install Homebrew** (skip if already installed):

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
```

**2. Install chezmoi:**

```sh
brew install chezmoi
```

**3. Pull and apply this repo in one command:**

```sh
chezmoi init --apply git@github.com:nicholasrossi0530/dotfiles.git
```

Or over HTTPS if SSH keys are not set up yet:

```sh
chezmoi init --apply https://github.com/nicholasrossi0530/dotfiles.git
```

That clones the repo into `~/.local/share/chezmoi` and writes every managed file to its
home location. Then restore Homebrew packages:

```sh
brew bundle --global
```

New shell, and the environment matches. See "Secrets" below for the one manual step needed
to populate the VS Code audit token on a new machine.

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
