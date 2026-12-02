#!/bin/sh
# skills/ is the source; the Claude Code plugin ships an identical copy in plugins/mizbancloud/skills/.
# Run after editing a skill:   sh scripts/sync-skills.sh        Check only (CI):   sh scripts/sync-skills.sh --check
set -e
cd "$(dirname "$0")/.."
if [ "$1" = "--check" ]; then
  diff -r skills plugins/mizbancloud/skills >/dev/null || { echo "plugins/mizbancloud/skills is out of date: run sh scripts/sync-skills.sh"; exit 1; }
  echo "skills in sync"; exit 0
fi
rm -rf plugins/mizbancloud/skills && cp -r skills plugins/mizbancloud/skills && echo "copied skills/ to plugins/mizbancloud/skills/"
