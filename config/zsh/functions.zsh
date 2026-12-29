ZPLUGDIR="${ZPLUGDIR:-${XDG_DATA_HOME:-$HOME/.local/share}/zsh}"
ZCACHE_DIR="${ZCACHE_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/zsh}"
ZCOMPDIR="${ZCOMPDIR:-${ZCACHE_DIR}/completions}"
typeset -gA _ZPLUG_LOADED
typeset -gA ZCOMP_GENERATOR_ARGS

_zplug() {
  local input="${1:-}"
  local repo name dest entry

  case "${input}" in
  "")
    _zplug_usage
    return 1
    ;;
  update)
    local found=0

    for plugin in "${ZPLUGDIR}"/*(N/); do
      [[ -d "${plugin}/.git" || -f "${plugin}/.git" ]] || continue
      found=1

      name="${plugin:t}"
      echo "Updating plugin: ${name} ..."

      if git -C "${plugin}" pull --quiet --ff-only --recurse-submodules; then
        echo "Plugin updated: ${name}"
      else
        local exit_code=$?
        echo "Failed to update plugin: ${name} (${exit_code})" >&2
        return "${exit_code}"
      fi
    done

    ((found)) || echo "No plugins found."
    ;;
  *)
    repo="${input}"
    name="${input:t:r}"
    dest="${ZPLUGDIR}/${name}"

    if [[ ! "${input}" =~ '^(https?|git|ssh)://' && "${input}" != *@*:* ]]; then
      repo="https://github.com/${repo}.git"
    fi

    mkdir -p "${ZPLUGDIR}" || return 1

    if [[ ! -d "${dest}" ]]; then
      echo "Downloading plugin $name ..."
      if git clone --quiet --depth 1 "${repo}" "${dest}"; then
        echo "Plugin installed: ${name}"
      else
        local exit_code=$?
        echo "Cloning failed with exit code ${exit_code}" >&2
        return "${exit_code}"
      fi
    fi

    if [[ "${name}" == "zsh-completions" && -d "${dest}/src" ]]; then
      fpath=("${dest}/src" "${fpath[@]}")
      return 0
    fi

    for entry in "${dest}/${name}.plugin.zsh" "${dest}/${name}.zsh" "${dest}/init.zsh"; do
      if [[ -f "${entry}" ]]; then
        [[ -n "${_ZPLUG_LOADED[$dest]-}" ]] && return 0
        source "$entry" || return $?
        _ZPLUG_LOADED[$dest]=1
        return 0
      fi
    done

    if [[ -d "${dest}/src" ]]; then
      fpath=("${dest}/src" "${fpath[@]}")
      return 0
    fi

    echo "Warning: Could not find plugin file in ${dest}" >&2
    return 1
    ;;
  esac
}

_zplug_usage() {
  cat <<'EOF' >&2
Usage:
  _zplug <repository>
      Install and load a plugin from GitHub or a Git repository.

  _zplug update
      Update all installed plugins.

Examples:
  _zplug zsh-users/zsh-autosuggestions
      Install a GitHub plugin.

  _zplug https://github.com/zsh-users/zsh-autosuggestions.git
      Install using a repository URL.

  _zplug update
      Update all installed plugins.
EOF
}

_zcomp() {
  local action="${1:-}"
  local cmd file status

  case "${action}" in
  "")
    _zcomp_usage
    return 1
    ;;
  update)
    if (($# > 2)); then
      _zcomp_usage
      return 2
    fi

    if (($# == 2)); then
      _zcomp_generate "$2"
      return $?
    fi

    status=0
    for file in "${ZCOMPDIR}"/_*(N); do
      [[ -f "${file}" ]] || continue

      cmd="${file:t}"
      cmd="${cmd#_}"
      _zcomp_generate "${cmd}" || status=1
    done

    return "${status}"
    ;;
  *)
    if (($# > 1)); then
      _zcomp_usage
      return 2
    fi

    cmd="${action}"
    file="${ZCOMPDIR}/_${cmd}"

    if [[ -f "${file}" || -f "${ZDOTDIR}/tabtab/_${cmd}" ]]; then
      return 0
    fi

    _zcomp_generate "${cmd}"
    ;;
  esac
}

_zcomp_usage() {
  cat <<"EOF" >&2
Usage:
_zcomp <command>
    Initialize completion for a command.

_zcomp update [command]
    Update all initialized completions, or only the specified command.

Examples:
_zcomp docker
    Generate Docker completion.

_zcomp update
    Regenerate all existing completions.

_zcomp update docker
    Regenerate Docker completion.
EOF
}

_zcomp_generate() {
  local cmd="$1"
  local output="${ZCOMPDIR}/_${cmd}"
  local tmp
  local -a args

  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Command not found: ${cmd}" >&2
    return 127
  fi

  if [[ -n "${ZCOMP_GENERATOR_ARGS[$cmd]-}" ]]; then
    args=("${(@z)ZCOMP_GENERATOR_ARGS[$cmd]}")
  else
    args=(completion zsh)
  fi

  mkdir -p "${ZCOMPDIR}" || return 1
  tmp="$(mktemp "${output}.tmp.XXXXXX")" || return 1

  if "$cmd" "${args[@]}" >"$tmp" 2>/dev/null && [[ -s "$tmp" ]] && mv -f "$tmp" "$output"; then
    return 0
  fi

  rm -f "$tmp"
  echo "Failed to generate completion for ${cmd}." >&2
  return 1
}
