# dotfiles

My personal config for macOS (desktop) and Linux (headless servers). One repo,
one command gets a new machine far enough for Claude Code to finish the job.
Flat and symlink-based — each top-level folder is a tool; `scripts/setup.sh`
links its files to where the tool expects them.

```
zsh/  git/  ssh/  claude/  ghostty/  zellij/  nvim/  vpn/  scripts/
```

---

## Bootstrap a new machine

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/niklashargarter/dotfiles/main/scripts/bootstrap.sh)
```

`bootstrap.sh` needs you at the keyboard for sudo and the Claude login. It
installs git (Homebrew on macOS), clones the repo over HTTPS, installs Claude
Code, runs `setup.sh`, and opens Claude with "Set up this machine."

Claude then follows [`CLAUDE.md`](CLAUDE.md): it fixes whatever `setup.sh`
tripped on, verifies the result, and walks you through only what needs you —
SSH keys, `gh auth login`, VPN credentials. Secrets stay out of the conversation.

`setup.sh` is idempotent. It installs packages (brew on macOS, apt on Linux),
symlinks every config, clones Oh My Zsh and its plugins, makes zsh the login shell, and
sets the repo remote to fetch over HTTPS and push over SSH.

---

## The stack

| Area | Tool | Config |
|---|---|---|
| Shell | Zsh + Oh My Zsh + Powerlevel10k | `zsh/` |
| Terminal | [Ghostty](https://ghostty.org) | `ghostty/config` |
| Multiplexer | [Zellij](https://zellij.dev) | `zellij/config.kdl` |
| Editor | [Neovim](https://neovim.io) — small hand-written Lua config | `nvim/` (docs in `nvim/README.md`) |
| AI CLI | [Claude Code](https://claude.com/claude-code) | `claude/` |
| VCS | Git | `git/gitconfig` |
| SSH | Modular, self-documenting config | `ssh/config` |
| VPN | [OpenConnect](https://www.infradead.org/openconnect/) (AnyConnect-compatible) | `vpn/creds.template` |

---

## How it works

**Symlinks, no stow.** `setup.sh` holds a plain map — repo file → system path:

```
zsh/zshrc          → ~/.zshrc
zsh/p10k.zsh       → ~/.p10k.zsh
ghostty/config     → ~/.config/ghostty/config
```

Files are named plainly in the repo (`gitconfig`, not `.gitconfig`) and the
map puts them where they belong. To see or change what links where, read the
`link …` block in `scripts/setup.sh`.

**Stock Oh My Zsh + Powerlevel10k.** `zsh/zshrc` holds only the plugin list and
personal bits; `zsh/p10k.zsh` is the generated config (`p10k configure` to change
it). OMZ and plugins are plain clones updated by `setup.sh`. Project scripts stay
`#!/usr/bin/env bash`; check them with `shellcheck`.

---

## Daily usage

### Shell (`zsh/zshrc`)

```
ll         eza long listing (git-aware)
v / g      nvim / git
gst gd gco gsw gl gp …  Oh My Zsh git aliases, tab-complete branches
cd         zoxide jump (cdi = fzf pick)
keys       every zsh binding, fuzzy-searchable
focus      this week's FOCUS.md (focus -e to edit)
tools      what the installed CLI tools do (TOOLS.md)
clip       copy args or stdin to your local clipboard, also over SSH/zellij
```

| Keys | Action |
|---|---|
| `Ctrl-W` / `Alt-Backspace` | delete word back |
| `Ctrl-U` / `Ctrl-K` | delete to line start / end |
| `Ctrl-A` / `Ctrl-E`, `Alt-B` / `Alt-F` | line start / end, word back / forward |
| `Ctrl-Y` | paste last deleted text |
| `Ctrl-R` / `Ctrl-T` / `Alt-C` | fzf history / file / dir |
| `Tab` | fuzzy completion menu (fzf-tab), case-insensitive |
| `→` | accept the grey autosuggestion |
| `↑` / `↓` | history matching what's typed |

### Zellij — persistent work sessions

Sessions live on the machine and survive disconnect. SSH into a workstation and
you're dropped straight back into your `main` session.

```
zj [name]   attach-or-create a session   (zj, zj build, zj scrape …)
```

Auto-resume: an **interactive SSH login auto-attaches** to `main`. Local shells,
scp, and scripts are untouched. Bypass with `NO_ZELLIJ=1 ssh host`.

Inside a session:

| Keys | Action |
|---|---|
| `Ctrl+o d` | **detach** — leaves the session running on the box |
| `Ctrl+o w` | session manager — switch / create / rename |
| `Ctrl+p` / `Ctrl+t` / `Ctrl+n` | pane / tab / resize modes |

Rule of thumb: **detach (`Ctrl+o d`), never `exit`**, on sessions you want to
keep alive. One session per task; the machine already isolates your work.

### SSH keys

`ssh/config` is the single source of truth. Each managed host has a
`# deploy: server|manual` marker above it and an `IdentityFile`:

```sshconfig
# deploy: server
Host slifer
    HostName 193.175.188.174
    User niklas
    IdentityFile ~/.ssh/id_ed25519_slifer
```

```bash
./scripts/setup-ssh-keys.sh           # every annotated host
./scripts/setup-ssh-keys.sh slifer    # just one
```

You type a key's passphrase once; the agent keeps the key, and on macOS Keychain
remembers the passphrase (`Host *` block in `ssh/config`).

- `server` — generates the key and `ssh-copy-id`s it to the host (you have
  password/SSH access already).
- `manual` — generates the key and copies the pubkey to your clipboard to paste
  into a web UI:

  | Service | Paste at |
  |---|---|
  | GitHub | `github.com/settings/ssh/new` |
  | GitLab | `<host>/-/user_settings/ssh_keys` |
  | Forgejo / Gitea | `<host>/user/settings/keys` |

Idempotent — existing keys are reused. Keys are per-machine and never committed
(`*.key`/`*.pem` gitignored). Deployed server keys must be removed manually from
each host's `~/.ssh/authorized_keys`.

### Ghostty over SSH

Ghostty uses `TERM=xterm-ghostty`, which remote machines don't recognize
(garbled keys/colors). The config enables Ghostty's own fix:

```
shell-integration-features = cursor,title,ssh-env,ssh-terminfo
```

`ssh-terminfo` installs Ghostty's terminfo on machines you control; `ssh-env`
falls back to `xterm-256color` on machines you don't. Nothing to run per host.

`clip` (`bin/clip`) copies to the clipboard of the machine you're sitting at,
from any box you're SSH'd into, via OSC 52 — the escape sequence zellij uses when
you select text. It also works from Claude Code's Bash tool, so Claude can hand
you a command to paste instead of you selecting it out of the chat. One trailing
newline is dropped, so a pasted command waits for Enter.

### Claude Code

Only the statusline is tracked. `~/.claude/settings.json` is a local file
Claude Code owns (theme, auto-mode rules, …); `setup.sh` just adds the
`statusLine` entry if it's missing:
```
dotfiles | main | S:0 U:2 A:1 | ctx 24% · 48k/200k
```
Computed locally from the session transcript (`claude/statusline-context.py`) —
no network. Keep context under ~60% for best results.

### VPN (OpenConnect)

On macOS a root launchd daemon (`vpn/vpnd`, installed by `setup.sh`) holds the
connection: it stays up while `~/.vpn-on` exists and redials whenever the
network changes (sleep at home, wake on eduroam). No `sudo` per connect.
macOS only; Linux boxes don't get openconnect.

```bash
cp vpn/creds.template ~/.vpn-creds && chmod 600 ~/.vpn-creds
# then edit ~/.vpn-creds — gitignored, never committed
```

`~/.vpn-creds`, one value per line:

```
your-vpn-gateway.com   # gateway host
YOUR_USERNAME
YOUR_PASSWORD
YOUR_GROUP             # auth group, as listed in the GROUP: prompt
```

If the gateway wants a client certificate ("Certificate Validation Failure"),
export it from the keychain to `~/.vpn-cert.pem` (cert + unencrypted key);
`vpnup` picks it up. macOS writes legacy RC2 PKCS#12, hence `-legacy`:

```bash
security export -t identities -f pkcs12 -P "" -o /tmp/vpn.p12
(umask 077; openssl pkcs12 -legacy -in /tmp/vpn.p12 -nodes -passin pass: -out ~/.vpn-cert.pem)
rm /tmp/vpn.p12
```

| Alias | Action |
|---|---|
| `vpnup` | connect with saved creds; on macOS, stay connected across networks |
| `vpndown` | disconnect |
| `vpnstat` | one-line status: off, connecting, or connected since when and via which interface |
| `vpnlog` | macOS: recent daemon and openconnect output, for debugging |

---

## Updating an existing machine

Tell Claude "update this machine" in `~/dotfiles`. It pulls, re-runs `setup.sh`,
verifies, and reconciles local edits; `CLAUDE.md` has the procedure. By hand
it's `git pull && ./scripts/setup.sh && exec zsh`.

## Adding things

| Want | Do |
|---|---|
| New alias / shell tweak | edit `zsh/zshrc` |
| New app config | drop the file in a folder, add a `link` line in `scripts/setup.sh`, re-run it |
| New SSH host | add a `Host` block + `# deploy:` marker to `ssh/config`, run `setup-ssh-keys.sh <host>` |
| Node on a Linux box | not in the baseline (apt's is stale, Claude doesn't need it). Where you need it: `curl -fsSL https://deb.nodesource.com/setup_lts.x \| sudo -E bash - && sudo apt-get install -y nodejs` |
| New step that needs a human | add it to the table in `CLAUDE.md` |
| ROS / robotics helpers | `zsh/robotics.zsh` — active only where `/opt/ros` or `~/ros-lyrical` exists: pixi on PATH, `rosenv`, `base-rviz` |
| Neovim on a Linux box | not in the baseline; install per machine when wanted. The config is already linked to `~/.config/nvim` |
| Machine-specific bits | `~/.zshrc.local` — sourced if present, not in the repo |

## Teardown

There's no universal full-teardown — every machine has a different pile of
installed tooling. So it's split: a safe unlink script, plus a per-machine menu.

**Safe reset (always fine):**

```bash
DRY_RUN=1 ~/dotfiles/scripts/teardown.sh   # preview — changes nothing
~/dotfiles/scripts/teardown.sh             # do it
```

Removes only symlinks pointing into `~/dotfiles` — no packages, no app data.
It **discovers** them (scans `~`, `~/.config`, `~/.claude`) rather than working
from a fixed list, so it also clears **stale links left by old reworks** on a
machine that drifted from the current repo — dead links included. Your repo, SSH
keys, shell history, and `~/.vpn-creds` are left alone.

**Per-machine cleanup** — pick only what applies; none of it is needed to re-run
`setup.sh`:

| What | Command |
|---|---|
| Oh My Zsh and caches | `rm -rf ~/.oh-my-zsh ~/.zcompdump* ~/.cache/gitstatus` |
| Neovim state/data (keeps binary) | `rm -rf ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim` |
| Claude Code data ⚠ | `rm -rf ~/.claude` |
| brew/apt packages (shared) | uninstall only if unused elsewhere |

**Never remove without intent:** `~/.ssh/` keys, `~/.vpn-creds`,
`~/.zsh_history`, the `~/dotfiles` repo.

**Or hand it to Claude** — paste this into Claude Code *on the target machine*
to wipe it before a clean reinstall:

```text
Wipe this machine's dotfiles footprint so I can re-run ~/dotfiles/scripts/setup.sh
from a clean state. Rules:
1. First run ~/dotfiles/scripts/teardown.sh (safe unlink) and show the output.
2. Read setup.sh, inventory what it installs, and check what's actually present
   here (packages, nvim data, ~/.claude, npm globals, caches).
3. Show a numbered removal plan grouped by risk. Do NOT run destructive commands
   (rm -rf, brew/apt uninstall, deleting ~/.claude) until I approve.
4. Never touch: ~/.ssh/ keys, ~/.vpn-creds, ~/.zsh_history, ~/dotfiles.
5. Shared tooling (brew/apt, ~/.npm-global) — ask per item before removing.
6. After I approve, print the rebuild step: bootstrap.sh.
```
