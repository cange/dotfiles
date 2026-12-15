#!/bin/zsh

# --- config ---
# Resolve the root directory
local dotfiles="$(cd "$(dirname "${(%):-%N}")/.." && pwd)"
local errors=()
local logs=()
# Global state
local is_verbose=0
local is_uninstall=0
declare -A tool_colors

# --- helpers ---
source "${dotfiles}/zsh/helpers.zsh"

# Generate a unique color for each tool name
function define_tool_color() {
  local name=$1
  if [[ -z ${tool_colors[$name]} ]]; then
    local colors=("blue" "cyan" "green" "yellow" "magenta" "red")
    local color_index=$((${#tool_colors[@]} % ${#colors[@]} + 1))
    tool_colors[$name]=${colors[$color_index]}
  fi
}

# realpath polyfill for macos M1+
function realpath_polyfill() {
  local path="$1"
  local dir base
  if [[ "$path" == */* ]]; then
    dir="${path%/*}"
    base="${path##*/}"
    cd -P "$dir" >/dev/null 2>&1 || return
    path="$PWD/$base"
  fi
  echo "$path"
}
# helpers ---

# --- homebrew/brewfile ---
function execute_brewfile() {
  local brewfile="$1"

  if [[ $is_uninstall -eq 1 ]]; then
    _info "Uninstall packages of $(_chalk "cyan" "$brewfile")"
  else
    _info "Install packages for $(_chalk "cyan" "$brewfile")"
  fi

  if [[ ! -f "$brewfile" ]]; then
    _warn "Brewfile not found at the specified path: $brewfile"
    echo ""
    return 1
  fi

  local opts=()
  if [[ $is_verbose -eq 1 ]]; then
    opts=(--verbose)
  else
    opts=(--quiet)
  fi

  if [[ $is_uninstall -eq 1 ]]; then
    while IFS= read line; do
      if [[ "$line" =~ ^(brew|cask|tap)\ * ]]; then
        local package brew_cmd
        local cmd="uninstall"

        if [[ "$line" == cask\ * ]]; then
          opts+=(--cask)
        elif [[ "$line" == tap\ * ]]; then
          cmd="untap"
        fi

        package=$(echo "$line" | cut -d ' ' -f 2 | cut -d "," -f 1)

        _log "Executing: brew ${cmd} ${opts[*]} ${package}"
        brew "${cmd}" "${opts[@]}" "${package}"
      fi
    done <"$brewfile" # <-- Direct file read to prevent subshell issues
  else
    local brew_cmd="brew bundle ${opts[@]} --file=$brewfile"
    _log "$brew_cmd"
    brew bundle ${opts[@]} --file="$brewfile"
  fi
  echo ""
}

function find_brewfiles() {
  if ! command -v brew >/dev/null 2>&1; then
    _warn "Homebrew is not installed. Check out https://docs.brew.sh/Installation"
    return 1
  fi

  find -H "$dotfiles" -maxdepth 2 -name 'Brewfile' | while read brewfile; do
    execute_brewfile "$brewfile"
  done
}

# --- Symlinks ---
function execute_symlink() {
  local src="$1"
  local dest="$2"
  local tool_name="$3"
  local dest_dir=$(dirname "$dest")
  define_tool_color "$tool_name"
  local color=${tool_colors[$tool_name]}

  if [[ $is_uninstall -eq 1 ]]; then
    if [[ -e "$dest" ]]; then
      command rm "$dest"
      logs+=("remove $(_chalk "$color" "$tool_name") symlink $(_chalk "cyan" "$dest") ✂︎-> ")
    else
      errors+=("$(_chalk "bold" "unlink:") No such file or directory $(_chalk "cyan" "$dest")")
    fi
  else
    if [[ ! -d "$dest_dir" ]]; then
      command mkdir -p "$dest_dir"
    fi
    command ln -nsf "$src" "$dest"
    logs+=("create $(_chalk "$color" "$tool_name") symlink $(_chalk "cyan" "$dest") -> $(_chalk "cyan" "$src")")
  fi
}

function find_symlinks() {
  find -H "$dotfiles" -maxdepth 2 -name 'links.prop' | while read file; do
    local tool_name=$(basename $(dirname "$file"))
    cat "$file" | while read line; do
      local src=$(eval echo "$line" | cut -d '=' -f 1)
      local dest=$(eval echo "$line" | cut -d '=' -f 2)
      execute_symlink "$(realpath_polyfill "$src")" "$dest" "$tool_name"
    done
  done
}

# --- voices (Piper TTS for the opencode-voice plugin) ---
local voice_project="${HOME}/workspace/projects/opencode-voice"

function execute_voices() {
  local script="install.sh"
  [[ $is_uninstall -eq 1 ]] && script="uninstall.sh"

  if [[ ! -x "${voice_project}/scripts/${script}" ]]; then
    _warn "opencode-voice not found at $(_chalk "cyan" "$voice_project"), skipping voices"
    echo ""
    return 0
  fi

  if [[ $is_uninstall -eq 1 ]]; then
    _info "Remove Piper TTS and voices"
  else
    _info "Install Piper TTS and voices"
  fi
  "${voice_project}/scripts/${script}" || errors+=("$(_chalk "bold" "voices:") ${voice_project}/scripts/${script} failed")
  echo ""
}

function log_summary() {
  _info "A total of $(_chalk "bold" "${#logs[@]}") symlinks have been updated."
  if [[ $is_verbose -eq 1 ]]; then
    for msg in "${logs[@]}"; do
      _log "$msg"
    done
  fi
  logs=() # reset
  _success "Successfully completed."
}

function error_summary() {
  _info "Errors occurred during installation:"
  for msg in "${errors[@]}"; do
    _log "$msg"
  done
  echo ""
  _error "Completed with $(_chalk "bold" "${#errors[@]}") errors!" >&2
  errors=() # reset
  exit 1
}

# --- main ---
#
function summary_report() {
  if [[ ${#errors[@]} -gt 0 ]]; then
    error_summary
  elif [[ ${#logs[@]} -gt 0 ]]; then
    log_summary
  fi
}

function perform_install() {
  local all_selected=1
  local brew_selected=0
  local link_selected=0
  local voices_selected=0

  while (($# > 0)); do
    case "$1" in
    brew)
      brew_selected=1
      all_selected=0
      shift
      ;;
    link)
      link_selected=1
      all_selected=0
      shift
      ;;
    voices)
      voices_selected=1
      all_selected=0
      shift
      ;;
    --verbose|-v)
      is_verbose=1
      shift
      ;;
    *)
      all_selected=0
      _warn "Unknown option: $(_chalk "yellow" $1)"
      echo ""
      help
      exit 1
      ;;
    esac
  done

  local run_voices=0
  [[ $voices_selected -eq 1 ]] || [[ $all_selected -eq 1 ]] && run_voices=1

  # Piper is removed with uv, so voices must be uninstalled before Homebrew removes uv.
  [[ $is_uninstall -eq 1 ]] && [[ $run_voices -eq 1 ]] && execute_voices
  [[ $brew_selected -eq 1 ]] || [[ $all_selected -eq 1 ]] && find_brewfiles
  [[ $link_selected -eq 1 ]] || [[ $all_selected -eq 1 ]] && find_symlinks
  [[ $is_uninstall -eq 0 ]] && [[ $run_voices -eq 1 ]] && execute_voices
  summary_report
}

function help() {
  echo "$(_chalk "bold" "Usage:") <command> [options]"
  echo "Handles the setup of the dotfile configuration."
  echo ""
  echo "$(_chalk "bold" "Commands:")"
  if [[ $is_uninstall -eq 1 ]]; then
    echo "  brew            Uninstall packages via Homebrew"
    echo "  link            Remove file symlinks"
    echo "  voices          Remove Piper TTS and voice models (opencode-voice)"
  else
    echo "  brew            Install package dependencies via Homebrew"
    echo "  link            Create file symlinks"
    echo "  voices          Install Piper TTS and voice models (opencode-voice)"
  fi
  echo ""
  echo "$(_chalk "bold" "Options:")"
  echo "  -v, --verbose   Enable verbose output"
  echo "  -h, --help      Print help"
}
