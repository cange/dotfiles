# AGENTS.md

- `opencode plugin add/remove` rewrites `~/.config/opencode/opencode.json` and replaces the symlink to
  `opencode/config.json` with a regular file. OpenCode then silently ignores every later change to `config.json`.
  Add or remove plugins in `config.json` instead. If the CLI was used anyway, check with
  `ls -l ~/.config/opencode/opencode.json`, move CLI-only changes into `config.json`, then run
  `./scripts/install.sh link`.
