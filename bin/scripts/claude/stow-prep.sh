#!/usr/bin/env zsh
# Pre-stage helper for the `claude` stow package.
#
# Claude Code may create CLAUDE.md and settings.json under ~/.claude/ before
# `stow claude` runs; real files there would conflict with stow's symlinks.
# This script backs up any such pre-existing real files.
#
# Memory is deliberately NOT synced: ~/.claude/memory and
# ~/.claude/projects/*/memory stay local to each machine.
#
# Backups land in ~/.claude/.dotfiles-backup-YYYYMMDD-HHMMSS/ for manual merge.
#
# Invoked by bin/scripts/install.sh before stow_dotfiles runs. Idempotent:
# re-runs skip already-managed symlinks and absent paths.

set -euo pipefail

CLAUDE_HOME="${HOME}/.claude"
DOTFILES_CLAUDE_ROOT="${HOME}/.dotfiles/claude/.claude"
TS=$(date +%Y%m%d-%H%M%S)
BACKUP="${CLAUDE_HOME}/.dotfiles-backup-${TS}"

managed=(
    "${CLAUDE_HOME}/CLAUDE.md"
    "${CLAUDE_HOME}/settings.json"
)

# Ensure ~/.claude/ exists so stow has a target parent. Claude Code creates this
# on first run; pre-creating it here lets the dotfiles installer work even on a
# machine where Claude Code has never been launched.
mkdir -p "$CLAUDE_HOME"

backed_up=0
for p in "${managed[@]}"; do
    if [ -L "$p" ]; then
        continue
    fi
    if [ ! -e "$p" ]; then
        continue
    fi
    if [ "$backed_up" -eq 0 ]; then
        mkdir -p "$BACKUP"
    fi
    rel=$(basename "$p")
    mv "$p" "$BACKUP/$rel"
    printf '  [..] Backed up existing %s → %s/%s\n' "$p" "$BACKUP" "$rel"
    backed_up=1
done

if [ "$backed_up" -eq 1 ]; then
    printf '  [OK] claude stow-prep: pre-existing top-level conflicts moved to %s\n' "$BACKUP"
fi
if [ "$backed_up" -eq 0 ]; then
    printf '  [OK] claude stow-prep: no conflicts; stow can proceed cleanly\n'
fi
