#!/bin/bash
# Installs the Cyrillic keyboard layout for the current user.
#   ./install.sh              install or update
#   ./install.sh --uninstall  remove
set -euo pipefail

NAME="Cyrillic"
SRC="$(cd "$(dirname "$0")" && pwd)/$NAME.bundle"
DIR="$HOME/Library/Keyboard Layouts"
DEST="$DIR/$NAME.bundle"

# Newer macOS keeps the layouts that are not its own in a list apart
in_input_menu() {
  local added
  added="$(defaults read com.apple.inputsources AppleEnabledThirdPartyInputSources 2>/dev/null || true
    defaults read com.apple.HIToolbox AppleEnabledInputSources 2>/dev/null || true)"
  [[ "$added" == *"\"KeyboardLayout Name\" = $NAME;"* ]]
}

if [[ "$(uname)" != "Darwin" ]]; then
  echo "This layout is for macOS only." >&2
  exit 1
fi

case "${1:-}" in
  "")
    [[ -d "$SRC" ]] || { echo "$NAME.bundle is not next to this script." >&2; exit 1; }
    mkdir -p "$DIR"
    rm -rf "$DEST"
    cp -R "$SRC" "$DEST"
    # macOS rereads the layouts when this folder's date changes
    touch "$DEST" "$DIR"
    echo "Installed: $DEST"
    if in_input_menu; then
      echo "It is in the input menu already. If its icon is old, log out and log in again."
    else
      # macOS lets only the user add a layout that is not its own
      echo "One step is left, in the Keyboard settings that open now:"
      echo "  Text Input > Input Sources > Edit... > + > Russian (or Others) > $NAME > Add"
      echo "If $NAME is not there, log out and log in again."
      open "x-apple.systempreferences:com.apple.Keyboard-Settings.extension" || true
    fi
    ;;
  --uninstall)
    [[ -d "$DEST" ]] || { echo "Not installed."; exit 0; }
    rm -rf "$DEST"
    touch "$DIR"
    echo "Removed: $DEST"
    ;;
  *)
    echo "Usage: $0 [--uninstall]" >&2
    exit 2
    ;;
esac
