# Git-aware prompt built only on zsh built-ins (vcs_info): no external
# plugins, no python/haskell helpers, safe for ./install-server too.
# Requires `setopt PROMPT_SUBST` (set in setopt.zsh).

autoload -Uz vcs_info add-zsh-hook
add-zsh-hook precmd vcs_info

zstyle ':vcs_info:*' enable git
# Working-tree state is computed by the hook below (one `git status`),
# not by vcs_info's check-for-changes, which can't count.
zstyle ':vcs_info:git:*' check-for-changes false
# (branch↑1↓2|✖1●2✚3…4)  — %m: ahead/behind, %u: file counters (hook)
zstyle ':vcs_info:git:*' formats       '(%F{magenta}%b%f%m|%u)'
zstyle ':vcs_info:git:*' actionformats '(%F{magenta}%b%f%m|%F{yellow}%a%f|%u)'
zstyle ':vcs_info:git*+set-message:*' hooks git-extra

# ↑ahead ↓behind upstream, ✖ conflicts, ● staged, ✚ changed, … untracked,
# ✔ when clean. A file staged and then modified again counts as ● and ✚.
+vi-git-extra() {
  local line xy
  local -i ahead=0 behind=0 conflicts=0 staged=0 changed=0 untracked=0
  for line in ${(f)"$(git status --porcelain=v2 --branch 2>/dev/null)"}; do
    case $line in
      '# branch.ab '*)
        local -a ab=(${=line#\# branch.ab })
        ahead=${ab[1]#+} behind=${ab[2]#-} ;;
      [12]' '*)
        xy=${line[3,4]}
        [[ ${xy[1]} != . ]] && (( staged++ ))
        [[ ${xy[2]} != . ]] && (( changed++ )) ;;
      'u '*) (( conflicts++ )) ;;
      '? '*) (( untracked++ )) ;;
    esac
  done

  local misc='' state=''
  (( ahead ))     && misc+="↑$ahead"
  (( behind ))    && misc+="↓$behind"
  (( conflicts )) && state+="%B%F{red}✖$conflicts%f%b"
  (( staged ))    && state+="%F{red}●$staged%f"
  (( changed ))   && state+="%F{blue}✚$changed%f"
  (( untracked )) && state+="%F{cyan}…$untracked%f"
  [[ -z $state ]] && state='%B%F{green}✔%f%b'
  hook_com[misc]=$misc
  hook_com[unstaged]=$state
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
