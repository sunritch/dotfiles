# ~/.bashrc: executed by bash(1) for non-login shells.

# If not running interactively, don't do anything
case $- in
    *i*) ;;
    *) return ;;
esac

HISTSIZE=50000 HISTFILESIZE=50000
shopt -s histappend histverify checkwinsize cdspell
shopt -s globstar dirspell checkjobs 2>/dev/null
bind 'set completion-ignore-case on'
bind 'set show-all-if-ambiguous on'
bind '"\e[A": history-search-backward'
bind '"\e[B": history-search-forward'
bind '"\eOA": history-search-backward'
bind '"\eOB": history-search-forward'
HISTCONTROL=ignoreboth HISTTIMEFORMAT='%F %T '
# make less more friendly for non-text input files (exports what lesspipe prints, without running it)
if [ -x /usr/bin/lesspipe ]; then
    export LESSOPEN='| /usr/bin/lesspipe %s' LESSCLOSE='/usr/bin/lesspipe %s %s'
fi

# set variable identifying the chroot (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

PROMPT_DIRTRIM=3
PS1='${debian_chroot:+($debian_chroot)}\u@\H \w\$ '
# if this is an xterm set the title to user@host:dir
case $TERM in
    xterm*|rxvt*) PS1='\[\e]0;${debian_chroot:+($debian_chroot)}\u@\H: \w\a\]'$PS1 ;;
esac

# enable color support of ls and grep, and set LS_COLORS (also read by other tools)
case $OSTYPE in
    linux*|*gnu*|cygwin*|msys*)
        if [ -r ~/.dircolors ] && command -v dircolors >/dev/null 2>&1; then
            eval "$(dircolors -b ~/.dircolors)"
        fi
        alias ls='ls --color=auto' grep='grep --color=auto'
        #alias fgrep='grep -F --color=auto' egrep='grep -E --color=auto'
        ;;
    *)
        alias ls='ls -G'
        ;;
esac

alias ll='ls -alF' la='ls -A' l='ls -CF'
alias ge=emacs
alias gen='emacs -nw'
alias nv=nvim
if [ -f ~/.bash_aliases ]; then . ~/.bash_aliases; fi

# programmable completion (skipped if /etc/bash.bashrc already loaded it)
if [ -z "${BASH_COMPLETION_VERSINFO-}" ] && ! shopt -oq posix; then
    for _f in /usr/share/bash-completion/bash_completion /etc/bash_completion \
              /opt/homebrew/etc/profile.d/bash_completion.sh /usr/local/etc/profile.d/bash_completion.sh \
              /home/linuxbrew/.linuxbrew/etc/profile.d/bash_completion.sh \
              /usr/local/share/bash-completion/bash_completion /usr/pkg/share/bash-completion/bash_completion; do        
              if [ -f "$_f" ]; then . "$_f"; break; fi
    done
    unset _f
fi

# WSLg GPU acceleration (WSL only; these break GPU drivers on native Linux)
if [[ -n ${WSL_DISTRO_NAME-} || $(</proc/sys/kernel/osrelease) == *[Mm]icrosoft* ]] 2>/dev/null; then
    export GALLIUM_DRIVER=d3d12 LIBVA_DRIVER_NAME=d3d12
fi

# BEGIN opam configuration
test -r "$HOME/.opam/opam-init/init.sh" && . "$HOME/.opam/opam-init/init.sh" > /dev/null 2> /dev/null || true
# END opam configuration
