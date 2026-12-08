# SETUP — installare `agent-chat-search`

Configurazione iniziale, da fare **una volta** sulla macchina dove gira l'agent.
La guida operativa per l'agent è in [AGENT-GUIDE.md](AGENT-GUIDE.md).

## Prerequisiti

- **Python 3** nel PATH (`python3 --version`). Solo libreria standard, zero dipendenze.
- Le chat di Claude Code presenti in `~/.claude/projects/` (lo sono di default).
- Linux / macOS (su Windows usare WSL).

## Verifica se è già installato

```bash
command -v agent-chat-search && agent-chat-search -h | head -1
```

Se stampa l'help, è già pronto: salta all'AGENT-GUIDE. Altrimenti installa.

## Installazione

Dalla cartella di questa repo:

```bash
./install.sh
```

Copia lo script in `~/.local/bin/agent-chat-search` e lo rende eseguibile. Se
`~/.local/bin` non è nel PATH, lo script te lo segnala: aggiungi a `~/.bashrc`

```bash
export PATH="$HOME/.local/bin:$PATH"
```

### Manuale (alternativa)

```bash
cp bin/agent-chat-search ~/.local/bin/   # o altra cartella nel PATH
chmod +x ~/.local/bin/agent-chat-search
```

### Alias opzionale

```bash
echo 'alias chatsearch="agent-chat-search"' >> ~/.bashrc && source ~/.bashrc
```

## Verifica finale

```bash
cd /qualsiasi/progetto/usato/con/claude-code
agent-chat-search list | head     # deve elencare le chat di quel progetto
```

## Sorgenti e dove stanno le chat

`agent-chat-search` legge quattro sorgenti (filtra con `-s claude|copilot|codex|agy|all`):

- **Claude Code** — `~/.claude/projects/<slug>/*.jsonl`, dove `<slug>` è il path
  assoluto della cartella di lavoro con **ogni carattere non alfanumerico
  sostituito da `-`** (es. `/home/andrea/coding/app` → `-home-andrea-coding-app`).
- **GitHub Copilot** (VSCode) — `~/.config/Code/User/workspaceStorage/<hash>/chatSessions/*.jsonl`.
  Il mapping progetto→chat avviene leggendo `workspace.json` di ogni `<hash>`: si
  includono i workspace il cui `folder` è la cartella corrente **o una sua
  sottocartella** (così dal root della repo trovi anche le chat di `backend/`, ecc.).
- **OpenAI Codex CLI** — `~/.codex/sessions/**/rollout-*.jsonl`, filtrando per il
  `cwd` registrato nel `session_meta`. Se la cartella non esiste, semplicemente
  non produce risultati (nessun errore).
- **Google Antigravity** — `~/.gemini/antigravity-cli/` (CLI `agy`), `~/.gemini/antigravity/`
  (app) e `~/.gemini/antigravity-ide/` (IDE): il transcript è in
  `brain/<id>/.system_generated/logs/transcript.jsonl` (`transcript_full.jsonl` con `-f`).
  Titolo, cartelle di lavoro e conversazione madre dei subagent vengono da
  `conversation_summaries.db`, aperto in sola lettura; se manca, la cartella si
  ricava da `history.jsonl` e il titolo da `annotations/<id>.pbtxt`. Senza queste
  cartelle la sorgente non produce risultati (nessun errore).

In tutti i casi `agent-chat-search` parte dalla **cartella corrente**: lancialo dentro
la repo di cui vuoi le chat (oppure `-a` per tutte). Requisito comune: solo
Python 3, nessuna dipendenza.
