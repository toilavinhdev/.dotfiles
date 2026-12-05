# Pi Coding Agent Configuration

[Pi](https://pi.dev) is a minimal, extensible coding agent harness. This package
holds the user-level configuration plus two extensions: a permission gate for
risky shell commands and a tmux notification bridge.

## Install

### 1. Pi

```bash
curl -fsSL https://pi.dev/install.sh | sh
# or, without the pinned installer
npm install -g --ignore-scripts @earendil-works/pi-coding-agent
```

Pi requires Node.js >= 22.19.

### 2. Symlink the package

```bash
stow -v pi
```

This links `pi/.pi/agent/*` into `~/.pi/agent/`. `~/.pi/agent` also holds
runtime files that are **not** in this package (`auth.json`, `models-store.json`,
`sessions/`), so stow links individual files/directories instead of folding the
whole agent directory.

### 3. Reload

Extensions and settings are read at startup. Inside a running session:

```text
/reload
```

## File Overview

| File | Description |
|------|-------------|
| `.pi/agent/settings.json` | Agent settings: model defaults, TUI, external editor, default tools |
| `.pi/agent/extensions/bash-guard/index.ts` | Asks for approval before risky shell commands |
| `.pi/agent/extensions/tmux-notify/index.ts` | Marks the tmux window and plays a sound when Pi is done or waiting |

Pi has no built-in permission file; the gate is implemented as an extension
(`bash-guard/index.ts`). Extensions run with the same OS permissions as Pi, so only
load ones you have reviewed.

## settings.json

| Key | Value | Why |
|-----|-------|-----|
| `defaultProvider` / `defaultModel` | `deepseek` / `deepseek-flash` | startup model |
| `defaultThinkingLevel` | `medium` | thinking budget |
| `theme` | `dark` | TUI palette (`system` follows the terminal) |
| `tuiMode` | `fullscreen` | fullscreen transcript |
| `fullscreenScrollbar` / `fullscreenWheelScrollLines` | `always` / `auto` | scrolling |
| `quietStartup` | `header` | keep the header, hide the resource listing (`false` shows everything) |
| `externalEditor` | `nvim` | editor opened by the external-editor keybinding |
| `defaultTools` | `+grep`, `+find`, `+ls` | adds the built-in read/search tools next to `read`/`bash`/`edit`/`write` |
| `compaction.enabled` | `false` | no automatic context compaction |

Pi rewrites parts of this file itself (`lastChangelogVersion`, `/settings`
changes), so expect occasional diffs in `git status`.

## bash-guard/index.ts

Hooks the `tool_call` event and asks before Pi runs a risky `bash` command.

| Rule | Example |
|------|---------|
| `git push` | `git push origin master` (`--dry-run` is allowed) |
| `rm` | `rm -rf /tmp/x`, `find . -exec rm {} +` |
| `git reset --hard` | `git reset --hard HEAD~1` |
| `git clean -f` | `git clean -fd` |
| `git checkout/restore .` | `git checkout -- .` |
| `git branch -D` | `git branch -D old` |
| `git stash drop/clear` | `git stash drop` |
| `sudo` | `sudo apt install …` |
| `stow -D` | `stow -D zsh` |
| disk/format | `dd`, `mkfs.*`, `shred`, `truncate`, `wipefs` |
| `chmod -R 777` | `chmod -R 777 .` |

Behaviour:

- interactive: dialog with **Allow once / Allow for session / Deny**
- the window highlights in red while the dialog is open (see `tmux-notify`)
- non-interactive modes (`--print`, `--json`, `--mode rpc`) block by default
- "Allow for session" is remembered for the running process only
- commands you type yourself with `!` are not gated; nested `bash` calls from
  `codemode` still go through the hook

Add a rule by appending an entry to `bash-guard/rules.json` (`{ "label", "pattern", "flags"? }`,
where `pattern` is a regex source string); reload with `/reload`.

## tmux-notify/index.ts

Writes a tmux **window option** so tmux can colour the tab of the window that
runs Pi. The option is agent-agnostic, so any other agent can reuse it.

```text
@agent_status = done   # agent finished          -> tab background green
@agent_status = ask    # waiting for an approval -> tab background red
@agent_status unset    # running / idle         -> tab normal
```

| Pi event | `@agent_status` |
|----------|-----------------|
| `agent_settled` | `done` |
| `ui_prompt_start` | `ask` |
| `ui_prompt_end`, `agent_start`, `session_shutdown` | cleared |

The extension skips the update when its window is already active, and
`tmux.conf` clears the option when a window is selected, so selecting the
window marks the notification as read.

When a badge is set it also plays `tmux-notify/sounds/dingdong.wav` through the first
available player: `paplay`, `pw-play`, `ffplay`, `aplay`, `afplay` (macOS).
The sound is independent of tmux and plays on both `agent_settled` and
`ui_prompt_start`, so it also works outside tmux.
On WSLg only `ffplay` is present, so install `pulseaudio-utils` (or
`sound-theme-freedesktop`) if you prefer `paplay`.

Required tmux side (already in `tmux/.config/tmux/tmux.conf`):

```tmux
set-hook -g after-select-window 'run-shell "tmux set-option -w -t #{window_id} -u @agent_status"'
set -g @agent-style-done "#[bg=green,fg=#{@color-dark},bold]"
set -g @agent-style-ask  "#[bg=red,fg=#{@color-white},bold]"
set -g @agent-style-idle "#[fg=#{@color-muted}]"
```

Other agents can use the same contract without touching `tmux.conf`:

```bash
win=$(tmux display-message -p -t "$TMUX_PANE" '#{window_id}')
tmux set-option -w -t "$win" @agent_status done
tmux set-option -w -t "$win" -u @agent_status
```

Limitations:

- Pi running inside a tmux popup (`tmux/.config/tmux/scripts/popup.sh`) targets the
  popup session, which has `status off`; the badge is invisible there
- outside tmux (`$TMUX_PANE` unset) the extension is a no-op
- if Pi is killed hard, the flag stays until the window is selected

## Verify

```bash
stow -n -v pi                    # dry run: no pending links
pi --version
```

Inside Pi:

1. ask it to run `git status` → no dialog
2. ask it to run `rm -rf /tmp/nonexistent` → approval dialog, tmux tab turns red
3. answer, wait for the reply → tab turns green, then switching to that window
   resets the tab

## Notes

- `.pi/agent/` is shared with Pi runtime files; never edit `~/.pi/agent/...`
  directly, edit the files in this package (they are symlinked).
- Project-specific configuration belongs in `<project>/.pi/` and is only loaded
  after project trust is granted.
