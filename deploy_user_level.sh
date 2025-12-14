#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./deploy_user_level.sh [DEST_DIR]

Default:
  DEST_DIR=~/.claude

What it does:
  1) Backup existing DEST_DIR/CLAUDE.md and DEST_DIR/rules/ to ./backup/<timestamp>/
     (backup is stored in this repo so Claude won't load it as user rules)
  2) Copy this repo's examples/user-level/CLAUDE.md and examples/user-level/rules/* into DEST_DIR

Notes:
  - Only deploys CLAUDE.md + rules (does NOT deploy skills)
  - DEST_DIR must already exist (if not, Claude likely isn't installed)
  - Moves old CLAUDE.md and rules/ into backup (no rm)
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

src_claude_md="${repo_root}/examples/user-level/CLAUDE.md"
src_rules_dir="${repo_root}/examples/user-level/rules"

dest_dir="${1:-$HOME/.claude}"
dest_claude_md="${dest_dir}/CLAUDE.md"
dest_rules_dir="${dest_dir}/rules"

if [[ -z "${dest_dir}" || "${dest_dir}" == "/" ]]; then
  echo "ERROR: DEST_DIR must not be empty or '/'" >&2
  exit 1
fi

if [[ ! -f "${src_claude_md}" ]]; then
  echo "ERROR: missing source file: ${src_claude_md}" >&2
  exit 1
fi
if [[ ! -d "${src_rules_dir}" ]]; then
  echo "ERROR: missing source dir: ${src_rules_dir}" >&2
  exit 1
fi

if [[ ! -d "${dest_dir}" ]]; then
  echo "ERROR: DEST_DIR does not exist: ${dest_dir}" >&2
  echo "Hint: if you haven't installed Claude Code yet, create it by running Claude once (it will create ~/.claude)." >&2
  exit 1
fi

need_backup=0
if [[ -e "${dest_claude_md}" || -e "${dest_rules_dir}" ]]; then
  need_backup=1
fi

backup_dir=""
if [[ "${need_backup}" -eq 1 ]]; then
  timestamp="$(date +"%Y%m%d-%H%M%S")-$$"
  backup_dir="${repo_root}/backup/${timestamp}"
  mkdir -p "${backup_dir}"

  if [[ -e "${dest_claude_md}" ]]; then
    mv "${dest_claude_md}" "${backup_dir}/CLAUDE.md"
  fi
  if [[ -e "${dest_rules_dir}" ]]; then
    mv "${dest_rules_dir}" "${backup_dir}/rules"
  fi
fi

cp -p "${src_claude_md}" "${dest_claude_md}"

mkdir -p "${dest_rules_dir}"
cp -Rp "${src_rules_dir}/." "${dest_rules_dir}/"

echo "Done."
if [[ -n "${backup_dir}" ]]; then
  echo "Backup created at: ${backup_dir}"
else
  echo "No existing config found; skipped backup."
fi
echo "Deployed to: ${dest_dir}"
