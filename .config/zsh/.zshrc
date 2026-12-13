HISTFILE="$XDG_CACHE_HOME/zsh/history"
HISTSIZE=1000
SAVEHIST=1000
mkdir -p "$XDG_CACHE_HOME/zsh"

setopt appendhistory
setopt incappendhistory
setopt sharehistory
setopt histignorealldups
setopt extended_history

alias dtf='git --git-dir=$HOME/.config/dots.git --work-tree=$HOME'
alias dtflg='lazygit --git-dir=$HOME/.config/dots.git --work-tree=$HOME'
compdef dtf=git

setopt autocd

# Completion
zmodload zsh/complist
autoload -U colors && colors
autoload -U compinit && compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"
_comp_options+=(globdots)

# fzf Ctrl-T: fd respects .gitignore, searches from the current directory,
# and keeps .env files out of the list
export FZF_CTRL_T_COMMAND='fd --type f --type d --hidden --follow --exclude .git --exclude .env --exclude ".env.*" --strip-cwd-prefix'
export FZF_CTRL_T_OPTS='--scheme=path'


# fzf-tab (must load after compinit)
source "$XDG_DATA_HOME/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh"
zstyle ':fzf-tab:*' query-string prefix input first

# vi mode
bindkey -v

function zle-keymap-select {
  if [[ ${KEYMAP} == vicmd ]] ||
     [[ $1 = 'block' ]]; then
    echo -ne '\e[2 q'
  elif [[ ${KEYMAP} == main ]] ||
       [[ ${KEYMAP} == viins ]] ||
       [[ ${KEYMAP} = '' ]] ||
       [[ $1 = 'beam' ]]; then
    echo -ne '\e[6 q'
  fi
}
zle -N zle-keymap-select
zle-line-init() {
    zle -K viins # initiate `vi insert` as keymap (can be removed if `bindkey -V` has been set elsewhere)
    echo -ne "\e[6 q"
}
zle -N zle-line-init
echo -ne '\e[6 q' # Use beam shape cursor on startup.
preexec() { echo -ne '\e[6 q' ;} # Use beam shape cursor for each new prompt.


ZVM_SYSTEM_CLIPBOARD_ENABLED=true
source "$XDG_DATA_HOME/zsh/plugins/zsh-vi-mode/zsh-vi-mode.zsh"

zvm_after_init() {
  source <(fzf --zsh)
}

# dfzf: unique Kitty titles for window previews and scrollback matching.
if [[ -n ${KITTY_WINDOW_ID-} ]]; then
  autoload -Uz add-zsh-hook
  _dfzf_kitty_title() {
    local label="$1 /kitty-${KITTY_WINDOW_ID}-$$"
    label=${label//$'\e'/}
    label=${label//$'\a'/}
    label=${label//$'\n'/ }
    print -rn -- $'\e]2;'"$label"$'\a'
    print -rn -- $'\e]1;'"$label"$'\a'
  }
  _dfzf_kitty_precmd() { _dfzf_kitty_title "${PWD/#$HOME/~}"; }
  _dfzf_kitty_preexec() { _dfzf_kitty_title "$1"; }
  add-zsh-hook precmd _dfzf_kitty_precmd
  add-zsh-hook preexec _dfzf_kitty_preexec
fi
