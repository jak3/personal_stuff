bindkey -v

# Make ESC switch to normal mode immediately (default waits 0.4s)
KEYTIMEOUT=1

# history-substring-search: Up/Down in insert mode, k/j in normal mode.
# Bind both the raw sequences and the terminfo ones (application mode).
if (( $+widgets[history-substring-search-up] )); then
  local key
  for key in '^[[A' '^[OA' "${terminfo[kcuu1]}"; do
    [[ -n $key ]] && bindkey "$key" history-substring-search-up
  done
  for key in '^[[B' '^[OB' "${terminfo[kcud1]}"; do
    [[ -n $key ]] && bindkey "$key" history-substring-search-down
  done
  bindkey -M vicmd 'k' history-substring-search-up
  bindkey -M vicmd 'j' history-substring-search-down
fi
