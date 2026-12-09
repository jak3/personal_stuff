# add in zsh-completions (external plugin, not managed by this repo)
[ -d "${STUFF:h}/repos/zsh-completions/src" ] && fpath=(${STUFF:h}/repos/zsh-completions/src $fpath)

zmodload -i zsh/complist

autoload -Uz compinit
if [[ $EUID -eq 0 ]]; then
  # root: silently skip completion files/dirs that are not owned by root or
  # are group/world-writable, instead of the "insecure files" prompt.
  # (Skipping compinit altogether isn't enough: other scripts, e.g. gcloud's
  # completion.zsh.inc, then run a plain compinit themselves.)
  # Run `compaudit` to list what gets skipped.
  compinit -i
else
  compinit
fi
# bash-style completions need compinit to have run first
autoload -Uz bashcompinit && bashcompinit
# pipx completion via argcomplete (`pip install --user pipx`). Quiet and
# skipped if argcomplete is broken, e.g. right after a Python upgrade.
if [[ $EUID -ne 0 ]] && (( $+commands[register-python-argcomplete] && $+commands[pipx] )); then
  () {
    local comp
    comp=$(register-python-argcomplete pipx 2>/dev/null) && eval "$comp"
  }
fi

# Enable completion caching, use rehash to clear
zstyle ':completion::complete:*' use-cache on
zstyle ':completion::complete:*' cache-path ~/.zsh/cache/$HOST

# Fallback to built in ls colors
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}

# Navigable completion menu (arrows/hjkl after the second TAB)
zstyle ':completion:*' menu select

# Make the list prompt friendly
zstyle ':completion:*' list-prompt '%SAt %p: Hit TAB for more, or the character to insert%s'

# Make the selection prompt friendly when there are a lot of choices
zstyle ':completion:*' select-prompt '%SScrolling active: current selection at %p%s'

# Add simple colors to kill
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#) ([0-9a-z-]#)*=01;34=0=01'

# list of completers to use
zstyle ':completion:*::::' completer _expand _complete _ignored _approximate

# insert all expansions for expand completer
# zstyle ':completion:*:expand:*' tag-order all-expansions

# match uppercase from lowercase
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# offer indexes before parameters in subscripts
zstyle ':completion:*:*:-subscript-:*' tag-order indexes parameters

# formatting and messages
zstyle ':completion:*' verbose yes
zstyle ':completion:*:descriptions' format '%B%d%b'
zstyle ':completion:*:messages' format '%d'
zstyle ':completion:*:warnings' format 'No matches for: %d'
zstyle ':completion:*:corrections' format '%B%d (errors: %e)%b'
zstyle ':completion:*' group-name ''

# ignore completion functions (until the _ignored completer)
zstyle ':completion:*:functions' ignored-patterns '_*'
zstyle ':completion:*:scp:*' tag-order files users 'hosts:-host hosts:-domain:domain hosts:-ipaddr"IP\ Address *'
zstyle ':completion:*:scp:*' group-order files all-files users hosts-domain hosts-host hosts-ipaddr
zstyle ':completion:*:ssh:*' tag-order users 'hosts:-host hosts:-domain:domain hosts:-ipaddr"IP\ Address *'
zstyle ':completion:*:ssh:*' group-order hosts-domain hosts-host users hosts-ipaddr
zstyle '*' single-ignored show
