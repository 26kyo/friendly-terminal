# friendly-terminal

> Ditch your mouse.

开箱即用的跨端终端提效套件与 AI Agent Skill：一套操作习惯同时对齐 **Linux / WSL / 远端服务器（`bash`）**、**macOS 本地（`zsh`）** 与 **Cursor / VS Code 集成终端**，可选附带跨平台 **`tmux` 底部实时状态栏监控** 与 **`Alt+y` / `Ctrl+b y` 一键复制上一条命令输出**。

## 核心特性

- **高辨识度提示符与日志配色**：`[user@host /full/pwd] ❯ ` 提示符；`LS_COLORS` 高亮可执行文件、`*.out`（青色）与 `*.err`（黄色），长日志与报错文件一眼定位。
- **高频快捷命令**：
  - 列目录与排序：`k` / `kk`（自然数字排序，如 `chr2` 在 `chr10` 前）、`lt` / `lr` / `lrt`（按时间正倒序）。
  - 跳转即列目录：`ck <dir>`、`ck.`。
  - 看宽表不炸行：`les`（`less -S`）、`lest`（Tab 对齐列后分页浏览 TSV）。
  - 常用缩写：`wl`（`wc -l`）、`cx`（`chmod +x`）、`tarx`（`tar -zxvf`）、`mv -i`、`cp -i`、存在 `trash-put` 时自动将 `rm` 映射为回收站。
- **macOS 原生适配**：自动处理 BSD `ls -v` 语义冲突（装有 Homebrew `coreutils` 时自动使用 `gls`，否则安全回退 `ls -G`），附带 `op='open'` 与基于 `pbcopy` 的 `rp` 路径复制；通过 `add-zsh-hook precmd` 设标题，不破坏 Cursor / VS Code Shell Integration。
- **WSL 提速**：自动剔除 `PATH` 中 `/mnt/[a-zA-Z]/*` 的 Windows 路径，避免 Tab 补全卡顿。
- **可选 `tmux` 增强（`--with-tmux`）**：
  - `Alt+y` 或 `Ctrl+b y` 复制上一条命令输出，`Ctrl+b Y` 复制当前窗格缓冲（Mac 本地走 `pbcopy`，Linux/SSH 走 OSC 52）。
  - 底部两行状态栏实时显示本机（Linux/macOS）或当前 SSH 节点的 CPU、内存、网速与磁盘占用。
- **无痛装卸**：以 `# >>> easy-terminal >>>` 幂等托管块写入并自动保留 `.bak.easy-terminal` 备份，支持 `--dry-run` 与 `--remove`。

## AI Agent 自动安装

把本仓库发给 Antigravity、Claude Code、Codex、Cursor 等任意 Coding Agent，让它按 [AGENT_INSTALL.md](./AGENT_INSTALL.md) 执行，即可一键完成 **本地（Mac / Linux / WSL）** 与 **远端 Linux 服务器** 的安装与校验。

## 手动快速安装

```bash
git clone --depth 1 https://github.com/26kyo/friendly-terminal.git /tmp/easy-terminal
# 自动识别当前 Shell（bash/zsh）并同时安装 tmux 监控与复制输出
bash /tmp/easy-terminal/easy-terminal/scripts/install_easy_terminal.sh --with-tmux
# 仅安装 Shell 配置（不装 tmux）
bash /tmp/easy-terminal/easy-terminal/scripts/install_easy_terminal.sh
```

- **macOS 推荐可选依赖**：`brew install tmux coreutils fzf`（解锁 `tmux`、`gls -v` 自然排序与 `Ctrl+R` 模糊历史搜索）。
- **macOS 快捷键提示**：无需修改 Terminal.app / iTerm2 / Cursor 的任何 Option 键设置，英文输入法下在 `tmux` 内直接按 **`Option+y`** 即可复制上一条输出（`Ctrl+b y` 全输入法通用）；若平时在 Cursor 不开 `tmux`，可按 [AGENT_INSTALL.md](./AGENT_INSTALL.md) 顺手加一条 4 行 `keybindings.json` 快捷键。
- **卸载托管块**：加 `--remove` 重新执行安装脚本即可。
