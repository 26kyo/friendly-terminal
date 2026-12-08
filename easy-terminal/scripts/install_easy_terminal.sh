#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ASSETS_DIR="${SCRIPT_DIR}/../assets"
BEGIN_MARK="# >>> easy-terminal >>>"
END_MARK="# <<< easy-terminal <<<"

SHELL_TYPE="auto"
TARGET=""
TMUX_TARGET="${HOME}/.tmux.conf"
BIN_DIR="${HOME}/.local/bin"
WITH_TMUX=0
MODE="install"

usage() {
  cat <<'EOF'
Usage: install_easy_terminal.sh [--shell auto|bash|zsh] [--target PATH] [--with-tmux] [--dry-run | --remove]
  --shell TYPE    Target shell template: auto (default), bash, or zsh
  --target PATH   Target rc file (default: ~/.bashrc for bash, ~/.zshrc for zsh)
  --with-tmux     Also install portable ~/.tmux.conf block + tmux monitor/copy scripts into ~/.local/bin
  --dry-run       Print updated file(s) without modifying targets
  --remove        Remove easy-terminal managed block(s) from targets
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --shell)
      [[ $# -ge 2 ]] || { echo "missing value for --shell" >&2; exit 2; }
      SHELL_TYPE="$2"
      shift 2
      ;;
    --target)
      [[ $# -ge 2 ]] || { echo "missing value for --target" >&2; exit 2; }
      TARGET="$2"
      shift 2
      ;;
    --with-tmux) WITH_TMUX=1; shift ;;
    --dry-run) MODE="dry-run"; shift ;;
    --remove) MODE="remove"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ "$SHELL_TYPE" == "auto" ]]; then
  if [[ "$TARGET" == *zshrc* ]]; then
    SHELL_TYPE="zsh"
  elif [[ "$TARGET" == *bashrc* ]]; then
    SHELL_TYPE="bash"
  elif [[ "${SHELL:-}" == */zsh ]]; then
    SHELL_TYPE="zsh"
  else
    SHELL_TYPE="bash"
  fi
fi

case "$SHELL_TYPE" in
  bash)
    BLOCK_FILE="${ASSETS_DIR}/easy-terminal.bashrc"
    : "${TARGET:=${HOME}/.bashrc}"
    ;;
  zsh)
    BLOCK_FILE="${ASSETS_DIR}/easy-terminal.zshrc"
    : "${TARGET:=${HOME}/.zshrc}"
    ;;
  *)
    echo "unsupported --shell: $SHELL_TYPE (use bash or zsh)" >&2
    exit 2
    ;;
esac

[[ -f "$BLOCK_FILE" ]] || { echo "missing template: $BLOCK_FILE" >&2; exit 1; }

strip_block() {
  local src="$1"
  [[ -f "$src" ]] || return 0
  awk -v b="$BEGIN_MARK" -v e="$END_MARK" '
    $0 == b { skip = 1; next }
    $0 == e { skip = 0; next }
    !skip { print }
  ' "$src"
}

apply_managed_block() {
  local target="$1" block_file="$2" label="$3" syntax_cmd="${4:-}"
  local target_dir tmp
  target_dir="$(dirname "$target")"
  mkdir -p "$target_dir"
  tmp="$(mktemp "${target_dir}/.easy-terminal.XXXXXX")"

  strip_block "$target" > "$tmp"
  if [[ "$MODE" != "remove" ]]; then
    if [[ -s "$tmp" ]] && [[ -n "$(tail -c 1 "$tmp" 2>/dev/null || true)" ]]; then
      printf '\n' >> "$tmp"
    fi
    if [[ -s "$tmp" ]] && [[ -n "$(tail -n 1 "$tmp" 2>/dev/null || true)" ]]; then
      printf '\n' >> "$tmp"
    fi
    {
      printf '%s\n' "$BEGIN_MARK"
      cat "$block_file"
      printf '%s\n' "$END_MARK"
    } >> "$tmp"
  fi

  if [[ "$MODE" == "dry-run" ]]; then
    printf '=== %s ===\n' "$target"
    cat "$tmp"
    rm -f "$tmp"
    return 0
  fi

  if [[ -n "$syntax_cmd" ]]; then
    "$syntax_cmd" -n "$tmp"
  fi

  if [[ -f "$target" ]] && cmp -s "$target" "$tmp"; then
    rm -f "$tmp"
    echo "unchanged (${label}): $target"
    return 0
  fi

  if [[ -f "$target" ]]; then
    cp -p "$target" "${target}.bak.easy-terminal"
  fi
  mv "$tmp" "$target"
  echo "${MODE} (${label}): $target"
}

syntax_tool=""
if [[ "$SHELL_TYPE" == "bash" ]]; then
  syntax_tool="bash"
elif command -v zsh >/dev/null 2>&1; then
  syntax_tool="zsh"
fi

apply_managed_block "$TARGET" "$BLOCK_FILE" "$SHELL_TYPE" "$syntax_tool"

if [[ "$WITH_TMUX" -eq 1 ]]; then
  TMUX_BLOCK="${ASSETS_DIR}/easy-terminal.tmux.conf"
  [[ -f "$TMUX_BLOCK" ]] || { echo "missing template: $TMUX_BLOCK" >&2; exit 1; }
  apply_managed_block "$TMUX_TARGET" "$TMUX_BLOCK" "tmux"

  if [[ "$MODE" == "install" ]]; then
    mkdir -p "$BIN_DIR"
    for s in tmux-copy-last-output tmux-sys-monitor; do
      src="${SCRIPT_DIR}/${s}"
      dst="${BIN_DIR}/${s}"
      [[ -f "$src" ]] || { echo "missing script: $src" >&2; exit 1; }
      cp -f "$src" "$dst"
      chmod +x "$dst"
    done
    echo "installed scripts in: ${BIN_DIR} (tmux-copy-last-output, tmux-sys-monitor)"
  fi
fi

if [[ "$MODE" == "install" ]]; then
  missing=()
  command -v fzf >/dev/null 2>&1 || missing+=("fzf")
  if [[ "$WITH_TMUX" -eq 1 ]]; then
    command -v tmux >/dev/null 2>&1 || missing+=("tmux")
  fi
  if [[ "$SHELL_TYPE" == "bash" ]]; then
    command -v trash-put >/dev/null 2>&1 || missing+=("trash-cli(trash-put)")
    command -v column >/dev/null 2>&1 || missing+=("bsdmainutils/util-linux(column)")
    if [[ -f "${HOME}/.bash_profile" ]] && ! grep -q '\.bashrc' "${HOME}/.bash_profile"; then
      echo "note: ~/.bash_profile does not source ~/.bashrc (needed for login shells like Cursor Remote-SSH)"
    fi
  elif [[ "$OSTYPE" == darwin* ]]; then
    command -v gls >/dev/null 2>&1 || missing+=("coreutils(gls for -v sort & LS_COLORS)")
  fi
  if [[ ${#missing[@]} -gt 0 ]]; then
    echo "optional missing: ${missing[*]}"
  fi
fi
