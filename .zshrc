setopt INTERACTIVE_COMMENTS NO_BEEP NO_FLOW_CONTROL

# -------- History
HISTFILE=$HOME/.local/state/zsh_history
if [[ ! -d ${HISTFILE:h} ]]; then command mkdir -p "${HISTFILE:h}"; fi

HISTSIZE=50000 SAVEHIST=50000
setopt EXTENDED_HISTORY HIST_IGNORE_DUPS HIST_SAVE_NO_DUPS HIST_VERIFY
setopt SHARE_HISTORY HIST_IGNORE_SPACE

# -------- Completion
_zs=(/usr/share/zsh/plugins /usr/share /usr/local/share /opt/homebrew/share /home/linuxbrew/.linuxbrew/share "$HOME/.config/zsh/plugins")
fpath=(${^_zs}/zsh-completions{/src,}(N-/) $fpath)_zd=$HOME/.cache/zsh

if [[ ! -d $_zd ]]; then command mkdir -p "$_zd"; fi
autoload -Uz compinit; compinit -u -d "$_zd/zcompdump"
unset _zd

zmodload zsh/complist

setopt COMPLETE_IN_WORD ALWAYS_TO_END

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list \
       'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' \
       'r:|=*' \
       'l:|=* r:|=*'

# -------- Key bindings
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
autoload -Uz edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search
bindkey '^[[H' beginning-of-line
bindkey '^[[1~' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[4~' end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^X^E' edit-command-line
bindkey ' ' magic-space

# -------- Aliases
case $OSTYPE in
    linux*|*gnu*|cygwin*|msys*)
        alias ls='ls --color=auto'
        alias grep='grep --color=auto'
        ;;
    *)
        alias ls='ls -G'
        ;;
esac
alias ll='ls -lAh'
alias la='ls -A'
alias ..='cd ..'
alias ...='cd ../..'
alias -- -='cd -'
alias ge=emacs
alias gen='emacs -nw'
alias nv=nvim

# -------- Prompt
_ps_prompt() {
    if [[ $TERM == (xterm|rxvt|kitty|foot|alacritty|screen)* ]]; then
            print -rn -- $'\e]0;'${(V)${(%):-%~}}$'\a'
    fi
}
precmd_functions=(${precmd_functions:#_ps_prompt} _ps_prompt)

PROMPT="%(?..%U%F{red}%?%f%u )%(1j.[%j] .)%n@%M %F{green}%3~%f%# "
REPORTTIME=10 TIMEFMT='%J %E elapsed %U user'

# BEGIN opam configuration
[[ ! -r "$HOME/.opam/opam-init/init.zsh" ]] || source "$HOME/.opam/opam-init/init.zsh" > /dev/null 2> /dev/null; true
# END opam configuration

# -------- Plugins
_zp() { local f=(${^_zs}/${^argv}(N-.r)); if (( $#f )); then source "$f[1]"; fi; }
_zp zsh-autosuggestions/zsh-autosuggestions.zsh
# Syntax highlighting must be loaded last; only one of the two.
_zp {,zsh-}fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
unfunction _zp 
unset _zs
