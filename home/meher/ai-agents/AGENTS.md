# AGENTS.md — ai-agents

This directory holds Nix configuration for AI agents on this system.

## Contents

- `mcp.nix` — Shared MCP server definitions and per-agent config sync (Codex, Claude, Hermes), plus the OpenCode config file and pinned OpenCode plugins (`opencode-parser@2.0.1`, `context-mode@2.2.25`). Colab MCP is pinned to the v1.0.2 commit.
- `plugins.nix` — Maps flake-less plugin/skill inputs into `.gemini`, `.opencode`, `.hermes`, and `.agents`
- `default.nix` — Imports `mcp.nix` and `plugins.nix`

## Notes

- Secrets live in the agenix `secrets/` directory (encrypted `.age` files).
- Hermes Agent is not installed by this repo (the old `hermes.nix` module was removed), but MCP/plugin sync still writes to `~/.hermes` if it exists.
- Do not add OpenCode integration back into nixvim; keep OpenCode CLI config in `mcp.nix`.
