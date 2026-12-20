#!/usr/bin/env bash
# One-time repository settings that cannot be committed as files. Requires the GitHub CLI (gh) and admin rights.
# Usage: scripts/setup-github.sh [owner/repo]
set -euo pipefail
REPO="${1:-aminshahsaheb/FCF}"

gh repo edit "$REPO" \
  --description "Research baseline for verifiable commitments between independent parties: people, organizations and AI agents. Specification, bounded TLA+ model and reproducible experiments." \
  --add-topic ai-agents --add-topic multi-agent-systems --add-topic agent-governance \
  --add-topic formal-verification --add-topic tlaplus --add-topic distributed-systems \
  --add-topic ai-safety --add-topic accountability --add-topic research \
  --enable-issues --enable-discussions --enable-wiki=false --delete-branch-on-merge

gh api -X PUT "repos/$REPO/private-vulnerability-reporting" >/dev/null && echo "private vulnerability reporting: on"

python3 - "$REPO" <<'PY'
import subprocess, sys, yaml
repo = sys.argv[1]
for l in yaml.safe_load(open(".github/labels.yml", encoding="utf-8")):
    subprocess.run(["gh", "label", "create", l["name"], "--repo", repo, "--color", l["color"],
                    "--description", l["description"], "--force"], check=True)
print("labels synced")
PY
echo "Next, in the web UI: Settings > General > Social preview > upload docs/assets/social-preview.png, then add a branch ruleset for main (require PR + CI)."
