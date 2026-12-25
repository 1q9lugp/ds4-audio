#!/bin/sh
set -eu
cd "$(dirname "$0")"
bin="$HOME/.local/bin/ds4-audio"
unit="$HOME/.config/systemd/user/ds4-audio.service"
case "${1:-install}" in
upgrade)
  ./ds4-audio offline
  install -Dm755 ds4-audio "$bin"
  install -Dm644 ds4-audio.service "$unit"
  echo "Upgraded. Run systemctl --user daemon-reload, then restart ds4-audio if it is enabled"
  ;;
install)
  for file in "$bin" "$unit"; do
    if [ -e "$file" ] || [ -L "$file" ]; then
      echo "Already exists: $file. Use ./install.sh upgrade to replace it." >&2; exit 1
    fi
  done
  ./ds4-audio offline
  install -Dm755 ds4-audio "$bin"
  install -Dm644 ds4-audio.service "$unit"
  echo "Installed. Start with $bin sink"
  ;;
remove)
  for file in "$bin" "$unit"; do
    if [ -f "$file" ]; then
      if cmp -s "$(basename "$file")" "$file"; then
        rm -- "$file"
      else
        echo "Preserved modified file $file"
      fi
    fi
  done
  ;;
*) echo "Usage: ./install.sh [install|upgrade|remove]"; exit 2 ;;
esac
