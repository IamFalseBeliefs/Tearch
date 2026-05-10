#!/usr/bin/env bash
# Tearch uninstaller — removes launcher; optionally removes config & data.
# Written and developed by Rose Development Technology Studio

set -euo pipefail

INSTALL_BIN="${HOME}/.local/bin/tearch"
CONFIG_DIR="${XDG_CONFIG_HOME:-${HOME}/.config}/tearch"
DATA_DIR="${XDG_DATA_HOME:-${HOME}/.local/share}/tearch"

printf '%sTearch uninstall%s\n' "$(printf '\033[33m')" "$(printf '\033[0m')"

if [[ -f "${INSTALL_BIN}" ]]; then
  rm -f -- "${INSTALL_BIN}"
  printf 'Removed %s\n' "${INSTALL_BIN}"
else
  printf 'No launcher at %s (already removed?)\n' "${INSTALL_BIN}"
fi

printf '\nRemove configuration & local data?\n'
printf '  Config: %s\n' "${CONFIG_DIR}"
printf '  Data:   %s\n' "${DATA_DIR}"
printf '[y/N]: '
read -r wipe || true

case "${wipe}" in
  y|Y|yes|YES)
    rm -rf -- "${CONFIG_DIR}" "${DATA_DIR}"
    printf 'Removed config and data directories.\n'
    ;;
  *)
    printf 'Kept configuration and data.\n'
    ;;
esac

printf '\n%sUninstall finished.%s\n' "$(printf '\033[32m')" "$(printf '\033[0m')"
