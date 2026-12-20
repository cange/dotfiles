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

Harness-specific settings (like model mappings, provider endpoints, and TUI behavior) live separately in `dotfiles/opencode/config.jsonc`.

### Voice output (`opencode-voice`)

OpenCode reads its replies aloud through the `opencode-voice` plugin, a separate project in `~/workspace/projects/opencode-voice`. It uses Piper TTS locally (English voice "en" by default, German "de" as alternative).

- `config.jsonc` loads the plugin via `plugins` and sets the voices.
- `./scripts/install.sh voices` installs Piper (via `uv` from `opencode/Brewfile`) and downloads the voices; `./scripts/uninstall.sh voices` removes both. Both delegate to the scripts in the plugin project.
- In OpenCode: `/speak` toggles output, `/speak de|en` switches the voice, `/speak stop` stops the current reply.
