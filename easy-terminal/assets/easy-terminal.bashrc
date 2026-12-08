# Interactive guard for standalone sourcing
case $- in
  *i*) ;;
  *) return ;;
esac

# History & window size
HISTCONTROL=ignoreboth
shopt -s histappend
HISTSIZE=1000
HISTFILESIZE=2000
shopt -s checkwinsize

# Prompt: [user@host /full/pwd] ❯
PS1='\[\e[1;32m\][\u@\h\[\e[0m\] \[\e[1;33m\]$(pwd)\[\e[1;32m\]]\[\e[0m\] \[\e[1;36m\]❯\[\e[0m\] '
case "${TERM:-}" in
  xterm*|rxvt*) PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1" ;;
esac

# Colors (executable bright green 83, *.out cyan 73, *.err yellow 33)
if command -v dircolors >/dev/null 2>&1; then
  test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
  alias ls='ls --color=auto'
  export LS_COLORS="${LS_COLORS:+${LS_COLORS%:}:}ex=01;38;5;83:*.out=38;5;73:*.err=00;33:"
  alias grep='grep --color=auto'
  alias fgrep='fgrep --color=auto'
  alias egrep='egrep --color=auto'
fi

# Safety & listing aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias mv='mv -i'
alias cp='cp -i'
command -v trash-put >/dev/null 2>&1 && alias rm='trash-put'
alias k='ls -lvhF'
alias kk='ls -lAhF'
alias lt='ls -lhtF'
alias lr='ll -rF'
alias lrt='ll -rtF'
alias tarx='tar -zxvf'
alias wl='wc -l'
alias cx='chmod +x'
alias les='less -S'
alias EditBashrc='vi ~/.bashrc'
alias SourceBashrc='. ~/.bashrc'

lest() { column -t -s $'\t' "$@" | less -S; }
ck() { cd "$@" && ls -lhvF; }
ck.() { cd .. && ls -lhvF; }

# User bin & WSL /mnt/<drive>/* PATH cleanup (avoids slow Tab completion)
case ":${PATH}:" in
  *:"$HOME/.local/bin":*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

if [[ ":${PATH}:" == *:/mnt/[a-zA-Z]/* ]]; then
  _clean_path=""
  IFS=: read -ra _path_parts <<< "$PATH"
  for _p in "${_path_parts[@]}"; do
    [[ "$_p" == /mnt/[a-zA-Z]/* ]] && continue
    _clean_path="${_clean_path:+${_clean_path}:}${_p}"
  done
  export PATH="$_clean_path"
  unset _clean_path _path_parts _p
fi

# fzf + file/fzf completion for op/rp/Up (overrides 1Password op completion)
if command -v fzf >/dev/null 2>&1 && fzf --bash >/dev/null 2>&1; then
  eval "$(fzf --bash)"
  declare -F _minimal >/dev/null 2>&1 && complete -o bashdefault -o default -F _minimal op rp Up
  declare -F _fzf_setup_completion >/dev/null 2>&1 && _fzf_setup_completion path op rp Up
elif declare -F _minimal >/dev/null 2>&1; then
  complete -o bashdefault -o default -F _minimal op rp Up
fi
