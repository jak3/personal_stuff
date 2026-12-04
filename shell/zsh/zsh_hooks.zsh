# Terminal / tmux / screen window title:
#   at the prompt -> current directory (~-abbreviated)
#   while running -> the command line
autoload -Uz add-zsh-hook

_title_set() {
  case $TERM in
    screen*|tmux*)
      print -rn -- $'\ek'"$1"$'\e\\'   # screen/tmux window name
      print -rn -- $'\e]0;'"$1"$'\a' ;;
    xterm*|rxvt*|alacritty|foot*|kitty*|st*|wezterm)
      print -rn -- $'\e]0;'"$1"$'\a' ;;
  esac
}
_title_precmd()  { _title_set "${(%):-%~}" }
_title_preexec() { _title_set "${1[1,60]}" }

add-zsh-hook precmd  _title_precmd
add-zsh-hook preexec _title_preexec
