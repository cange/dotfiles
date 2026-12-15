# Dotfiles

These are basic configurations of my working environment of things like editor,
shell and terminal configurations.

## Setup

> The setup focuses on MacOS, since this is my daily environment.

Clone of this repo on system user root:

```sh
git clone http://github.com/cange/dotfiles.git
```

### Installation

Once the repo has been cloned, the required dependencies can be installed using
[Homebrew](https://brew.sh/). To do this, navigate to the root of the repo and
run the following command:

```sh
./bootstrap.zsh install # or uninstall
```

> **Note** Use `./bootstrap.zsh --help` flag to see available options.

<details>
  <summary>Details</summary>

Each tool directory can contain a `Brewfile` and a `links.prop` file for
symlinks. These files then contain individual settings of the particular tool.
The mapping of a `links.prop` definition is done by `<source>=<destination>`
assignment per line.

</details>

#### Secrets

User details such as tokens are stored in `$HOME/config/secrets/` individually.

#### AI & Agent Tooling

All tool-agnostic AI agent guidelines, subagents, and skills are consolidated in [`ai/`](ai/).
Harness-specific settings (models, providers, TUI) reside in their respective tool folders (e.g. [`opencode/`](opencode/)).
Symlinks to `~/.agents/` and `~/.config/opencode/` are managed via `ai/links.prop`.
