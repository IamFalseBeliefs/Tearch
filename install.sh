#!/usr/bin/env bash
# Tearch installer — detects OS & package manager, optional deps, installs CLI helper.
# Written and developed by Rose Development Technology Studio

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_SCRIPT="${SCRIPT_DIR}/tearch"
INSTALL_BIN="${HOME}/.local/bin/tearch"
CONFIG_DIR="${XDG_CONFIG_HOME:-${HOME}/.config}/tearch"
DATA_DIR="${XDG_DATA_HOME:-${HOME}/.local/share}/tearch"

die() {
  printf '%s\n' "$1" >&2
  exit 1
}

have_cmd() {
  command -v "$1" &>/dev/null
}

PATH_HINT_DONE=false
warn_path() {
  $PATH_HINT_DONE && return 0
  PATH_HINT_DONE=true
  case ":${PATH:-}:" in
    *:"${HOME}/.local/bin":*) ;;
    *)
      printf '\n%sWarning:%s %s is not on your PATH.\n' "$(printf '\033[33m')" "$(printf '\033[0m')" "${HOME}/.local/bin"
      printf 'Add this to your shell rc:\n  export PATH="%s/.local/bin:$PATH"\n\n' "${HOME}"
      ;;
  esac
}

detect_os() {
  OS="unknown"
  DISTRO=""
  if [[ "$(uname -s)" == "Darwin" ]]; then
    OS="darwin"
    return 0
  fi
  if [[ -f /etc/os-release ]]; then
    # shellcheck source=/dev/null
    . /etc/os-release
    DISTRO="${ID:-}"
    case "${DISTRO}" in
      arch|manjaro|endeavouros) OS="arch" ;;
      debian|ubuntu|linuxmint|pop|zorin) OS="debian" ;;
      fedora|rhel|centos|rocky|almalinux) OS="fedora" ;;
      *) OS="linux" ;;
    esac
    return 0
  fi
  OS="linux"
}

collect_missing() {
  MISSING_PKGS=()
  MISSING_HINTS=()

  have_cmd bash || MISSING_PKGS+=("bash")
  have_cmd curl || MISSING_PKGS+=("curl")
  have_cmd jq || MISSING_PKGS+=("jq")
  have_cmd sed || true
  have_cmd awk || MISSING_PKGS+=("gawk")
  have_cmd grep || MISSING_PKGS+=("grep")
  have_cmd less || MISSING_PKGS+=("less")
  have_cmd fzf || MISSING_PKGS+=("fzf")

  if ! have_cmd lynx && ! have_cmd w3m; then
    MISSING_PKGS+=("lynx")
    MISSING_HINTS+=("Terminal HTML rendering works best with lynx or w3m installed.")
  fi

  have_cmd wget || MISSING_PKGS+=("wget")

  if [[ "${OS}" != "darwin" ]]; then
    have_cmd xdg-open || MISSING_PKGS+=("xdg-utils")
  fi

  if [[ "${OS}" == "linux" ]]; then
    if ! have_cmd wl-copy && ! have_cmd xclip && ! have_cmd xsel; then
      MISSING_HINTS+=("Clipboard: install wl-clipboard (Wayland), xclip, or xsel (X11).")
    fi
  fi

  if [[ "${OS}" == "darwin" ]]; then
    have_cmd pbcopy || MISSING_HINTS+=("Clipboard: pbcopy ships with macOS.")
  fi
}

install_deps_arch() {
  local pkgs=(curl jq wget grep sed gawk less fzf lynx w3m xdg-utils)
  if have_cmd pacman; then
    sudo pacman -S --needed --noconfirm "${pkgs[@]}" wl-clipboard xclip xsel 2>/dev/null \
      || sudo pacman -S --needed "${pkgs[@]}"
  else
    return 1
  fi
}

install_deps_debian() {
  local pkgs=(curl jq wget grep sed gawk less fzf lynx w3m xdg-utils wl-clipboard xclip xsel)
  if have_cmd apt-get; then
    sudo apt-get update -y
    sudo apt-get install -y "${pkgs[@]}"
  else
    return 1
  fi
}

install_deps_fedora() {
  local pkgs=(curl jq wget grep sed gawk less fzf lynx w3m xdg-utils wl-clipboard xclip xsel)
  if have_cmd dnf; then
    sudo dnf install -y "${pkgs[@]}"
  else
    return 1
  fi
}

install_deps_brew() {
  if ! have_cmd brew; then
    printf 'Homebrew not found. Install from https://brew.sh\n' >&2
    return 1
  fi
  brew install curl jq wget fzf lynx w3m bash gnu-sed gawk 2>/dev/null || true
  brew install less grep 2>/dev/null || true
}

prompt_install_deps() {
  [[ "${#MISSING_PKGS[@]}" -eq 0 && "${#MISSING_HINTS[@]}" -eq 0 ]] && return 0

  printf '\nTearch works best with these tools available:\n'
  printf '  curl, jq, less, fzf, wget, lynx or w3m, xdg-utils (Linux), clipboard helper.\n'

  if [[ "${#MISSING_HINTS[@]}" -gt 0 ]]; then
    local h
    for h in "${MISSING_HINTS[@]}"; do
      printf ' — %s\n' "$h"
    done
  fi

  printf '\nAttempt automatic dependency installation? [y/N]: '
  read -r ans || true
  case "${ans}" in
    y|Y|yes|YES)
      ;;
    *)
      printf 'Skipping package installation. Tearch will degrade gracefully where possible.\n'
      return 0
      ;;
  esac

  detect_os
  case "${OS}" in
    arch)
      install_deps_arch || printf 'Automatic install failed — install packages manually.\n'
      ;;
    debian)
      install_deps_debian || printf 'Automatic install failed — install packages manually.\n'
      ;;
    fedora)
      install_deps_fedora || printf 'Automatic install failed — install packages manually.\n'
      ;;
    darwin)
      install_deps_brew || printf 'Automatic install failed — install packages manually.\n'
      ;;
    *)
      printf 'Unknown distro — install curl, jq, fzf, wget, lynx/w3m, less manually.\n'
      ;;
  esac
}

install_tearch_files() {
  [[ -f "${SOURCE_SCRIPT}" ]] || die "Source script not found: ${SOURCE_SCRIPT}"

  mkdir -p "${HOME}/.local/bin"
  install -m0755 "${SOURCE_SCRIPT}" "${INSTALL_BIN}"

  mkdir -p "${CONFIG_DIR}" "${DATA_DIR}/downloads"

  local hist="${DATA_DIR}/history.tsv"
  local bm="${DATA_DIR}/bookmarks.tsv"

  [[ -f "${hist}" ]] || printf '# timestamp\tquery\turl\ttitle\n' >"${hist}"
  [[ -f "${bm}" ]] || printf '# timestamp\turl\ttitle\n' >"${bm}"

  if [[ ! -f "${CONFIG_DIR}/config" ]]; then
    cat >"${CONFIG_DIR}/config" <<CFG
# Generated by install.sh — edit freely
# Written and developed by Rose Development Technology Studio

SEARCH_PROVIDER="duckduckgo"
USER_AGENT="Mozilla/5.0 Tearch Terminal Search"
RESULTS_LIMIT=10
DOWNLOAD_DIR="${DATA_DIR}/downloads"
DEFAULT_READER="lynx"
USE_FZF=true
COLOR=true
OPEN_BROWSER_CMD="xdg-open"
CFG
    if [[ "$(uname -s)" == "Darwin" ]]; then
      sed -i.bak 's/^OPEN_BROWSER_CMD=.*/OPEN_BROWSER_CMD="open"/' "${CONFIG_DIR}/config" 2>/dev/null \
        || sed -i '' 's/^OPEN_BROWSER_CMD=.*/OPEN_BROWSER_CMD="open"/' "${CONFIG_DIR}/config" 2>/dev/null || true
      rm -f "${CONFIG_DIR}/config.bak" 2>/dev/null || true
    fi
  fi
}

verify_install() {
  warn_path
  printf '\nVerifying: %s --version\n' "${INSTALL_BIN}"
  if ! "${INSTALL_BIN}" --version; then
    die "Verification failed — could not run ${INSTALL_BIN} --version"
  fi
  printf '\n%sInstallation complete.%s Tearch is ready.\n' "$(printf '\033[32m')" "$(printf '\033[0m')"
}

main() {
  printf '%sTearch installer%s\n' "$(printf '\033[36m')" "$(printf '\033[0m')"
  detect_os
  collect_missing
  prompt_install_deps
  install_tearch_files
  verify_install
}

main "$@"
