# Switch the CURRENT shell between Copilot (via LiteLLM) and your Claude Pro subscription.
# Must be sourced:   source scripts/claude-env.sh copilot   |   source scripts/claude-env.sh pro
# Prefer bin/claude-copilot if you just want a one-off session without touching your shell.

_claude_env_dir="$(cd "$(dirname "${BASH_SOURCE[0]:-${(%):-%x}}")/.." && pwd)"

case "${1:-}" in
  copilot)
    export ANTHROPIC_BASE_URL="http://localhost:4000"
    export ANTHROPIC_AUTH_TOKEN="$(grep -E '^LITELLM_MASTER_KEY=' "$_claude_env_dir/.env" | cut -d= -f2-)"
    export ANTHROPIC_DEFAULT_OPUS_MODEL="copilot-opus"
    export ANTHROPIC_DEFAULT_SONNET_MODEL="copilot-sonnet"
    export ANTHROPIC_DEFAULT_HAIKU_MODEL="copilot-haiku"
    export ANTHROPIC_MODEL="copilot-sonnet"
    export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1
    # Auto mode's server-side safety check (`safeguards` field) is rejected by Copilot, which
    # leaves auto mode unable to approve anything. Use Claude Code's own classifier requests
    # instead; they go through the proxy to the Sonnet alias.
    export CLAUDE_CODE_AUTO_MODE_SERVER=0
    # Claude Code doesn't know the copilot-* aliases, so it guesses their context window.
    # Copilot caps Opus/Sonnet 5.5 at 200k prompt tokens (see list-copilot-models.sh).
    export CLAUDE_CODE_MAX_CONTEXT_TOKENS=200000
    echo "Claude Code -> GitHub Copilot via LiteLLM (http://localhost:4000)"
    ;;
  pro)
    unset ANTHROPIC_BASE_URL ANTHROPIC_AUTH_TOKEN ANTHROPIC_MODEL \
          ANTHROPIC_DEFAULT_OPUS_MODEL ANTHROPIC_DEFAULT_SONNET_MODEL ANTHROPIC_DEFAULT_HAIKU_MODEL \
          CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC CLAUDE_CODE_AUTO_MODE_SERVER \
          CLAUDE_CODE_MAX_CONTEXT_TOKENS
    echo "Claude Code -> Claude Pro subscription (claude.ai login)"
    ;;
  *)
    echo "usage: source scripts/claude-env.sh copilot|pro" >&2
    ;;
esac
unset _claude_env_dir
