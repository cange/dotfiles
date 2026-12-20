# AGENTS.md

- `opencode plugin add/remove` rewrites `~/.config/opencode/opencode.jsonc` and replaces the symlink to
  `opencode/config.jsonc` with a regular file. OpenCode then silently ignores every later change to `config.jsonc`.
  Add or remove plugins in `config.jsonc` instead. If the CLI was used anyway, check with
  `ls -l ~/.config/opencode/opencode.jsonc`, move CLI-only changes into `config.jsonc`, then run
  `./scripts/install.sh link`.
