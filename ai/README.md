# AI Configuration & Architecture (`dotfiles/ai`)

This directory is the single source of truth for all tool-agnostic AI configurations, prompts, personas, subagents, and skills across this machine.

## Structure

```text
dotfiles/ai/
├── AGENTS.md        # Global AI agent instructions, guidelines, and persona definitions
├── README.md        # This architecture documentation
├── links.prop       # Dotfiles symlink mappings to system destinations
├── agents/          # Custom subagent definitions (Markdown prompt files)
└── skills/          # Custom agent skills (on-demand technical capabilities)
```

## Symlink Architecture (`links.prop`)

AI-related configs are kept decoupled from individual harness implementations (OpenCode, Claude Code, etc.):

- **Global Guidelines & Persona (`AGENTS.md`)**:
  - Symlinked to `~/.config/opencode/AGENTS.md` (and any other client looking for root agent instructions).
- **Subagents (`agents/`)**:
  - Symlinked to `~/.config/opencode/agents` (OpenCode V2 standard discovery path).
- **Skills (`skills/`)**:
  - Symlinked individually to `~/.agents/skills/<skill-name>` for cross-agent availability.

## Harness Specifics (`dotfiles/opencode/`)

Harness-specific settings (like model mappings, provider endpoints, and TUI behavior) live separately in `dotfiles/opencode/config.json`.
