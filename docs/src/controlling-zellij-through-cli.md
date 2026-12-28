---
description: How to control Zellij sessions and panes from the command line.
---

# Controlling Zellij through the CLI

Zellij can be controlled through the CLI. Whether inside or outside a zellij session, one can issue commands from the terminal to interact with any session running on the machine.

eg.
```
$ zellij action new-pane
```

Commands can also be issued to a different Zellij session:
```
$ zellij --session pretentious-cat action new-pane
```

---

- [Zellij Run & Edit](./zellij-run-and-edit.md) - Launch commands in new panes or open files in your default editor
- [Zellij Action](./cli-actions.md) - Full reference of all `zellij action` subcommands for controlling panes, tabs, layouts, and more
- [Zellij Plugin & Pipe](./zellij-plugin-and-pipe.md) - Load plugins and send data to them from the command line
- [Zellij Subscribe](./zellij-subscribe.md) - Stream the rendered output of one or more panes to stdout in real time
- [Zellij Events](./zellij-events.md) - Print pane, tab, mode, client and session changes as JSON lines as they happen
- [Zellij Prompt](./zellij-prompt.md) - Ask the user a question, a choice or a value in a popup and print the answer
- [Zellij Watch](#zellij-watch) - Watch a session in read-only mode
- [CLI Recipes & Scripting](./cli-recipes.md) - Task-oriented examples and common workflows for scripting with Zellij
- [Programmatic Control](./programmatic-control.md) - Patterns for non-interactive, machine-driven control of Zellij sessions

---

### Zellij Watch

The `zellij watch` command provides a read-only view of a session:

```
$ zellij watch my-session-name
```

This attaches to the specified session in read-only mode - the terminal output is visible but no input can be sent.

The same read-only view can be opened in the Zellij terminal window with `zellij terminal --watch my-session-name` (see [Zellij Terminal](./zellij-terminal.md)).

---

### Completions
For convenience, zellij provides cli completions for popular shells.

You can dump these completions to STDOUT and then append them to your shell's configuration file with:

```
$ zellij setup --generate-completion fish
$ zellij setup --generate-completion bash
$ zellij setup --generate-completion zsh
```

These completions also include aliases for running a command in a new pane and editing a file in a new pane:

```bash
$ zr tail -f /path/to/my/file # open a new pane tailing this file
$ zrf htop # open a new floating pane with htop
$ ze ./main.rs # open a new pane with your editor (eg. vim) pointed at ./main.rs
```

See your shell's documentation for information on where to append these.

The fish completions additionally complete session names for `zellij attach`, `zellij kill-session` and `zellij delete-session` (as well as their aliases, eg. `d`).
