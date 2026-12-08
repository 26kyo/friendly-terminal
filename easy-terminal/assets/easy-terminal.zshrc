# Interactive guard for standalone sourcing
[[ -o interactive ]] || return

# History
HISTSIZE=2000
SAVEHIST=2000
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE APPEND_HISTORY

# Prompt: [user@host /full/pwd] ❯ (hooked via add-zsh-hook so Cursor/IDE shell integration stays intact)
PS1='%B%F{green}[%n@%m%f %F{yellow}%d%F{green}]%f%b %B%F{cyan}❯%f%b '
case "${TERM:-}" in
  xterm*|rxvt*|screen*|tmux*)
    autoload -Uz add-zsh-hook
    _easy_terminal_title() { print -Pn "\e]0;%n@%m: %~\a"; }
    add-zsh-hook precmd _easy_terminal_title
    ;;
esac

# Colors: prefer GNU gls (brew install coreutils) for LS_COLORS + -v natural sort; fallback to BSD ls -G
if command -v gls >/dev/null 2>&1; then
  if command -v gdircolors >/dev/null 2>&1; then
    [[ -r ~/.dircolors ]] && eval "$(gdircolors -b ~/.dircolors)" || eval "$(gdircolors -b)"
  fi
  export LS_COLORS="${LS_COLORS:+${LS_COLORS%:}:}ex=01;38;5;83:*.out=38;5;73:*.err=00;33:"
  alias ls='gls --color=auto'
  alias k='gls --color=auto -lvhF'
  alias kk='gls --color=auto -lAhF'
  alias lt='gls --color=auto -lhtF'
  alias ll='gls --color=auto -alF'
  alias la='gls --color=auto -A'
  alias l='gls --color=auto -CF'
  ck() { cd "$@" && gls --color=auto -lhvF; }
  ck.() { cd .. && gls --color=auto -lhvF; }
else
  export CLICOLOR=1
  export LSCOLORS="GxFxCxDxBxegedabagaced"
  alias ls='ls -G'
  alias k='ls -lhFG'
  alias kk='ls -lAhFG'
  alias lt='ls -lhtFG'
  alias ll='ls -alFG'
  alias la='ls -AG'
  alias l='ls -CFG'
  ck() { cd "$@" && ls -lhFG; }
  ck.() { cd .. && ls -lhFG; }
fi

alias lr='ll -rF'
alias lrt='ll -rtF'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

# Safety & quick tools
alias mv='mv -i'
alias cp='cp -i'
command -v trash-put >/dev/null 2>&1 && alias rm='trash-put'
alias tarx='tar -zxvf'
alias wl='wc -l'
alias cx='chmod +x'
alias les='less -S'
alias EditZshrc='vi ~/.zshrc'
alias SourceZshrc='. ~/.zshrc'
lest() { column -t -s $'\t' "$@" | less -S; }

# macOS parity for op / rp
if [[ "$OSTYPE" == darwin* ]]; then
  command -v op >/dev/null 2>&1 || alias op='open'
  if ! command -v rp >/dev/null 2>&1; then
    rp() {
      local p
      if command -v realpath >/dev/null 2>&1; then
        p="$(realpath -- "${1:-.}")"
      else
        p="$(python3 -c 'import os,sys; print(os.path.realpath(sys.argv[1]))' "${1:-.}")"
      fi || return 1
      command -v pbcopy >/dev/null 2>&1 && printf '%s' "$p" | pbcopy
      printf '%s\n' "$p"
    }
  fi
fi

# User bin
case ":${PATH}:" in
  *:"$HOME/.local/bin":*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
[[ -f "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"

# fzf zsh integration (fzf >= 0.48)
if command -v fzf >/dev/null 2>&1 && fzf --zsh >/dev/null 2>&1; then
  source <(fzf --zsh)
fi
