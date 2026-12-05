# fzf (git checkout in ~/repos/fzf of the repo's owner, see README).
[[ -d ${STUFF:h}/repos/fzf/bin && :$PATH: != *:${STUFF:h}/repos/fzf/bin:* ]] && path+=(${STUFF:h}/repos/fzf/bin)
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

# vi normal mode: / searches history with fzf, starting from the current line
bindkey -M vicmd '/' fzf-history-widget
