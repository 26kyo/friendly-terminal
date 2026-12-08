# Agent Installation Guide (`AGENT_INSTALL.md`)

> Instructions for AI coding agents (Antigravity, Claude Code, Codex, Cursor, Windsurf, etc.) to install the `easy-terminal` skill and apply its terminal configuration on **local machines (macOS / Linux / WSL)** and **remote Linux/HPC servers** on behalf of the user.

## Step 1: Confirm Scope & Habit Preferences with the User

Before modifying shell rc files, IDE keybindings, or remote hosts, explicitly confirm these items with the user:
1. **Targets**: local machine only, remote server(s), or both? If deploying over SSH, confirm the exact SSH alias/host (`<host>`).
2. **Modules**: shell config only (`~/.bashrc` / `~/.zshrc`), or full stack with `--with-tmux` (adds portable `~/.tmux.conf`, bottom live system monitor, and `Option+y` / `Alt+y` / `Ctrl+b y` copy-last-output)?
3. **Habit impact check**:
   - **Prompt (`PS1`)**: switches prompt to `[user@host /full/pwd] ❯ ` (required by `tmux-copy-last-output` to locate command boundaries). Warn if the user already uses Oh My Zsh / Starship / Powerlevel10k and confirm they are fine overriding it.
   - **Safe overwrites**: `mv -i` and `cp -i` ask before overwriting existing files (`rm` is untouched on macOS unless `trash-put` is installed).
   - **macOS `Option+y` in `tmux`**: works out of the box in English input mode via `¥` (`U+00A5`) without changing Terminal.app / iTerm2 / Cursor Option-key settings (preserves `Option+Left/Right` and Chinese `Shift+4` fullwidth `￥`).
4. **Non-`tmux` Cursor / VS Code shortcut (optional)**: ask if the user also wants `Option+y` (`alt+y`) bound in Cursor / VS Code `keybindings.json` so copying last command output works even outside `tmux`.

## Step 2: Install the `easy-terminal` Skill Locally (Optional if User Only Wants Terminal Setup)

Detect the active agent environment and pick the matching skills root:

| Agent / Tool | Typical Global Skills Directory |
| :--- | :--- |
| Antigravity | `~/.gemini/config/skills/` |
| Claude Code | `~/.claude/skills/` |
| Codex | `~/.codex/skills/` |
| Cursor | `~/.cursor/skills/` |
| Project-local (any agent) | `<project>/.agents/skills/` or `<project>/.claude/skills/` |

Clone the repository and copy `easy-terminal/` into `<SKILLS_DIR>/easy-terminal`:

```bash
git clone --depth 1 https://github.com/26kyo/friendly-terminal.git /tmp/easy-terminal-install
mkdir -p "<SKILLS_DIR>"
cp -r /tmp/easy-terminal-install/easy-terminal "<SKILLS_DIR>/easy-terminal"
chmod +x "<SKILLS_DIR>/easy-terminal/scripts/"*
```

*(If `<SKILLS_DIR>/easy-terminal` already exists, confirm before overwriting. Keep `/tmp/easy-terminal-install` until Step 4 if also deploying remotely, then remove it.)*

## Step 3: Apply Locally (macOS `zsh` / Linux & WSL `bash`)

1. Detect OS and default shell (`uname -s`, `$SHELL`).
2. Preview first if the user's rc file is heavily customized:
   ```bash
   bash "<SKILLS_DIR>/easy-terminal/scripts/install_easy_terminal.sh" --with-tmux --dry-run
   ```
3. Run idempotent installation (auto-selects `zsh` -> `~/.zshrc` on macOS or `bash` -> `~/.bashrc` on Linux/WSL; omit `--with-tmux` if shell-only):
   ```bash
   bash "<SKILLS_DIR>/easy-terminal/scripts/install_easy_terminal.sh" --with-tmux
   ```
4. Verify locally:
   - **Bash**: `bash -ic 'type k kk lt ck ck. les lest wl cx tarx'`
   - **Zsh (macOS)**: `zsh -ic 'type k kk lt ck ck. les lest op rp'`
   - **If `--with-tmux` was used**: `"$HOME/.local/bin/tmux-sys-monitor" "$$" "bash"` (should print a formatted status line) and check `command -v tmux`.
5. **macOS notes**:
   - Report optional Homebrew upgrades if missing (`brew install tmux coreutils fzf`) — do not install Homebrew packages without user confirmation.
   - Inside `tmux`, `Option+y` (English input mode) and `Ctrl+b y` (any input mode) both copy last command output without changing Terminal.app / iTerm2 / Cursor Option-key settings (`Ctrl+b Y` copies pane scrollback).
6. **Optional: Cursor / VS Code `Option+y` without `tmux`** (only if confirmed in Step 1):
   - Merge the following entry into the user's `keybindings.json` (macOS Cursor: `~/Library/Application Support/Cursor/User/keybindings.json`; VS Code: `~/Library/Application Support/Code/User/keybindings.json`) without removing existing bindings:
     ```json
     {
       "key": "alt+y",
       "command": "workbench.action.terminal.copyLastCommandOutput",
       "when": "terminalFocus"
     }
     ```

## Step 4: Apply on a Remote Linux / HPC Server

Choose the path matching where the agent is running:

### Path A: Agent is Already Running on the Server (e.g., Cursor / VS Code Remote-SSH)

```bash
git clone --depth 1 https://github.com/26kyo/friendly-terminal.git /tmp/easy-terminal-install
bash /tmp/easy-terminal-install/easy-terminal/scripts/install_easy_terminal.sh --shell bash --with-tmux
rm -rf /tmp/easy-terminal-install
```

*(Omit `--with-tmux` if the user only wants `~/.bashrc`.)*

### Path B: Agent is Running Locally and Deploying to `<host>` via SSH

Requires explicit user confirmation of `<host>`. Works even when the remote server has no direct GitHub access:

```bash
# 1. Copy the self-contained easy-terminal folder to a temporary directory on the server
scp -r "<SKILLS_DIR>/easy-terminal" "<host>:/tmp/easy-terminal-install"

# 2. Run idempotent installation on the server (omit --with-tmux if shell-only)
ssh "<host>" 'chmod +x /tmp/easy-terminal-install/scripts/* && bash /tmp/easy-terminal-install/scripts/install_easy_terminal.sh --shell bash --with-tmux && rm -rf /tmp/easy-terminal-install'
```

### Remote Verification & Login-Shell Check

1. Verify aliases loaded on the server:
   ```bash
   ssh "<host>" "bash -ic 'type k ck ck. les lest'"
   ```
2. **Cursor / VS Code Remote-SSH login shell check**: if `~/.bash_profile` exists on the server and does not source `~/.bashrc`, the installer prints a note. With user approval, append `[ -f ~/.bashrc ] && . ~/.bashrc` to `~/.bash_profile` so integrated login terminals load the new aliases automatically.
3. If `--with-tmux` was installed and a `tmux` session is already running, reload with `tmux source-file ~/.tmux.conf`.

## Step 5: Clean Up & Report Completion

Remove `/tmp/easy-terminal-install` locally if still present, then report to the user:
1. Which targets were configured (local rc / `~/.tmux.conf`, remote `<host>`).
2. Backup file paths created (`*.bak.easy-terminal`) and how to revert (`--remove`).
3. Any optional missing tools (`tmux`, `fzf`, `trash-cli`, or macOS `coreutils`) and whether `source ~/.bashrc` / `source ~/.zshrc` or a new terminal tab is needed to activate changes.
