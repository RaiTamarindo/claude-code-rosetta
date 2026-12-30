#!/usr/bin/env bash
# One-time GitHub Copilot device login. LiteLLM refuses to run the device flow inside the
# proxy, so it runs here in a one-off container (same image, same .copilot-auth mount);
# the proxy then picks up the saved token.
set -euo pipefail
cd "$(dirname "$0")/.."

# Usage: copilot-login.sh [--force]   (--force: always log in again, e.g. to switch accounts)
if [[ "${1:-}" != "--force" && -s .copilot-auth/access-token ]]; then
  if curl -fs -o /dev/null https://api.github.com/user \
      -H "Authorization: token $(cat .copilot-auth/access-token)"; then
    echo "Already logged in (token in .copilot-auth/). Use --force to log in again."
    exit 0
  fi
  echo "Saved GitHub token is no longer valid, logging in again."
fi
rm -rf .copilot-auth
mkdir -p .copilot-auth

echo "Starting GitHub device login: open the URL below and enter the code."
for attempt in 1 2 3; do
  if docker compose run --rm --no-deps --entrypoint python litellm -u -c \
      "from litellm.llms.github_copilot.authenticator import Authenticator; Authenticator().get_access_token()" \
      2> >(grep -v -E "Container|No existing access token" >&2); then
    break
  fi
  # GitHub lookups from the container occasionally fail on DNS; retry a few times
  echo "Login attempt $attempt failed, retrying..." >&2
  sleep 3
done

if [[ -s .copilot-auth/access-token ]]; then
  docker compose restart litellm >/dev/null 2>&1
  echo "Copilot login complete. Proxy restarted."
else
  echo "Login did not complete." >&2
  exit 1
fi
