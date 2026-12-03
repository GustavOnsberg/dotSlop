# dotSlop

**Software that doesn't exist until you ask for it.**

```
calculator.slop  →  double-click  →  an app appears  →  close it  →  it's gone
```

A `.slop` file is just a name. It can be empty. Open it and an AI builds the app
that name implies, on the spot, and runs it in its own window. Close the window and
the app vanishes without a trace. Open it again tomorrow and you get a brand new one.

## See it in action

Both examples below are an **empty file**: `calculator.slop` and `color-picker.slop`
(both are in this repo, try them). The name is the only input.

Each screenshot shows the *same file* opened three times (calculator) or twice
(color picker). Same name, different app every time.

**`calculator.slop`**

![calculator.slop opened three times, producing three different calculators](calculator.png)

**`color-picker.slop`**

![color-picker.slop opened twice, producing two different color pickers](color-picker.png)

## Why this is the future of software

For fifty years, software has been something you *acquire*: write it, ship it, install it,
update it, patch it, migrate it, and eventually abandon it. That entire pipeline exists
because writing code was expensive.

It isn't anymore.

- **No install.** There is nothing to install except the thing that builds things.
- **No updates, no versions, no bit rot.** Nothing is stored, so nothing goes stale.
- **No feature requests.** Rename `todo.slop` to `todo-with-dark-mode-and-sounds.slop`. Done.
  The filename *is* the spec.
- **No app store, no accounts, no telemetry.** The app runs from `file://` in a throwaway
  browser profile and is deleted when you close it.
- **Infinite catalogue.** `pomodoro.slop`, `mortgage-calculator.slop`, `snake.slop`,
  `color-palette-picker.slop`, `tip-splitter.slop`. If you can name it, you own it.
- **It gets better by itself.** Every time models improve, every `.slop` file you own
  becomes a better app. Your files never change.

You don't download software anymore. You *summon* it.

Is it a bit absurd? No!. Is it also a glimpse of where this is going? No, we are already here, this is the future and the now. Open`chess.slop` and find out. (Results vary. That's part of the charm: every launch is a
one-shot, and the app you get is the app you get.)

## Install

```bash
git clone https://github.com/GustavOnsberg/dotSlop.git
cd dotSlop
chmod +x slop
```

Try it right away:

```bash
touch calculator.slop
./slop calculator.slop
```

A loading window appears with a progress indicator (what Claude is doing, lines written,
elapsed time) and then turns into the finished app.

### Open `.slop` files by double-clicking (macOS)

```bash
./install.sh
```

This creates `~/Applications/dotSlop.app`. Then right-click any `.slop` file →
**Get Info** → **Open with: dotSlop** → **Change All…**. From now on, double-clicking
a `.slop` file builds and launches the app.

The installed app points at this folder, so don't move or delete the repo afterwards
(or just run `./install.sh` again from the new location).

## Requirements

| Requirement | Why |
|---|---|
| **macOS** | Uses `osascript`/`osacompile` and `/Applications` app paths |
| **[Claude Code CLI](https://claude.com/claude-code)** (`claude`) installed and logged in | The default builder. Can be swapped, see [Configuration](#configuration) |
| **A Chromium-based browser**: Google Chrome, Chromium, Microsoft Edge, Brave or Arc in `/Applications` | Gives a standalone app window (`--app` mode). Without one, slop falls back to your default browser |
| **bash** | The launcher is a bash script (the macOS default is fine) |

Each launch makes one AI request, so it costs a little time (a short wait while the app is written)
and some tokens every time you open a file.

## Configuration

Everything sent to the AI lives in [`slop.conf`](slop.conf), including the complete
command line. It is plain bash, so edit it freely.

```bash
# The prompt. {name} becomes the .slop file name without its extension.
PROMPT='Build a small app, the name is {name}, that is all you know. ...'

# The full command line that is run. The prompt is available as "$SLOP_PROMPT".
COMMAND='claude -p "$SLOP_PROMPT" --output-format stream-json --verbose --include-partial-messages'

# claude-stream (live progress, matches the command above) or text (any other tool)
FORMAT='claude-stream'
```

Config lookup order: `$SLOP_CONFIG`, then `~/.config/slop/slop.conf`, then the
`slop.conf` next to the script. To customize without touching the repo:

```bash
mkdir -p ~/.config/slop && cp slop.conf ~/.config/slop/slop.conf
```

### Ideas

- **Change the personality:** ask for dark themes, games only, a certain framework-free
  style, accessibility, a particular language for the UI.
- **Pick a model:** add `--model opus` to the command.
- **Use another tool:** any command that prints an HTML document to stdout works.
  Set `FORMAT='text'`:

  ```bash
  COMMAND='codex exec "$SLOP_PROMPT"'; FORMAT='text'
  COMMAND='gemini -p "$SLOP_PROMPT"';  FORMAT='text'
  COMMAND='ollama run llama3.1 "$SLOP_PROMPT"'; FORMAT='text'
  ```

The output only has to contain an HTML document; anything before `<!DOCTYPE html>` or
`<html>` and after `</html>` (prose, markdown fences) is thrown away.

## How it works

1. `slop` reads the file name (the file's contents are ignored).
2. It opens a loading window right away and starts the configured command in an empty
   temp directory, so no project context leaks into the build.
3. Progress is written to a small status file that the loading page polls.
4. The HTML is extracted from the output, and the loading window turns into the app.
5. When the window closes (or you close it mid-build, which cancels the build), the
   temp directory is deleted. Nothing remains.

## Good to know

- **Every build is different.** Same file, different app each time. That's the point.
- **The code is AI-generated and unreviewed.** It runs in a browser with a throwaway
  profile and has no access to your files, but don't type secrets into an app you
  just summoned from a filename.
- **`slop.conf` is executed as bash.** Only use config files you trust.
- If something goes wrong, the window shows the error output instead of an app. Close
  it and open the file again to retry.

## Files

| File | Purpose |
|---|---|
| `slop` | The launcher |
| `slop.conf` | Prompt, command and output format |
| `install.sh` | Builds `dotSlop.app` for double-click support |
