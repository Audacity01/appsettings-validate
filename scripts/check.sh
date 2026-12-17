#!/usr/bin/env bash
# Runs `devkit config check` for the action (see action.yml) with GitHub annotations, and writes the number of
# problems to GITHUB_OUTPUT.
#
# Environment (set by action.yml from the inputs):
#   DEVKIT_EXE          the devkit executable (from scripts/install-devkit.sh)
#   DEVKIT_DOTNET_ROOT  the .NET installation that runs the devkit-cli tool; empty for the native binary
#   DEVKIT_FILES        paths or globs, separated by commas or new lines
#   DEVKIT_ENV_LAYERS   true or false
#   DEVKIT_GITIGNORE    true or false
#   DEVKIT_FAIL_ON      error or none
#
# Runs on bash 3.2 (macOS) and later, and on Git Bash on Windows.

set -euo pipefail

usage_error() {
  printf '::error title=appsettings-validate::%s\n' "$1"
  exit 2
}

lower() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]'
}

exe=${DEVKIT_EXE:?DEVKIT_EXE is not set}
env_layers=$(lower "${DEVKIT_ENV_LAYERS:-false}")
case $env_layers in
  true | false) ;;
  *) usage_error "The env-layers input must be true or false." ;;
esac
gitignore=$(lower "${DEVKIT_GITIGNORE:-true}")
case $gitignore in
  true | false) ;;
  *) usage_error "The gitignore input must be true or false." ;;
esac
fail_on=$(lower "${DEVKIT_FAIL_ON:-error}")
case $fail_on in
  error | none) ;;
  *) usage_error "The fail-on input must be error or none." ;;
esac
if [[ -n ${DEVKIT_DOTNET_ROOT:-} && -z ${DOTNET_ROOT:-} ]]; then
  export DOTNET_ROOT=$DEVKIT_DOTNET_ROOT
fi

# Patterns: split at commas and new lines, trimmed, empty ones dropped.
patterns=()
while IFS= read -r pattern; do
  pattern=${pattern#"${pattern%%[![:space:]]*}"}
  pattern=${pattern%"${pattern##*[![:space:]]}"}
  if [[ -n $pattern ]]; then
    patterns+=("$pattern")
  fi
done < <(printf '%s\n' "${DEVKIT_FILES:-}" | tr ',' '\n')
if ((${#patterns[@]} == 0)); then
  usage_error "The files input is empty: give paths or globs, such as '**/appsettings*.json'."
fi

args=(config check --format github)
if [[ $env_layers == true ]]; then
  args+=(--env-layers)
fi
if [[ $gitignore == true ]]; then
  args+=(--gitignore)
fi
args+=(-- "${patterns[@]}")

report=$(mktemp "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/devkit-check.XXXXXX")
set +e
"$exe" "${args[@]}" | tee "$report"
code=${PIPESTATUS[0]}
set -e
problems=$(grep -c '^::error ' "$report" || true)
rm -f "$report"
if [[ -n ${GITHUB_OUTPUT:-} ]]; then
  echo "problems=$problems" >>"$GITHUB_OUTPUT"
fi

case $code in
  0) ;;
  1)
    if [[ $fail_on == none ]]; then
      echo "fail-on is none: the step passes, and the annotations above report the problems."
      exit 0
    fi
    exit 1
    ;;
  2) usage_error "devkit config check stopped with a usage error (exit code 2); the log has the reason." ;;
  3)
    printf '::error title=appsettings-validate::%s\n' "devkit config check stopped (exit code 3): a path or glob matches no file, or a file cannot be read; the log has the details."
    exit 3
    ;;
  *) exit "$code" ;;
esac
