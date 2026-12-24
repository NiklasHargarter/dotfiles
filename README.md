# dotfiles

Personal config for macOS (desktop) and Linux (headless servers). Each top-level
folder is one tool; `scripts/setup.sh` symlinks its files into place (see its
`link …` block) and installs the packages.

| Area | Tool | Config |
|---|---|---|
| Shell | Zsh + Oh My Zsh + Powerlevel10k (`p10k configure` to restyle) | `zsh/` |
| Terminal | Ghostty (macOS) | `ghostty/config` |
| Multiplexer | Zellij | `zellij/config.kdl` |
| Editor | Neovim, minimal: theme, treesitter, telescope, oil, which-key | `nvim/` |
| AI | Claude Code statusline, instructions for all machines (`claude/CLAUDE.md`) | `claude/` |
| Git, SSH | | `git/gitconfig`, `ssh/config` |
| VPN (macOS) | OpenConnect | `vpn/` |

## New machine / update

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/niklashargarter/dotfiles/main/scripts/bootstrap.sh)
```

Installs git and Claude Code, clones the repo, runs `setup.sh`, and opens Claude
with "Set up this machine." Claude follows [`CLAUDE.md`](CLAUDE.md) and asks you
only for what needs you: sudo, SSH keys, `gh auth login`, VPN creds.

To update, tell Claude "update this machine" in `~/dotfiles`, or by hand:
`git pull && ./scripts/setup.sh && exec zsh`.

## Daily use

```
ll / lt     eza listing with git status / tree (ls stays ls)
v / g       nvim / git (Oh My Zsh git aliases: gst gd gco gl gp …)
z / zi      zoxide jump by name / fzf picker (cd stays plain cd)
keys        every zsh binding, fuzzy-searchable
sysup       upgrade system packages (apt or brew); setup.sh never does
clip        copy args or stdin to your local clipboard, also over SSH and zellij
zj [name]   attach to or create a zellij session (default: main)
```

Ctrl-R / Ctrl-T / Alt-C are fzf history / file / dir; Tab is a fuzzy completion
menu; → accepts the grey suggestion.

**Zellij:** an interactive SSH login auto-attaches to `main` (bypass with
`NO_ZELLIJ=1 ssh host`). Detach with `Ctrl+o d` instead of `exit` to keep a
session running; `Ctrl+o w` switches sessions.

**nvim:** press space and wait for the key list. `-` opens the directory as an
editable buffer, `<space>ff` / `<space>fg` find files / grep. Not installed on
Linux by default; the config is linked anyway.

**Ghostty over SSH** works without per-host setup: `ssh-env` shell integration
sends `TERM=xterm-256color`, so nothing is installed on the remote.

## SSH keys

`ssh/config` lists every host with a `# deploy: server|manual` marker and an
`IdentityFile`. `./scripts/setup-ssh-keys.sh [host]` generates missing keys:
`server` hosts get it via `ssh-copy-id`, `manual` ones (GitHub, GitLab) put the
pubkey on your clipboard to paste in the web UI. Keys are per machine, never
committed. The passphrase is typed once per session; macOS Keychain remembers it.

## VPN (macOS)

A root launchd daemon (`vpn/vpnd`) keeps the tunnel up while `~/.vpn-on` exists
and redials on network change. `vpnup` / `vpndown` / `vpnstat` / `vpnlog`.

`~/.vpn-creds` (mode 600, from `vpn/creds.template`): gateway, user, password,
auth group, one per line. If the gateway wants a client cert, export it from the
keychain to `~/.vpn-cert.pem`:

```bash
security export -t identities -f pkcs12 -P "" -o /tmp/vpn.p12
(umask 077; openssl pkcs12 -legacy -in /tmp/vpn.p12 -nodes -passin pass: -out ~/.vpn-cert.pem)
rm /tmp/vpn.p12
```

## Adding things

- Shell tweak: `zsh/zshrc`. Machine-only bits: `~/.zshrc.local`. Claude Code
  runs agent commands in bash (`CLAUDE_CODE_SHELL` in `zsh/zshenv`); any other
  zsh without a TTY skips Oh My Zsh, the prompt and the eza/zoxide aliases.
- App config: add the file and a `link` line in `scripts/setup.sh`.
- SSH host: `Host` block + `# deploy:` marker, then `setup-ssh-keys.sh <host>`.
- ROS helpers: `zsh/robotics.zsh`, active only where ROS is installed.
- Human setup step: the table in `CLAUDE.md`.

## Teardown

`scripts/teardown.sh` (`DRY_RUN=1` to preview) removes every symlink pointing
into `~/dotfiles`, stale ones included, and nothing else. For a deeper wipe, ask
Claude to plan it, and never let it touch `~/.ssh`, `~/.vpn-creds`,
`~/.zsh_history` or `~/dotfiles`.
