#!/usr/bin/env bash
# Creates .env with random secrets (if missing) and starts the proxy.
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ ! -f .env ]]; then
  rand() { openssl rand -hex 24; }
  sed -e "s|^LITELLM_MASTER_KEY=.*|LITELLM_MASTER_KEY=sk-$(rand)|" \
      -e "s|^LITELLM_SALT_KEY=.*|LITELLM_SALT_KEY=sk-$(rand)|" \
      -e "s|^POSTGRES_PASSWORD=.*|POSTGRES_PASSWORD=$(rand)|" \
      -e "s|^UI_PASSWORD=.*|UI_PASSWORD=$(rand)|" \
      .env.example > .env
  chmod 600 .env
  echo "Created .env with random secrets."
else
  echo ".env already exists, keeping it."
fi

mkdir -p .copilot-auth
docker compose up -d

echo -n "Waiting for LiteLLM to become ready"
for _ in $(seq 1 60); do
  if curl -fs http://localhost:4000/health/liveliness >/dev/null; then
    echo " ok"
    break
  fi
  echo -n "."; sleep 2
done

if [[ ! -s .copilot-auth/access-token ]]; then
  echo
  echo "No GitHub Copilot login yet. Run: ./scripts/copilot-login.sh"
fi
