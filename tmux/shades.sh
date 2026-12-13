#!/usr/bin/env zsh
# Only the inset backgrounds need RGB. Leave them transparent without Ghostty.
emulate -L zsh

# tmux sets TERM_PROGRAM=tmux for child processes. Check the server's original value.
ghostty=${commands[ghostty]:-/Applications/Ghostty.app/Contents/MacOS/ghostty}
bg= fg=
if [[ -x $ghostty && $(tmux show-environment -g TERM_PROGRAM 2>/dev/null) == TERM_PROGRAM=ghostty ]]; then
  while read -r key _ value; do
    [[ $value =~ '^#[[:xdigit:]]{6}$' ]] || continue
    case $key in
      background) bg=${value[2,-1]} ;;
      foreground) fg=${value[2,-1]} ;;
    esac
  done < <("$ghostty" +show-config 2>/dev/null)
fi

# Blend each channel toward the foreground, rounding to the nearest byte.
shade() {
  if [[ -z $bg || -z $fg ]]; then
    print terminal
    return
  fi
  local percent=$1 i
  local -i base ink
  printf '#'
  for i in 1 3 5; do
    base=16#${bg[i,i+1]}
    ink=16#${fg[i,i+1]}
    printf '%02x' $(( (base * (100 - percent) + ink * percent + 50) / 100 ))
  done
}

tmux set -g @module_bg "$(shade 4)" \; \
     set -g @tab_bg "$(shade 9)" \; \
     set -g @active_tab_bg "$(shade 16)"
