# Claude Code → GitHub Copilot via LiteLLM

Runs a local LiteLLM proxy (`http://localhost:4000`) that exposes GitHub Copilot models
behind an Anthropic-compatible API, so Claude Code can use your Copilot subscription.

## Files

| File | Purpose |
|---|---|
| `docker-compose.yaml` | LiteLLM + Postgres. No secrets — they come from `.env`. |
| `.env.example` | Template for `.env` (git-ignored). |
| `config.yaml` | Model aliases `copilot-opus/sonnet/haiku` → Copilot models. |
| `scripts/setup.sh` | Generates `.env` with random secrets (if missing) and starts the stack. |
| `scripts/copilot-login.sh` | One-time GitHub device login. Token saved in `.copilot-auth/` (git-ignored). |
| `scripts/list-copilot-models.sh` | Lists the model IDs your Copilot plan actually offers. |
| `scripts/claude-env.sh` | `source` it with `copilot` or `pro` to switch the current shell. |
| `bin/claude-copilot` | Runs Claude Code through Copilot, one session only. |

## First run

```sh
./scripts/setup.sh           # creates .env, starts LiteLLM + Postgres
./scripts/copilot-login.sh   # runs the device login in a one-off container; enter the code at github.com/login/device
./scripts/list-copilot-models.sh   # optional: check model IDs, adjust config.yaml
```

## Switching between Copilot and Claude Pro

Claude Code uses your Claude Pro login unless `ANTHROPIC_BASE_URL` / `ANTHROPIC_AUTH_TOKEN`
are set, so switching just means setting or clearing those variables.

**Option A — separate command (recommended):**

```sh
ln -sf "$PWD/bin/claude-copilot" /opt/homebrew/bin/claude-copilot   # any dir on your PATH
claude-copilot   # → Copilot
claude           # → Claude Pro (unchanged)
```

**Option B — switch the current shell:**

```sh
source scripts/claude-env.sh copilot   # claude → Copilot
source scripts/claude-env.sh pro       # claude → Claude Pro
```

Don't put these variables in `~/.claude/settings.json` or your shell profile, or every
session will go through the proxy.

## Day to day

```sh
docker compose up -d / down          # start / stop
docker compose logs -f litellm       # debug requests
# Admin UI: http://localhost:4000/ui (UI_USERNAME / UI_PASSWORD from .env)
```

Inside Claude Code, `/model` lets you pick `copilot-opus`, `copilot-sonnet`, `copilot-haiku`,
or any `github_copilot/<id>`. After editing `config.yaml`, run `docker compose restart litellm`.

## Notes

- The image comes from Docker Hub (`litellm/litellm`) rather than `docker.litellm.ai`,
  which can fail TLS verification on networks with a TLS-inspecting proxy.
- `drop_params: true` silently drops Anthropic-only features (for example extended thinking
  and prompt caching) that Copilot does not support.
- Auto mode works via `CLAUDE_CODE_AUTO_MODE_SERVER=0` (set by `claude-env.sh`). Copilot
  rejects auto mode's server-side safety check, so Claude Code sends its own classifier
  requests to `copilot-sonnet` instead. Each checked action costs an extra Copilot request.
- `CLAUDE_CODE_MAX_CONTEXT_TOKENS=200000` (set by `claude-env.sh`) tells Claude Code the
  context size of the `copilot-*` aliases, which it doesn't recognize. 200k is Copilot's
  prompt limit for Opus/Sonnet 5.5; check with `list-copilot-models.sh` if you change models.
- Log the proxy in with the GitHub account that actually holds your Copilot seat (for
  example a work account), not another account of yours that only has Copilot Free.
- To log in again (expired token, lost license, other account): `./scripts/copilot-login.sh --force`.
