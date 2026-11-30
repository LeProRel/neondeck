# NeonDeck OS - réglages du terminal (chargé par ~/.bashrc)
case $- in *i*) ;; *) return ;; esac
export NEONDECK=/opt/neondeck
export EDITOR=micro VISUAL=micro

__nd_prompt() {
  local e=$?
  local c='\[\e[96m\]' m='\[\e[95m\]' r='\[\e[0m\]' x='\[\e[91m\]'
  local mark="${m}»"
  [ $e -ne 0 ] && mark="${x}[$e]»"
  PS1="${c}┌─[${m}\u${c}@${m}\h${c}]─[${r}\w${c}]\n${c}└─${mark}${r} "
}
PROMPT_COMMAND=__nd_prompt

alias ls='ls --color=auto'
alias ll='ls -lah --color=auto'
alias la='ls -A --color=auto'
alias ..='cd ..'
alias grep='grep --color=auto'
alias cls='clear'
command -v batcat >/dev/null && alias bat='batcat'
command -v fdfind >/dev/null && alias fd='fdfind'
alias aide='deck aide'

# Sur l'écran du cyberdeck (tty1) : on ouvre tmux, et « deck gui » lance le bureau.
if [ -z "${TMUX:-}" ] && [ "$(tty)" = /dev/tty1 ] && command -v tmux >/dev/null && [ ! -e "$HOME/.neondeck-sans-tmux" ]; then
  __nd_flag="${XDG_RUNTIME_DIR:-/tmp}/neondeck-gui"
  while true; do
    tmux new-session -A -s deck
    if [ -e "$__nd_flag" ]; then
      rm -f "$__nd_flag"
      startx
      continue
    fi
    break
  done
  printf '\nTu es sorti de tmux. Tape « exit » pour te déconnecter, ou « tmux » pour revenir.\n'
fi

if [ -z "${NEONDECK_BANNER:-}" ]; then
  export NEONDECK_BANNER=1
  [ -n "${TMUX:-}" ] && tmux set-environment NEONDECK_BANNER 1 2>/dev/null
  command -v deck-banner >/dev/null && deck-banner
fi
