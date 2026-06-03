#!/usr/bin/env bash
#
# install_skills.sh — install unserious-skills into a global skills directory.
#
# Installs one, several, or all skills from this repo's skills/ directory into
# the global skills folder for a chosen agent (Claude or Copilot).
#
set -euo pipefail

# Resolve repo root from this script's location (scripts/ -> repo root).
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SKILLS_SRC="${REPO_ROOT}/skills"

TARGET="claude"
DEST=""
INSTALL_ALL=false
FORCE=false
DRY_RUN=false
LIST_ONLY=false
SKILL_ARGS=()

usage() {
  cat <<'EOF'
Install unserious-skills into a global skills directory.

Usage: install_skills.sh [options] [skill-name ...]

Options:
  -t, --target <claude|copilot>  Target agent (default: claude)
  -a, --all                      Install all skills under skills/
  -d, --dest <dir>               Override destination directory
  -f, --force                    Overwrite existing skill directories
  -n, --dry-run                  Show what would happen without copying
  -l, --list                     List available skills and exit
  -h, --help                     Show this help and exit

Default destinations:
  claude   -> ~/.claude/skills
  copilot  -> ~/.copilot/skills

Examples:
  install_skills.sh --list
  install_skills.sh --all --target copilot
  install_skills.sh coin-flip-decider rubber-duck-debugger
  install_skills.sh -a -n            # dry-run install of everything
EOF
}

err() { printf 'error: %s\n' "$*" >&2; }

# --- Parse arguments -------------------------------------------------------
while [[ $# -gt 0 ]]; do
  case "$1" in
    -t|--target)
      [[ $# -ge 2 ]] || { err "--target requires a value"; exit 2; }
      TARGET="$2"; shift 2 ;;
    -d|--dest)
      [[ $# -ge 2 ]] || { err "--dest requires a value"; exit 2; }
      DEST="$2"; shift 2 ;;
    -a|--all)      INSTALL_ALL=true; shift ;;
    -f|--force)    FORCE=true; shift ;;
    -n|--dry-run)  DRY_RUN=true; shift ;;
    -l|--list)     LIST_ONLY=true; shift ;;
    -h|--help)     usage; exit 0 ;;
    --)            shift; while [[ $# -gt 0 ]]; do SKILL_ARGS+=("$1"); shift; done ;;
    -*)            err "unknown option: $1"; usage >&2; exit 2 ;;
    *)             SKILL_ARGS+=("$1"); shift ;;
  esac
done

[[ -d "${SKILLS_SRC}" ]] || { err "skills directory not found at ${SKILLS_SRC}"; exit 1; }

# --- Discover available skills (directories containing SKILL.md) ------------
available_skills=()
while IFS= read -r skill_md; do
  available_skills+=("$(basename "$(dirname "${skill_md}")")")
done < <(find "${SKILLS_SRC}" -mindepth 2 -maxdepth 2 -name SKILL.md | sort)

if [[ "${LIST_ONLY}" == true ]]; then
  if [[ ${#available_skills[@]} -eq 0 ]]; then
    echo "No skills found in ${SKILLS_SRC}."
  else
    echo "Available skills:"
    for s in "${available_skills[@]}"; do echo "  - ${s}"; done
  fi
  exit 0
fi

# --- Resolve destination ---------------------------------------------------
if [[ -z "${DEST}" ]]; then
  case "${TARGET}" in
    claude)  DEST="${HOME}/.claude/skills" ;;
    copilot) DEST="${HOME}/.copilot/skills" ;;
    *) err "invalid target '${TARGET}' (expected: claude or copilot)"; exit 2 ;;
  esac
fi

# --- Determine which skills to install -------------------------------------
to_install=()
if [[ "${INSTALL_ALL}" == true ]]; then
  to_install=("${available_skills[@]}")
elif [[ ${#SKILL_ARGS[@]} -gt 0 ]]; then
  for name in "${SKILL_ARGS[@]}"; do
    if [[ -f "${SKILLS_SRC}/${name}/SKILL.md" ]]; then
      to_install+=("${name}")
    else
      err "unknown skill: ${name} (try --list)"
      exit 1
    fi
  done
else
  err "nothing to install: pass skill names, --all, or --list"
  usage >&2
  exit 2
fi

if [[ ${#to_install[@]} -eq 0 ]]; then
  err "no skills available to install"
  exit 1
fi

# --- Install ---------------------------------------------------------------
printf 'Target:      %s\n' "${TARGET}"
printf 'Destination: %s\n' "${DEST}"
[[ "${DRY_RUN}" == true ]] && printf '(dry run — no changes will be made)\n'
echo

installed=0
skipped=0
for name in "${to_install[@]}"; do
  src="${SKILLS_SRC}/${name}"
  dst="${DEST}/${name}"

  if [[ -e "${dst}" && "${FORCE}" != true ]]; then
    printf 'skip   %s (already exists; use --force to overwrite)\n' "${name}"
    skipped=$((skipped + 1))
    continue
  fi

  if [[ "${DRY_RUN}" == true ]]; then
    printf 'would install %s -> %s\n' "${name}" "${dst}"
    installed=$((installed + 1))
    continue
  fi

  mkdir -p "${DEST}"
  rm -rf "${dst}"
  cp -R "${src}" "${dst}"
  printf 'install %s -> %s\n' "${name}" "${dst}"
  installed=$((installed + 1))
done

echo
if [[ "${DRY_RUN}" == true ]]; then
  printf 'Done (dry run): %d would be installed, %d skipped.\n' "${installed}" "${skipped}"
else
  printf 'Done: %d installed, %d skipped.\n' "${installed}" "${skipped}"
fi
