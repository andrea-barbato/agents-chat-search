# agent-chat-search — guida per agent che lavorano su QUESTO repo

Tool da terminale per cercare/leggere le chat degli assistenti AI (Claude Code,
GitHub Copilot, Codex CLI, Google Antigravity). Un solo sorgente: `bin/agent-chat-search`, Python 3
**solo stdlib** — niente dipendenze, mai. È **sola lettura**: non scrive, non
indicizza, non fa rete. Chi lo usa (non chi lo modifica) legge `AGENT-GUIDE.md`.

## Invarianti (non si negoziano)

- **Stdlib-only e read-only.** Nessun package esterno, nessuna scrittura fuori da
  `~/.claude/chat-exports/` (l'export `--md` è l'unica scrittura ammessa).
- **Un byte rotto non perde una chat**: ogni apertura passa da `jopen()`
  (`errors="replace"`), ogni parse di riga ha il suo try/except. Mantieni questo
  stile in ogni nuovo percorso di codice.
- **Il nome del comando non è cablato**: l'help è il docstring con
  `.replace("agent-chat-search", basename(sys.argv[0]))` — negli esempi del
  docstring scrivi sempre `agent-chat-search` letterale, sarà sostituito a
  runtime (vale anche per il symlink di compatibilità `claude-chat`).
- **Privacy**: le chat (`~/.claude/projects/`, workspaceStorage, `~/.codex/`, `~/.gemini/`)
  contengono segreti. Mai committare transcript o incollare valori reali nei
  file del repo; negli esempi usare id/termini fittizi.

## Architettura in 30 secondi

Registro `PROVIDERS`: per ogni sorgente 5 funzioni — `chats` (scoperta per cwd),
`title`, `units` (iteratore role/text per la ricerca), `render` (lista
(who, text) per la lettura), `created`. **Aggiungere una sorgente = aggiungere
una entry**, senza toccare i comandi. I comandi (`find`/`list`/`read`/`current`)
stanno sotto "COMMANDS"; lo scoping progetto usa gli slug di `~/.claude/projects`
(prefissi per repo annidati/worktree, `-u` per gli antenati).

## Il rischio di manutenzione vero: il drift dei formati

I formati NON sono nostri e cambiano con gli update di VSCode/Codex/Claude/Antigravity:
- Claude: JSONL in `~/.claude/projects/<slug>/*.jsonl` (`type: user|assistant`,
  `ai-title`, content a blocchi).
- Copilot: delta-log in `workspaceStorage/*/chatSessions/*.jsonl` (record
  `kind=2`, dedup per requestId, risposte in parti) + transcript in
  `GitHub.copilot-chat/transcripts/`.
- Codex: `~/.codex/sessions/**/*.jsonl` con `cwd` nel payload meta.
- Antigravity: `~/.gemini/<app>/brain/<id>/.system_generated/logs/transcript.jsonl`
  (un passo per riga: `type` USER_INPUT con il prompt in `<USER_REQUEST>`,
  PLANNER_RESPONSE, altri tipi = tool) + `conversation_summaries.db` (SQLite,
  sempre `mode=ro`: titolo, `workspace_uris`, `parent_conversation_id`).
Se una ricerca "non trova più niente" per una sorgente, il primo sospetto è un
cambio di formato: ispeziona un file recente PRIMA di toccare il parser.

## Modifiche: come si verificano (niente suite, si prova sul vivo)

```bash
python3 -c "import ast; ast.parse(open('bin/agent-chat-search').read())"  # sintassi
./install.sh                                # reinstalla (crea anche il symlink claude-chat)
cd <una-repo-con-chat> && agent-chat-search list | head -3
agent-chat-search <termine-noto>            # find
agent-chat-search read <id-noto> --grep x -B1 -A1
agent-chat-search read <id-noto> --last 5   # coda + marcatore "omessi"
agent-chat-search list --json | python3 -m json.tool > /dev/null  # JSON valido
```

Regola d'oro: `read` semplice (senza flag) deve restare **identico** dopo ogni
modifica — è il percorso più usato.

## Doc da tenere allineate (a ogni feature)

`README.md` (umani) · `AGENT-GUIDE.md` (agent che lo USANO: esempi + tabella
"Riferimento rapido" — aggiungi SEMPRE la riga nuova) · `SETUP.md` (install una
tantum) · l'help nel docstring dello script. Quattro posti, stessa verità.
