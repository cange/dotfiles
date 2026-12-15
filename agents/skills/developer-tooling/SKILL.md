---
name: developer-tooling
description: Best practices and engineering standards for building CLIs, shell scripts, terminal utilities, and internal developer tools. Use when creating, designing, modifying, or reviewing command-line interfaces, argument/flag parsing, terminal output formatting, error handling, exit codes, and CLI startup performance.
---

# Developer Tooling & CLI Engineering Standards

Engineering standards for building robust, scriptable, fast, and user-friendly command-line tools and developer utilities.

## 1. Error Handling (Actionable Errors)

* **Name the cause and the fix**: Never emit raw stack traces or vague errors (e.g. `Error: ENOENT` or `failed to fetch`). State what happened, why it happened, and the exact next step.
  * *Bad*: `Error: config file missing`
  * *Good*: `Error: config file not found at ./app.json. Run 'mytool init' to generate one.`
* **Debug traces behind `--verbose`**: Stack traces and raw API traces belong only behind a `-v` or `--verbose` flag, never in the default user-facing output.

## 2. Respect the Pipe (Dual Human/Machine Output)

* **Detect TTY vs Pipe**:
  * **Interactive TTY**: Rich output (colors, tables, spinners, human-friendly formatting).
  * **Non-TTY / Pipe / Redirect**: Plain, unformatted, stable text without ANSI escape sequences.
* **Support `--json`**: Provide a `--json` flag for machine-readable, stable structured output that can be reliably piped into `jq` or automation scripts.
* **Environment Variables**: Respect standard environment flags like `NO_COLOR` (disables ANSI color codes) and `$CI`.

## 3. Exit Codes as a Contract

* **0 for Success**: Return `0` exclusively on successful completion.
* **Distinguishable Non-Zero Codes**: Use specific, predictable non-zero exit codes for distinct failure classes (e.g., `1` general error, `2` invalid arguments/usage, `126`/`127` execution failures).
* Never swallow errors or exit with `0` when a command failed.

## 4. Startup-Time Discipline

* **Budget (< 100ms)**: Developer tools invoked repeatedly must start in tens of milliseconds.
* **Lazy Loading**: Do not import heavy libraries or load all subcommands upfront. Lazy-load modules only when the specific subcommand is invoked.
* **No Network on Hot Path**: Never block startup on network calls, telemetry, or remote version checks. Perform checks asynchronously or cache results.

## 5. Interface Design & Consistency

* **Predictable Command Structure**: Use consistent verb-noun or noun-verb hierarchies (e.g., `mytool deploy status`, `mytool config get <key>`).
* **Standard Global Flags**: Keep global flags consistent across all subcommands:
  * `-h, --help`: Clear command usage with real examples.
  * `-v, --verbose`: Detailed debug output.
  * `-q, --quiet`: Suppress non-essential output; emit errors only.
  * `--json`: Structured machine output.
  * `--dry-run`: Preview state changes without executing them.
* **Safe Defaults for Destructive Actions**: Any command that deletes data or alters remote state must require explicit confirmation or a `--force` flag.
