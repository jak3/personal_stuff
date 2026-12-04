# Git-aware prompt built only on zsh built-ins (vcs_info): no external
# plugins, no python/haskell helpers, safe for ./install-server too.
# Requires `setopt PROMPT_SUBST` (set in setopt.zsh).

autoload -Uz vcs_info add-zsh-hook
add-zsh-hook precmd vcs_info

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' stagedstr   '%F{red}●%f'
zstyle ':vcs_info:git:*' unstagedstr '%F{blue}✚%f'
# (branch↑1↓2|●✚…)  — %m is filled by the hook below
zstyle ':vcs_info:git:*' formats       '(%F{magenta}%b%f%m|%c%u)'
zstyle ':vcs_info:git:*' actionformats '(%F{magenta}%b%f%m|%F{yellow}%a%f|%c%u)'
zstyle ':vcs_info:git*+set-message:*' hooks git-extra

# Adds ahead/behind upstream counts, untracked marker and a "clean" check.
+vi-git-extra() {
  local ahead behind
  local -a counts
  counts=($(git rev-list --left-right --count HEAD...@{upstream} 2>/dev/null))
  ahead=${counts[1]:-0} behind=${counts[2]:-0}
  local misc=''
  (( ahead ))  && misc+="↑$ahead"
  (( behind )) && misc+="↓$behind"
  hook_com[misc]=$misc

  if [[ -n $(git ls-files --others --exclude-standard --directory --no-empty-directory 2>/dev/null | head -n1) ]]; then
    hook_com[unstaged]+='%F{cyan}…%f'
  fi
  if [[ -z ${hook_com[staged]}${hook_com[unstaged]} ]]; then
    hook_com[unstaged]='%B%F{green}✔%f%b'
  fi
}

# Show all 256 colors with their number.
function spectrum_ls() {
  local code
  for code in {000..255}; do
    print -P -- "%F{$code}$code: Test%f"
  done
}

# Same, as background colors.
function spectrum_bls() {
  local code
  for code in {000..255}; do
    print -P -- "%K{$code}$code: Test%k"
  done
}

PROMPT='
${vcs_info_msg_0_:+$vcs_info_msg_0_ }%F{220}%~%f
 '
RPROMPT='%F{172}[%(?.%F{220}.%F{124})%?%F{172}]%f %F{226}%n%f'
