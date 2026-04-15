# ke-tools

A portable collection of shell utilities and Claude Code skills that I use across machines.

## Structure

```
bin/          Shell utilities (added to PATH)
skills/       Claude Code skills (symlinked into ~/.claude/skills/)
```

## Install

```bash
git clone https://github.com/KE7/ke-tools ~/.ke-tools
~/.ke-tools/install.sh
```

This adds `bin/` to your PATH and symlinks all skills into `~/.claude/skills/`.

## Tools

| Tool | Description |
|------|-------------|
| `uvsetup` | Create a uv venv on local disk (`~/.venvs/`), symlink `.venv` into the project, and configure direnv for auto-activation. Auto-detects Python version from `pyproject.toml`. |

## Skills

| Skill | Description |
|-------|-------------|
| `scenic-code` | Write, edit, debug, and review Scenic language code and scenarios. |
