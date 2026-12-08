#!/bin/sh
# Prepara Claude Code su un PC di Matteo (macOS/Linux). Si rilancia senza danni.
set -e
repo=$(cd "$(dirname "$0")/.." && pwd)

# claude spesso non e' nel PATH (installato solo con l'estensione dell'editor): lo cerco prima di
# scrivere qualsiasi cosa, cosi' uno script fallito non lascia il CLAUDE.md a meta'.
claude=$(command -v claude || true)
[ -n "$claude" ] || { [ -x "$HOME/.local/bin/claude" ] && claude="$HOME/.local/bin/claude"; } || true
if [ -z "$claude" ]; then
  claude=$(ls -dt "$HOME"/.vscode/extensions/anthropic.claude-code-*/resources/native-binary/claude 2>/dev/null | head -n 1 || true)
fi
if [ -z "$claude" ] || [ ! -x "$claude" ]; then
  echo "claude non trovato (PATH, ~/.local/bin, estensione VS Code). Installa Claude Code e rilancia. Non ho modificato niente." >&2
  exit 1
fi
echo "Uso $claude"

md="$HOME/.claude/CLAUDE.md"
import="@$repo/personale/CLAUDE.md"
mkdir -p "$HOME/.claude"
[ -f "$md" ] || printf '# Istruzioni di questo PC\n' > "$md"
if ! grep -qF "$import" "$md"; then
  { printf '%s\n\n' "$import"; cat "$md"; } > "$md.tmp" && mv "$md.tmp" "$md"
  echo "Aggiunto l'import della parte comune in $md"
fi
"$claude" plugin marketplace add "$repo"
"$claude" plugin install metodo@claude-setup --scope user
echo "Fatto. In una sessione: /reload-plugins"
