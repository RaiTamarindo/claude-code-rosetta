#!/usr/bin/env bash
# Lists the Copilot models your account may use, with their limits (use them in
# config.yaml as github_copilot/<id>). Uses the Copilot token the proxy keeps in
# .copilot-auth/; requires a completed ./scripts/copilot-login.sh and a recent request
# through the proxy so the token is fresh.
set -euo pipefail
cd "$(dirname "$0")/.."

key=.copilot-auth/api-key.json
if [[ ! -s $key || $(jq -r .expires_at "$key") -le $(date +%s) ]]; then
  echo "No fresh Copilot token. Send any request through the proxy (or start claude-copilot) and retry." >&2
  exit 1
fi

curl -fs "$(jq -r .endpoints.api "$key")/models" \
  -H "Authorization: Bearer $(jq -r .token "$key")" \
  -H "Editor-Version: vscode/1.95.0" -H "Copilot-Integration-Id: vscode-chat" |
  jq -r '.data[] | select(.policy.state == "enabled")
         | "\(.id)\tctx=\(.capabilities.limits.max_context_window_tokens // "-")\tprompt=\(.capabilities.limits.max_prompt_tokens // "-")"' |
  sort -u | column -t -s $'\t'
