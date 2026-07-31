#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG_DIR="${GEMINI_CONFIG_DIR:-$HOME/.gemini/config}"

echo "🔧 Installing Antigravity CLI Skills..."
echo "📁 Config dir: $CONFIG_DIR"

mkdir -p "$CONFIG_DIR/skills"

count=0
for skill_dir in "$SCRIPT_DIR"/skills/*/; do
    skill_name="$(basename "$skill_dir")"
    ln -sfn "$skill_dir" "$CONFIG_DIR/skills/$skill_name"
    echo "  ✅ $skill_name"
    ((count++))
done

echo ""
echo "🎉 Done! $count skills installed."
echo "   Restart Antigravity CLI to use them."
