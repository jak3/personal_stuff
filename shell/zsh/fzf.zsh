# fzf (installed as a git checkout in ~/repos/fzf, see README).
[[ -d ~/repos/fzf/bin && :$PATH: != *:$HOME/repos/fzf/bin:* ]] && path+=(~/repos/fzf/bin)
(( $+commands[fzf] )) || return 0

# CTRL-R: CTRL-/ toggles a preview of the full command, CTRL-Y copies it,
# F2/F3 open the selection with calibre/zathura
export FZF_CTRL_R_OPTS="
  --preview 'echo {}' --preview-window up:3:hidden:wrap
  --bind 'ctrl-/:toggle-preview'
  --bind 'ctrl-y:execute-silent(echo -n {2..} | xsel -bi)+abort'
  --bind 'f2:execute-silent(calibre {}),f3:execute-silent(zathura {})'
  --color header:italic
  --header 'Press CTRL-Y to copy command into clipboard'"

# Completion (**<TAB>) and key bindings (CTRL-T, CTRL-R, ALT-C); needs fzf >= 0.48
source <(fzf --zsh)
