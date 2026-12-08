---
name: easy-terminal
description: >-
  Deploy, inspect, or sync portable terminal ergonomics (PS1 prompt,
  LS_COLORS/LSCOLORS, listing/nav aliases k/kk/lt/lr/lrt/ck/ck., safe mv/cp/trash-put rm,
  les/lest/wl/cx/tarx, WSL /mnt PATH cleanup, fzf completion, macOS zsh/op/rp parity,
  and portable tmux status monitor + Alt+y/Prefix+y copy-last-output) into ~/.bashrc,
  ~/.zshrc, and ~/.tmux.conf on Linux, WSL, macOS, and Cursor/VS Code terminals.
  Use when setting up easy-terminal on a new Linux/WSL/macOS account or server,
  sharing terminal conveniences, checking aliases, or syncing rc configs.
---

# Easy Terminal

Portable `bash` (`~/.bashrc`), macOS `zsh` (`~/.zshrc`), and cross-platform `tmux` (`~/.tmux.conf`) ergonomics packaged as idempotent managed blocks (`# >>> easy-terminal >>>`).

## Quick Reference (Aliases & Functions)

| Command | Bash ([easy-terminal.bashrc](./assets/easy-terminal.bashrc)) | Mac Zsh ([easy-terminal.zshrc](./assets/easy-terminal.zshrc)) | Purpose |
| :--- | :--- | :--- | :--- |
| `k` / `kk` | `ls -lvhF` / `ls -lAhF` | `gls -lvhF` (or BSD `ls -lhFG`) / `lAhF` | Human-readable vertical list / dotfiles |
| `lt` / `lr` / `lrt` | `ls -lhtF` / `ll -rF` / `ll -rtF` | Same (with `gls` or `-G`) | Sort by time / reverse / reverse time |
| `ck <dir>` / `ck.` | `cd "$@" && ls -lhvF` / `cd .. && ...` | Same (with `gls` or `ls -lhFG`) | Jump into or up a directory and list |
| `les` / `lest` | `less -S` / `column -t -s $'\t' "$@" \| less -S` | Same | No-wrap pager / aligned TSV pager |
| `wl` / `cx` / `tarx` | `wc -l` / `chmod +x` / `tar -zxvf` | Same | Line count / executable / extract `.tar.gz` |
| `mv` / `cp` / `rm` | `mv -i` / `cp -i` / `trash-put` (guarded) | `mv -i` / `cp -i` / `trash-put` (guarded) | Interactive overwrite; `rm` guarded |
| `EditBashrc` / `EditZshrc` | `EditBashrc` / `SourceBashrc` | `EditZshrc` / `SourceZshrc` | Quick edit and reload rc file |
| `op` / `rp` | Uses external scripts when present | `op='open'` / `rp` via `pbcopy` | Open file / copy `realpath` to clipboard |

## Portable `tmux` Features (`--with-tmux`)

Defined in [easy-terminal.tmux.conf](./assets/easy-terminal.tmux.conf) + [tmux-copy-last-output](./scripts/tmux-copy-last-output) + [tmux-sys-monitor](./scripts/tmux-sys-monitor):
- **Copy last command output (`Alt+y`, macOS `Option+y`, or `Ctrl+b y`) / copy pane scrollback (`Ctrl+b Y`)**: slices between the last two `] ❯ ` prompt markers; writes via `pbcopy` on local macOS and OSC 52 (`tmux load-buffer -w -`) on Linux/SSH. Binds both `M-y` and `¥` (macOS default `Option+y` output in English input mode), so macOS users do not need to change Terminal.app/iTerm2/Cursor Option-key settings.
- **Two-line bottom status monitor**: Forest Stone theme + mouse + `vi` copy mode (`v`/`y`/`Enter`); bottom line shows live CPU%, MEM, network `↑`/`↓M`, and disk usage on both **Linux** (`/proc` + `df`) and **macOS** (`top`/`vm_stat`/`netstat`), and auto-switches to remote **SSH Linux** stats (blue badge) when a pane runs `ssh` over an active `ControlMaster`.
- **Cursor / VS Code integration**: `easy-terminal.zshrc` uses `add-zsh-hook precmd` so IDE shell integration stays intact; on Linux login shells (Cursor Remote-SSH), ensure `~/.bash_profile` sources `~/.bashrc`.

## Workflows

### 1. Install or Update Locally (`--shell auto|bash|zsh`, optional `--with-tmux`)

1. Preview:
   ```bash
   bash scripts/install_easy_terminal.sh --with-tmux --dry-run
   ```
2. Apply idempotently (creates `<target>.bak.easy-terminal`, validates syntax):
   ```bash
   bash scripts/install_easy_terminal.sh --with-tmux
   ```
   Omit `--with-tmux` for shell-only install; pass `--shell zsh --target ~/.zshrc` or `--shell bash --target ~/.bashrc` explicitly when needed; `--remove` strips managed block(s).
3. Verify:
   ```bash
   bash -ic 'type k ck ck. lest les'   # or zsh -ic '...'
   ~/.local/bin/tmux-sys-monitor "$$" "bash"
   ```

### 2. Deploy to a Remote Linux / HPC Server

Obtain explicit user authorization for the target `<host>` before uploading or running remote commands. Once authorized:
- Copy this skill directory to `<host>:/tmp/easy-terminal-install` (or clone on the server if GitHub is reachable).
- Run `bash /tmp/easy-terminal-install/scripts/install_easy_terminal.sh --shell bash [--with-tmux]` and remove the temporary folder.
- Verify via `ssh <host> "bash -ic 'type k ck lest'"`.
