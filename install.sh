#!/usr/bin/env bash
# Installa agent-chat-search in ~/.local/bin e suggerisce l'alias.
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/bin/agent-chat-search"
DEST_DIR="${HOME}/.local/bin"
DEST="${DEST_DIR}/agent-chat-search"

mkdir -p "$DEST_DIR"
cp "$SRC" "$DEST"
chmod +x "$DEST"
echo "Installato: $DEST"

# alias corto ufficiale + compatibilità col vecchio nome
ln -sfn "$DEST" "${DEST_DIR}/chatsearch"
ln -sfn "$DEST" "${DEST_DIR}/claude-chat"
echo "Alias: ${DEST_DIR}/chatsearch e ${DEST_DIR}/claude-chat → agent-chat-search"

if ! command -v python3 >/dev/null 2>&1; then
  echo "ATTENZIONE: python3 non trovato nel PATH — lo strumento ne ha bisogno."
fi

case ":$PATH:" in
  *":$DEST_DIR:"*) ;;
  *) echo "NOTA: $DEST_DIR non è nel PATH. Aggiungi questa riga a ~/.bashrc:"
     echo '  export PATH="$HOME/.local/bin:$PATH"' ;;
esac

echo
echo "Prova:  chatsearch -h"
