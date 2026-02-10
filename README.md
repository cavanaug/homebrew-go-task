# homebrew-go-task

Homebrew tap for installing [go-task](https://taskfile.dev/) as `tsk` to avoid conflicts with [Taskwarrior](https://taskwarrior.org/)'s `task` command.

## Why?

Both `go-task` and Taskwarrior install a binary called `task`, causing a conflict in Homebrew. This tap installs go-task as `tsk` instead, allowing both tools to coexist.

## Installation

```bash
brew install cavanaug/go-task/tsk
```

This will automatically tap the repository if needed.

## Usage

```bash
# go-task (from this tap)
tsk --version
tsk mytask

# Taskwarrior (from homebrew-core)
task --version
task add "Buy milk"
```

## Bash Completion

Bash completion is automatically installed and configured for the `tsk` command.

After installation, restart your shell or run:

```bash
source $(brew --prefix)/etc/bash_completion.d/tsk
```

## Updating

```bash
brew update
brew upgrade tsk
```

## Uninstalling

```bash
brew uninstall tsk
brew untap cavanaug/go-task  # optional
```
