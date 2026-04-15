#!/usr/bin/env bash
# Install ke-tools: add bin/ to PATH and symlink skills into Claude Code.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SHELL_RC="$HOME/.bashrc"
SKILLS_DIR="$HOME/.claude/skills"

# --- Add bin/ to PATH ---
PATH_LINE="export PATH=\"$SCRIPT_DIR/bin:\$PATH\""
if ! grep -qF "$SCRIPT_DIR/bin" "$SHELL_RC" 2>/dev/null; then
    echo "" >> "$SHELL_RC"
    echo "# ke-tools" >> "$SHELL_RC"
    echo "$PATH_LINE" >> "$SHELL_RC"
    echo "Added $SCRIPT_DIR/bin to PATH in $SHELL_RC"
else
    echo "PATH already configured"
fi

# --- Symlink skills ---
if [[ -d "$SCRIPT_DIR/skills" ]]; then
    mkdir -p "$SKILLS_DIR"
    for skill_dir in "$SCRIPT_DIR/skills"/*/; do
        skill_name="$(basename "$skill_dir")"
        target="$SKILLS_DIR/$skill_name"
        if [[ -L "$target" || -e "$target" ]]; then
            rm -rf "$target"
        fi
        ln -s "$skill_dir" "$target"
        echo "Linked skill: $skill_name"
    done
fi

echo ""
echo "Done! Restart your shell or run: source $SHELL_RC"
